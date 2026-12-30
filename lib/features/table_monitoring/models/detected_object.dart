import 'dart:ui';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class DetectedObject {
  final String className;
  final double confidence;
  final NormalizedRect normalizedBox;

  const DetectedObject({
    required this.className,
    required this.confidence,
    required this.normalizedBox,
  });

  bool get isPerson => className.trim().toLowerCase() == 'person';

  double get bottomCenterX => normalizedBox.bottomCenterX;
  double get bottomCenterY => normalizedBox.bottomCenterY;

  Offset bottomCenterForSize(Size size) {
    return Offset(bottomCenterX * size.width, bottomCenterY * size.height);
  }
}
