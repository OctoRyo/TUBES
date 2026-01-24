import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:tracko/core/services/tracking_api_service.dart';
import 'package:tracko/features/object_tracking/models/detection_model.dart';
import 'package:tracko/features/object_tracking/utils/distance_calculator.dart';

class TrackingController extends ChangeNotifier {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  TrackingResult? _lastTrackingResult;
  bool _isTracking = false;
  bool _isProcessing = false;
  bool _isConnected = false;
  bool _isSwitchingCamera = false;
  Timer? _trackingTimer;
  String? _error;
  int _frameCount = 0;
  DateTime? _lastFpsTime;
  double _fps = 0.0;
  FlashMode _flashMode = FlashMode.off;

  final TrackingApiService _apiService = TrackingApiService();

  CameraController? get cameraController => _cameraController;
  TrackingResult? get lastTrackingResult => _lastTrackingResult;
  bool get isTracking => _isTracking;
  bool get isProcessing => _isProcessing;
  bool get isConnected => _isConnected;
  bool get isSwitchingCamera => _isSwitchingCamera;
  String? get error => _error;
  double get fps => _fps;
  FlashMode get flashMode => _flashMode;
  bool get isCameraInitialized =>
      _cameraController?.value.isInitialized ?? false;

  Future<void> initializeCamera() async {
    try {
      _error = null;
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        _error = 'No cameras available';
        notifyListeners();
        return;
      }

      _cameraController = CameraController(
        _cameras[0],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to initialize camera: $e';
      notifyListeners();
    }
  }

  Future<void> checkServerConnection() async {
    _isConnected = await _apiService.checkServerHealth();
    notifyListeners();
  }

  Future<void> startTracking() async {
    if (_isTracking || _cameraController == null) return;

    await checkServerConnection();

    if (!_isConnected) {
      _error = 'Backend server not connected';
      notifyListeners();
      return;
    }

    _isTracking = true;
    _error = null;
    notifyListeners();

    _trackingTimer = Timer.periodic(
      const Duration(
        milliseconds: 50,
      ), // Increased from 80ms to 50ms for ~20 FPS
      (_) => _captureAndTrack(),
    );
  }

  Future<void> _captureAndTrack() async {
    if (_isProcessing || _cameraController == null) return;
    if (!_cameraController!.value.isInitialized) return;

    _isProcessing = true;

    try {
      final image = await _cameraController!.takePicture();
      final imageFile = File(image.path);

      final result = await _apiService.trackObjects(imageFile);
      final trackingResult = TrackingResult.fromJson(result);

      // Filter detections by confidence threshold (minimum 50%)
      final detectionsWithDistance = trackingResult.objects
          .where(
            (detection) => detection.confidence >= 0.5,
          ) // Filter low confidence
          .map((detection) {
            final boxHeight =
                detection.boundingBox.y2 - detection.boundingBox.y1;
            final estimatedDist = DistanceCalculator.estimateDistance(
              detection.className,
              boxHeight,
              trackingResult.imageHeight.toDouble(),
            );

            return Detection(
              classId: detection.classId,
              className: detection.className,
              confidence: detection.confidence,
              trackId: detection.trackId,
              boundingBox: detection.boundingBox,
              estimatedDistance: estimatedDist,
            );
          })
          .toList();

      _lastTrackingResult = TrackingResult(
        success: trackingResult.success,
        count: trackingResult.count,
        objects: detectionsWithDistance,
        imageWidth: trackingResult.imageWidth,
        imageHeight: trackingResult.imageHeight,
      );

      await imageFile.delete();

      _updateFps();
      _error = null;
    } catch (e) {
      _error = 'Tracking error: $e';
      await stopTracking();
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void _updateFps() {
    _frameCount++;
    final now = DateTime.now();

    if (_lastFpsTime == null) {
      _lastFpsTime = now;
      return;
    }

    final elapsed = now.difference(_lastFpsTime!).inMilliseconds;
    if (elapsed >= 1000) {
      _fps = (_frameCount * 1000) / elapsed;
      _frameCount = 0;
      _lastFpsTime = now;
    }
  }

  Future<void> stopTracking() async {
    _isTracking = false;
    _isProcessing = false;
    _trackingTimer?.cancel();
    _trackingTimer = null;
    _lastTrackingResult = null;
    notifyListeners();
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;

    // Stop tracking if active before switching camera
    if (_isTracking) {
      await stopTracking();
    }

    // Set switching state to show loading and prevent preview errors
    _isSwitchingCamera = true;
    notifyListeners();

    final currentIndex = _cameras.indexOf(_cameraController!.description);
    final nextIndex = (currentIndex + 1) % _cameras.length;

    await _cameraController?.dispose();

    _cameraController = CameraController(
      _cameras[nextIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    _isSwitchingCamera = false;
    notifyListeners();
  }

  Future<void> setFlashMode(FlashMode mode) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.setFlashMode(mode);
      _flashMode = mode;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to set flash mode: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }
}
