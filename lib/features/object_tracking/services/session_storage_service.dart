import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:tracko/features/object_tracking/models/session_model.dart';

class SessionStorageService {
  static const String _sessionsFileName = 'tracking_sessions.json';

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _sessionsFile async {
    final path = await _localPath;
    return File('$path/$_sessionsFileName');
  }

  Future<List<SessionModel>> loadSessions() async {
    try {
      final file = await _sessionsFile;
      if (!await file.exists()) {
        return [];
      }

      final contents = await file.readAsString();
      final List<dynamic> jsonData = json.decode(contents);
      return jsonData.map((json) => SessionModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveSessions(List<SessionModel> sessions) async {
    try {
      final file = await _sessionsFile;
      final jsonData = sessions.map((s) => s.toJson()).toList();
      await file.writeAsString(json.encode(jsonData));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addSession(SessionModel session) async {
    final sessions = await loadSessions();
    sessions.insert(0, session);
    return await saveSessions(sessions);
  }

  Future<bool> updateSession(SessionModel session) async {
    final sessions = await loadSessions();
    final index = sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      sessions[index] = session;
      return await saveSessions(sessions);
    }
    return false;
  }

  Future<bool> deleteSession(String sessionId) async {
    final sessions = await loadSessions();
    sessions.removeWhere((s) => s.id == sessionId);
    return await saveSessions(sessions);
  }

  Future<void> clearAllSessions() async {
    final file = await _sessionsFile;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
