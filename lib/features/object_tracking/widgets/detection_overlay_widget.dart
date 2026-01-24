import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/features/object_tracking/models/detection_model.dart';
import 'package:tracko/features/object_tracking/utils/distance_calculator.dart';

class DetectionOverlayWidget extends StatelessWidget {
  final TrackingResult? trackingResult;
  final Size screenSize;

  const DetectionOverlayWidget({
    super.key,
    required this.trackingResult,
    required this.screenSize,
  });

  Color _getBoxColor(String className) {
    if (className.toLowerCase().contains('person')) {
      return AppColors.detectionBoxPerson;
    } else if (className.toLowerCase().contains('bag') ||
        className.toLowerCase().contains('backpack') ||
        className.toLowerCase().contains('handbag')) {
      return AppColors.detectionBoxBag;
    }
    return AppColors.detectionBoxDefault;
  }

  @override
  Widget build(BuildContext context) {
    if (trackingResult == null || trackingResult!.objects.isEmpty) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      size: screenSize,
      painter: _DetectionPainter(
        detections: trackingResult!.objects,
        imageWidth: trackingResult!.imageWidth.toDouble(),
        imageHeight: trackingResult!.imageHeight.toDouble(),
        getBoxColor: _getBoxColor,
      ),
    );
  }
}

class _DetectionPainter extends CustomPainter {
  final List<Detection> detections;
  final double imageWidth;
  final double imageHeight;
  final Color Function(String) getBoxColor;

  _DetectionPainter({
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
    required this.getBoxColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / imageWidth;
    final scaleY = size.height / imageHeight;

    for (final detection in detections) {
      final box = detection.boundingBox;
      final rect = Rect.fromLTRB(
        box.x1 * scaleX,
        box.y1 * scaleY,
        box.x2 * scaleX,
        box.y2 * scaleY,
      );

      final boxColor = getBoxColor(detection.className);

      final shadowPaint = Paint()
        ..color = boxColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawRect(rect, shadowPaint);

      final paint = Paint()
        ..color = boxColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(rect, paint);

      final distanceText = detection.estimatedDistance != null
          ? ' ${DistanceCalculator.formatDistance(detection.estimatedDistance)}'
          : '';

      final textSpan = TextSpan(
        text:
            '${detection.className} '
            '${(detection.confidence * 100).toStringAsFixed(0)}% '
            '#${detection.trackId}$distanceText',
        style: TextStyle(
          color: AppColors.textWhite,
          fontSize: 14, // Made smaller
          fontWeight: FontWeight.bold,
          backgroundColor: boxColor,
          shadows: const [
            Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2),
          ],
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      final textOffset = Offset(rect.left, rect.top - textPainter.height - 6);

      final backgroundRect = Rect.fromLTWH(
        textOffset.dx,
        textOffset.dy,
        textPainter.width + 12,
        textPainter.height + 6,
      );

      final backgroundPaint = Paint()..color = boxColor;
      canvas.drawRect(backgroundRect, backgroundPaint);

      textPainter.paint(canvas, textOffset + const Offset(6, 3));
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionPainter oldDelegate) {
    return detections != oldDelegate.detections;
  }
}
