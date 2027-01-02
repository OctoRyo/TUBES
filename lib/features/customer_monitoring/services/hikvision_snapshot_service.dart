import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_auth/http_auth.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_config.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_error.dart';

class HikvisionSnapshotService {
  static const Duration requestTimeout = Duration(seconds: 5);

  const HikvisionSnapshotService();

  /// Fetches a single JPEG snapshot from Hikvision ISAPI using Digest Auth.
  /// Never stores the image to disk and throws [CctvException] on failure.
  Future<Uint8List> fetchSnapshot(CctvConfig config) async {
    final validationError = config.validate();
    if (validationError != null) {
      throw CctvException(
        type: CctvErrorType.invalidConfig,
        message: validationError,
      );
    }

    final uri = config.snapshotUri;
    if (uri == null) {
      throw const CctvException(
        type: CctvErrorType.invalidConfig,
        message: 'Alamat URL CCTV tidak valid.',
      );
    }

    final client = DigestAuthClient(config.username.trim(), config.password);
    try {
      final response = await client.get(uri).timeout(requestTimeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw CctvException(
          type: CctvErrorType.unauthorized,
          statusCode: response.statusCode,
          message:
              'Username atau password CCTV ditolak (HTTP ${response.statusCode}). Periksa kredensial Anda.',
        );
      }

      if (response.statusCode != 200) {
        throw CctvException(
          type: CctvErrorType.httpError,
          statusCode: response.statusCode,
          message:
              'CCTV merespons dengan status HTTP ${response.statusCode}. Periksa channel atau URL snapshot.',
        );
      }

      final bytes = response.bodyBytes;
      if (bytes.isEmpty || !_looksLikeImage(bytes)) {
        throw const CctvException(
          type: CctvErrorType.invalidImage,
          message:
              'Respons dari CCTV bukan gambar yang valid. Pastikan channel mendukung snapshot JPEG.',
        );
      }

      return bytes;
    } on CctvException {
      rethrow;
    } on TimeoutException {
      throw const CctvException(
        type: CctvErrorType.timeout,
        message:
            'Koneksi ke CCTV timeout (lebih dari 5 detik). Pastikan HP dan CCTV satu jaringan Wi-Fi.',
      );
    } on SocketException {
      throw const CctvException(
        type: CctvErrorType.networkUnreachable,
        message:
            'Tidak dapat terhubung ke alamat IP/port CCTV. Periksa jaringan Wi-Fi, IP, dan port.',
      );
    } on http.ClientException {
      throw const CctvException(
        type: CctvErrorType.networkUnreachable,
        message: 'Gagal terhubung ke CCTV. Periksa koneksi jaringan dan port.',
      );
    } catch (_) {
      throw const CctvException(
        type: CctvErrorType.unknown,
        message: 'Terjadi kesalahan saat mengambil gambar dari CCTV.',
      );
    } finally {
      client.close();
    }
  }

  /// Checks JPEG (FF D8) or PNG (89 50 4E 47) magic bytes.
  static bool _looksLikeImage(Uint8List bytes) {
    if (bytes.length < 4) return false;
    final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
    final isPng =
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    return isJpeg || isPng;
  }
}
