import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/utils/table_status_style.dart';

class TableZoneOverlay extends StatelessWidget {
  final List<TableMonitorState> tables;
  final List<DetectedObject> detections;
  final NormalizedRect? draftRect;
  final bool isDebugMode;
  final double confidenceThreshold;
  final DateTime now;
  final Duration debounceDuration;
  final Map<TableStatus, String> statusLabels;
  final bool Function(DetectedObject detection) isPersonInsideAnyZone;

  const TableZoneOverlay({
    super.key,
    required this.tables,
    required this.detections,
    required this.draftRect,
    required this.isDebugMode,
    required this.confidenceThreshold,
    required this.now,
    required this.debounceDuration,
    required this.statusLabels,
    required this.isPersonInsideAnyZone,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ClipRect(
        child: CustomPaint(
          size: Size.infinite,
          painter: _TableZonePainter(
            tables: tables,
            detections: detections,
            draftRect: draftRect,
            isDebugMode: isDebugMode,
            confidenceThreshold: confidenceThreshold,
            now: now,
            debounceDuration: debounceDuration,
            statusLabels: statusLabels,
            isPersonInsideAnyZone: isPersonInsideAnyZone,
          ),
        ),
      ),
    );
  }
}

class _TableZonePainter extends CustomPainter {
  final List<TableMonitorState> tables;
  final List<DetectedObject> detections;
  final NormalizedRect? draftRect;
  final bool isDebugMode;
  final double confidenceThreshold;
  final DateTime now;
  final Duration debounceDuration;
  final Map<TableStatus, String> statusLabels;
  final bool Function(DetectedObject detection) isPersonInsideAnyZone;

  _TableZonePainter({
    required this.tables,
    required this.detections,
    required this.draftRect,
    required this.isDebugMode,
    required this.confidenceThreshold,
    required this.now,
    required this.debounceDuration,
    required this.statusLabels,
    required this.isPersonInsideAnyZone,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final state in tables) {
      _drawTableZone(canvas, size, state);
    }

    if (draftRect != null) {
      final rect = draftRect!.toRect(size);
      final fill = Paint()
        ..color = AppColors.zoneDraft.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      final border = Paint()
        ..color = AppColors.zoneDraft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, border);
    }

    if (isDebugMode) {
      for (final detection in detections) {
        _drawDebugDetection(canvas, size, detection);
      }
    }
  }

  void _drawTableZone(Canvas canvas, Size size, TableMonitorState state) {
    final rect = state.zone.rect.toRect(size);
    final color = TableStatusStyle.colorFor(state.status);

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, borderPaint);

    final label = statusLabels[state.status] ?? state.status.defaultLabel;
    final badgeText = '${state.zone.name} • $label';
    _drawLabelBadge(canvas, rect.topLeft, badgeText, color, size);

    if (state.hasPendingTransition) {
      final progress = state.pendingProgress(now, debounceDuration);
      final barHeight = 5.0;
      final barRect = Rect.fromLTWH(
        rect.left,
        rect.bottom - barHeight,
        rect.width,
        barHeight,
      );
      final trackPaint = Paint()
        ..color = AppColors.textPrimary.withValues(alpha: 0.45);
      final progressPaint = Paint()
        ..color = TableStatusStyle.colorFor(state.pendingStatus!);
      canvas.drawRect(barRect, trackPaint);
      canvas.drawRect(
        Rect.fromLTWH(
          barRect.left,
          barRect.top,
          barRect.width * progress,
          barHeight,
        ),
        progressPaint,
      );
    }
  }

  void _drawDebugDetection(Canvas canvas, Size size, DetectedObject detection) {
    final rect = detection.normalizedBox.toRect(size);
    final isPerson = detection.isPerson;
    final aboveThreshold = detection.confidence >= confidenceThreshold;
    final isInside = isPersonInsideAnyZone(detection);

    final Color boxColor;
    if (isPerson) {
      boxColor = !aboveThreshold
          ? AppColors.textSecondary
          : (isInside ? AppColors.debugPersonInside : AppColors.debugPersonBox);
    } else {
      boxColor = AppColors.debugOtherBox;
    }

    final boxPaint = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isPerson ? 2.5 : 1.5;

    canvas.drawRect(rect, boxPaint);

    final pct = (detection.confidence * 100).toStringAsFixed(0);
    _drawLabelBadge(
      canvas,
      rect.topLeft,
      '${detection.className} $pct%',
      boxColor.withValues(alpha: 0.85),
      size,
      fontSize: 10,
    );

    if (isPerson) {
      final anchor = detection.bottomCenterForSize(size);
      final outerPaint = Paint()
        ..color = AppColors.textWhite
        ..style = PaintingStyle.fill;
      final innerPaint = Paint()
        ..color = boxColor
        ..style = PaintingStyle.fill;
      final linePaint = Paint()
        ..color = boxColor
        ..strokeWidth = 2;

      canvas.drawLine(
        Offset(anchor.dx - 10, anchor.dy),
        Offset(anchor.dx + 10, anchor.dy),
        linePaint,
      );
      canvas.drawLine(
        Offset(anchor.dx, anchor.dy - 10),
        Offset(anchor.dx, anchor.dy + 10),
        linePaint,
      );
      canvas.drawCircle(anchor, 7, outerPaint);
      canvas.drawCircle(anchor, 5, innerPaint);
    }
  }

  void _drawLabelBadge(
    Canvas canvas,
    Offset anchor,
    String text,
    Color backgroundColor,
    Size canvasSize, {
    double fontSize = 11,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: AppColors.textWhite,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeWidth = textPainter.width + 10;
    final badgeHeight = textPainter.height + 6;
    final dx = anchor.dx.clamp(
      0.0,
      (canvasSize.width - badgeWidth).clamp(0.0, canvasSize.width),
    );
    final rawDy = anchor.dy - badgeHeight - 2;
    final dy = rawDy < 0
        ? anchor.dy.clamp(0.0, canvasSize.height - badgeHeight)
        : rawDy;

    final badgeRect = Rect.fromLTWH(dx, dy, badgeWidth, badgeHeight);
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, const Radius.circular(4)),
      Paint()..color = backgroundColor,
    );
    textPainter.paint(canvas, Offset(dx + 5, dy + 3));
  }

  @override
  bool shouldRepaint(covariant _TableZonePainter oldDelegate) => true;
}
