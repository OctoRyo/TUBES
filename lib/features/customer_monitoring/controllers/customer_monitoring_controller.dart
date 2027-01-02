import 'package:flutter/foundation.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_config.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_error.dart';
import 'package:tracko/features/customer_monitoring/services/cctv_credential_storage.dart';
import 'package:tracko/features/customer_monitoring/services/hikvision_snapshot_service.dart';

class CustomerMonitoringController extends ChangeNotifier {
  final CctvCredentialStorage _credentialStorage;
  final HikvisionSnapshotService _snapshotService;

  CctvConfig _config = const CctvConfig();
  bool _initialized = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isTesting = false;
  bool? _lastTestSuccess;
  String? _lastTestMessage;
  CctvException? _lastError;

  CustomerMonitoringController({
    CctvCredentialStorage? credentialStorage,
    HikvisionSnapshotService? snapshotService,
  }) : _credentialStorage = credentialStorage ?? const CctvCredentialStorage(),
       _snapshotService = snapshotService ?? const HikvisionSnapshotService();

  CctvConfig get config => _config;
  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isTesting => _isTesting;
  bool get isConfigured => _config.isComplete;
  bool? get lastTestSuccess => _lastTestSuccess;
  String? get lastTestMessage => _lastTestMessage;
  CctvException? get lastError => _lastError;

  Future<void> initialize() async {
    if (_initialized || _isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      _config = await _credentialStorage.loadConfig();
      _lastError = null;
    } catch (_) {
      _lastError = const CctvException(
        type: CctvErrorType.unknown,
        message: 'Gagal memuat pengaturan CCTV dari penyimpanan aman.',
      );
    } finally {
      _isLoading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  Future<String?> saveConfig(CctvConfig newConfig) async {
    final validationError = newConfig.validate();
    if (validationError != null) {
      return validationError;
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _credentialStorage.saveConfig(newConfig);
      _config = newConfig;
      _lastError = null;
      return null;
    } catch (_) {
      return 'Gagal menyimpan pengaturan CCTV ke penyimpanan aman.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> clearConfig() async {
    _isSaving = true;
    notifyListeners();

    try {
      await _credentialStorage.clearConfig();
      _config = const CctvConfig();
      _lastError = null;
      _lastTestSuccess = null;
      _lastTestMessage = null;
      return null;
    } catch (_) {
      return 'Gagal menghapus pengaturan CCTV.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearTestFeedback() {
    if (_lastTestSuccess == null && _lastTestMessage == null) return;
    _lastTestSuccess = null;
    _lastTestMessage = null;
    notifyListeners();
  }

  Future<bool> testConnection(CctvConfig targetConfig) async {
    if (_isTesting) return false;

    final validationError = targetConfig.validate();
    if (validationError != null) {
      _lastTestSuccess = false;
      _lastTestMessage = validationError;
      notifyListeners();
      return false;
    }

    _isTesting = true;
    _lastTestSuccess = null;
    _lastTestMessage = 'Menghubungkan ke CCTV...';
    notifyListeners();

    try {
      final bytes = await _snapshotService.fetchSnapshot(targetConfig);
      final sizeKb = (bytes.length / 1024).toStringAsFixed(1);
      _lastTestSuccess = true;
      _lastTestMessage =
          'Koneksi berhasil! Snapshot diterima ($sizeKb KB).';
      _lastError = null;
      return true;
    } on CctvException catch (error) {
      _lastTestSuccess = false;
      _lastTestMessage = error.message;
      _lastError = error;
      return false;
    } catch (_) {
      _lastTestSuccess = false;
      _lastTestMessage = 'Gagal terhubung ke CCTV. Silakan coba lagi.';
      return false;
    } finally {
      _isTesting = false;
      notifyListeners();
    }
  }
}
