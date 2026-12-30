import 'dart:ui';
import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class ParsedYoloFrame {
  final List<DetectedObject> detections;
  final Size? frameSize;

  const ParsedYoloFrame({required this.detections, this.frameSize});
}

class YoloStreamAdapter {
  YoloStreamAdapter._();

  static ParsedYoloFrame parse(Map<String, dynamic> streamData) {
    final rawWidth = streamData['imageWidth'];
    final rawHeight = streamData['imageHeight'];
    Size? frameSize;
    if (rawWidth is num && rawHeight is num && rawWidth > 0 && rawHeight > 0) {
      frameSize = Size(rawWidth.toDouble(), rawHeight.toDouble());
    }

    final rawDetections = streamData['detections'];
    if (rawDetections is! List) {
      return ParsedYoloFrame(detections: const [], frameSize: frameSize);
    }

    final detections = <DetectedObject>[];
    for (final item in rawDetections) {
      if (item is! Map) continue;
      final className = item['className'];
      final confidence = item['confidence'];
      final normalizedBox = item['normalizedBox'];
      if (className is! String || confidence is! num || normalizedBox is! Map) {
        continue;
      }

      final left = normalizedBox['left'];
      final top = normalizedBox['top'];
      final right = normalizedBox['right'];
      final bottom = normalizedBox['bottom'];
      if (left is! num || top is! num || right is! num || bottom is! num) {
        continue;
      }

      detections.add(
        DetectedObject(
          className: className,
          confidence: confidence.toDouble(),
          normalizedBox: NormalizedRect(
            left: left.toDouble(),
            top: top.toDouble(),
            right: right.toDouble(),
            bottom: bottom.toDouble(),
          ),
        ),
      );
    }

    return ParsedYoloFrame(detections: detections, frameSize: frameSize);
  }
}
