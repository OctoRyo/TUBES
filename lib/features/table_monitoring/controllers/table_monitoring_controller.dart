import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';
import 'package:tracko/features/table_monitoring/services/cleanliness_detector.dart';
import 'package:tracko/features/table_monitoring/services/table_zone_storage_service.dart';
import 'package:tracko/features/table_monitoring/utils/coordinate_mapper.dart';
import 'package:tracko/features/table_monitoring/utils/table_status_evaluator.dart';

class TableMonitoringController extends ChangeNotifier {
  final TableZoneStorageService _storage;
  final TableStatusEvaluator _evaluator;
  final DateTime Function() _clock;

  List<TableMonitorState> _tables = [];
  List<DetectedObject> _lastFrameDetections = [];
  List<DetectedObject> _mappedDetections = [];
  Size? _lastFrameSize;
  Size _previewSize = Size.zero;
  BoxFit _previewFit = BoxFit.cover;
  bool _isLoading = true;
  bool _isDrawingMode = false;
  bool _isDebugMode = false;
  DateTime _lastEvalTime = DateTime.now();
  String? _errorKey;
  Timer? _tickTimer;

  TableMonitoringController({
    TableZoneStorageService? storage,
    TableStatusEvaluator? evaluator,
    DateTime Function()? clock,
  }) : _storage = storage ?? TableZoneStorageService(),
       _evaluator = evaluator ?? const TableStatusEvaluator(),
       _clock = clock ?? DateTime.now;

  List<TableMonitorState> get tables => List.unmodifiable(_tables);
  List<DetectedObject> get mappedDetections =>
      List.unmodifiable(_mappedDetections);
  Size? get lastFrameSize => _lastFrameSize;
  Size get previewSize => _previewSize;
  BoxFit get previewFit => _previewFit;
  bool get isLoading => _isLoading;
  bool get isDrawingMode => _isDrawingMode;
  bool get isDebugMode => _isDebugMode;
  DateTime get lastEvalTime => _lastEvalTime;
  String? get errorKey => _errorKey;
  Duration get debounceDuration => _evaluator.debounceDuration;
  double get confidenceThreshold => _evaluator.confidenceThreshold;
  bool get isCleanlinessModelAvailable =>
      _evaluator.cleanlinessDetector.isModelAvailable;
  TableCleanlinessDetector get cleanlinessDetector =>
      _evaluator.cleanlinessDetector;

  int get emptyCount =>
      _tables.where((t) => t.status == TableStatus.empty).length;
  int get occupiedCount =>
      _tables.where((t) => t.status == TableStatus.occupied).length;
  int get needsCleaningCount =>
      _tables.where((t) => t.status == TableStatus.needsCleaning).length;

  int get detectedPersonCount => _mappedDetections
      .where((d) => d.isPerson && d.confidence >= _evaluator.confidenceThreshold)
      .length;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final zones = await _storage.loadZones();
    _tables = zones.map((zone) => TableMonitorState(zone: zone)).toList();
    _lastEvalTime = _clock();
    _isLoading = false;
    _startTickTimer();
    notifyListeners();
  }

  void _startTickTimer() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => tickEvaluation(),
    );
  }

  void updatePreviewLayout(Size previewSize, {BoxFit fit = BoxFit.cover}) {
    if (_previewSize == previewSize && _previewFit == fit) return;
    _previewSize = previewSize;
    _previewFit = fit;
    _remapDetections();
  }

  void updateDetections(
    List<DetectedObject> frameDetections, {
    Size? frameSize,
  }) {
    _lastFrameDetections = frameDetections;
    if (frameSize != null && frameSize.width > 0 && frameSize.height > 0) {
      _lastFrameSize = frameSize;
    }
    _remapDetections();
    _evaluateNow();
  }

  void _remapDetections() {
    _mappedDetections = _lastFrameDetections.map((detection) {
      final mappedBox = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: detection.normalizedBox,
        frameSize: _lastFrameSize,
        previewSize: _previewSize,
        fit: _previewFit,
      );
      return DetectedObject(
        className: detection.className,
        confidence: detection.confidence,
        normalizedBox: mappedBox,
      );
    }).toList();
  }

  void tickEvaluation() {
    if (_tables.isEmpty) return;
    _evaluateNow();
  }

  void _evaluateNow() {
    final now = _clock();
    _lastEvalTime = now;
    _tables = _evaluator.evaluateAll(_tables, _mappedDetections, now);
    notifyListeners();
  }

  void setDrawingMode(bool enabled) {
    if (_isDrawingMode == enabled) return;
    _isDrawingMode = enabled;
    notifyListeners();
  }

  void toggleDrawingMode() => setDrawingMode(!_isDrawingMode);

  void toggleDebugMode() {
    _isDebugMode = !_isDebugMode;
    notifyListeners();
  }

  void clearError() {
    _errorKey = null;
    notifyListeners();
  }

  Future<bool> addZone(String name, NormalizedRect rect) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final zone = TableZone(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      rect: rect.clampedToUnit(),
    );

    final updated = [..._tables, TableMonitorState(zone: zone)];
    final saved = await _saveStates(updated);
    if (saved) {
      _tables = updated;
      _isDrawingMode = false;
      _evaluateNow();
    }
    return saved;
  }

  Future<bool> renameZone(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;

    final updated = _tables.map((state) {
      if (state.zone.id != id) return state;
      return state.copyWith(zone: state.zone.copyWith(name: trimmed));
    }).toList();

    final saved = await _saveStates(updated);
    if (saved) {
      _tables = updated;
      notifyListeners();
    }
    return saved;
  }

  Future<bool> deleteZone(String id) async {
    final updated = _tables.where((state) => state.zone.id != id).toList();
    final saved = await _saveStates(updated);
    if (saved) {
      _tables = updated;
      notifyListeners();
    }
    return saved;
  }

  Future<bool> _saveStates(List<TableMonitorState> states) async {
    final zones = states.map((s) => s.zone).toList();
    final ok = await _storage.saveZones(zones);
    if (!ok) {
      _errorKey = 'error_saving_zones';
      notifyListeners();
    }
    return ok;
  }

  TableMonitorState? findZoneAt(Offset normalizedPoint) {
    for (final state in _tables.reversed) {
      if (state.zone.rect.containsPoint(
        normalizedPoint.dx,
        normalizedPoint.dy,
      )) {
        return state;
      }
    }
    return null;
  }

  bool isPersonInsideAnyZone(DetectedObject detection) {
    if (!detection.isPerson ||
        detection.confidence < _evaluator.confidenceThreshold) {
      return false;
    }
    for (final state in _tables) {
      if (state.zone.rect.containsPoint(
        detection.bottomCenterX,
        detection.bottomCenterY,
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }
}
