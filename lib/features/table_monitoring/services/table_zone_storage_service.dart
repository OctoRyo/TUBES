import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';

class TableZoneStorageService {
  static const String _fileName = 'table_zones.json';

  Future<File> get _storageFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  Future<List<TableZone>> loadZones() async {
    try {
      final file = await _storageFile;
      if (!await file.exists()) return [];
      final contents = await file.readAsString();
      final decoded = json.decode(contents);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TableZone.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveZones(List<TableZone> zones) async {
    try {
      final file = await _storageFile;
      final encoded = json.encode(zones.map((z) => z.toJson()).toList());
      await file.writeAsString(encoded);
      return true;
    } catch (_) {
      return false;
    }
  }
}
