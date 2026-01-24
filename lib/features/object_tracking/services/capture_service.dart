import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CaptureService {
  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true;
  }

  Future<String?> captureScreenshot(GlobalKey key, String fileName) async {
    try {
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        return null;
      }

      RenderRepaintBoundary? boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final trackoDir = Directory('${directory.path}/Tracko/Screenshots');
      if (!await trackoDir.exists()) {
        await trackoDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${trackoDir.path}/${fileName}_$timestamp.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      return file.path;
    } catch (e) {
      return null;
    }
  }

  Future<List<String>> getScreenshots() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final trackoDir = Directory('${directory.path}/Tracko/Screenshots');

      if (!await trackoDir.exists()) {
        return [];
      }

      final files = trackoDir
          .listSync()
          .where((item) => item is File && item.path.endsWith('.png'))
          .map((item) => item.path)
          .toList();

      files.sort((a, b) => b.compareTo(a));
      return files;
    } catch (e) {
      return [];
    }
  }

  Future<bool> deleteScreenshot(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
