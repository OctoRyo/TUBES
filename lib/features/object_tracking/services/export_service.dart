import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:tracko/features/object_tracking/models/session_model.dart';

class ExportService {
  Future<String?> exportToJson(
    List<SessionModel> sessions,
    String fileName,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${directory.path}/Tracko/Exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${exportDir.path}/${fileName}_$timestamp.json');

      final jsonData = sessions.map((s) => s.toJson()).toList();
      final prettyJson = const JsonEncoder.withIndent('  ').convert(jsonData);

      await file.writeAsString(prettyJson);
      return file.path;
    } catch (e) {
      return null;
    }
  }

  Future<String?> exportToCsv(
    List<SessionModel> sessions,
    String fileName,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${directory.path}/Tracko/Exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${exportDir.path}/${fileName}_$timestamp.csv');

      final csvContent = StringBuffer();
      csvContent.writeln(
        'ID,Start Time,End Time,Duration (s),Total Detections,Average FPS,Objects Detected',
      );

      for (final session in sessions) {
        final duration = session.duration.inSeconds;
        final objects = session.objectCounts.entries
            .map((e) => '${e.key}:${e.value}')
            .join('; ');

        csvContent.writeln(
          '${session.id},'
          '${session.startTime.toIso8601String()},'
          '${session.endTime?.toIso8601String() ?? "Active"},'
          '$duration,'
          '${session.totalDetections},'
          '${session.averageFps.toStringAsFixed(1)},'
          '"$objects"',
        );
      }

      await file.writeAsString(csvContent.toString());
      return file.path;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> generateSessionReport(
    SessionModel session,
  ) async {
    return {
      'session_id': session.id,
      'start_time': session.startTime.toIso8601String(),
      'end_time': session.endTime?.toIso8601String(),
      'duration_seconds': session.duration.inSeconds,
      'total_detections': session.totalDetections,
      'average_fps': session.averageFps,
      'object_counts': session.objectCounts,
      'most_detected':
          session.objectCounts.entries
              .fold<MapEntry<String, int>?>(
                null,
                (prev, curr) =>
                    prev == null || curr.value > prev.value ? curr : prev,
              )
              ?.key ??
          'None',
    };
  }
}
