import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class TrackingApiService {
  static const String baseUrl = 'http://192.168.0.177:8000';
  static const Duration timeout = Duration(seconds: 10);

  Future<Map<String, dynamic>> trackObjects(File imageFile) async {
    try {
      final uri = Uri.parse('$baseUrl/track');
      final request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamedResponse = await request.send().timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to track objects: $e');
    }
  }

  Future<bool> checkServerHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final response = await http.get(uri).timeout(const Duration(seconds: 3));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getServerStatus() async {
    try {
      final uri = Uri.parse('$baseUrl/');
      final response = await http.get(uri).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return {'status': 'error', 'model_loaded': false};
      }
    } catch (e) {
      return {'status': 'offline', 'model_loaded': false};
    }
  }
}
