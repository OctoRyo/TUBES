import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class CoordinateMapper {
  CoordinateMapper._();

  static NormalizedRect mapFrameRectToPreviewNormalized({
    required NormalizedRect frameBox,
    required Size? frameSize,
    required Size previewSize,
    BoxFit fit = BoxFit.cover,
  }) {
    if (frameSize == null ||
        frameSize.width <= 0 ||
        frameSize.height <= 0 ||
        previewSize.width <= 0 ||
        previewSize.height <= 0 ||
        fit == BoxFit.fill) {
      return frameBox;
    }

    final scaleX = previewSize.width / frameSize.width;
    final scaleY = previewSize.height / frameSize.height;

    final double scale;
    switch (fit) {
      case BoxFit.cover:
        scale = math.max(scaleX, scaleY);
        break;
      case BoxFit.contain:
        scale = math.min(scaleX, scaleY);
        break;
      default:
        return frameBox;
    }

    final displayedWidth = frameSize.width * scale;
    final displayedHeight = frameSize.height * scale;
    final offsetX = (previewSize.width - displayedWidth) / 2.0;
    final offsetY = (previewSize.height - displayedHeight) / 2.0;

    return NormalizedRect(
      left: (frameBox.left * displayedWidth + offsetX) / previewSize.width,
      top: (frameBox.top * displayedHeight + offsetY) / previewSize.height,
      right: (frameBox.right * displayedWidth + offsetX) / previewSize.width,
      bottom: (frameBox.bottom * displayedHeight + offsetY) / previewSize.height,
    );
  }
}
