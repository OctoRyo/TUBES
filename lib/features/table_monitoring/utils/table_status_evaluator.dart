import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';
import 'package:tracko/features/table_monitoring/services/cleanliness_detector.dart';

class TableStatusEvaluator {
  final Duration debounceDuration;
  final Duration dropoutTolerance;
  final double confidenceThreshold;
  final TableCleanlinessDetector cleanlinessDetector;

  const TableStatusEvaluator({
    this.debounceDuration = const Duration(seconds: 5),
    this.dropoutTolerance = const Duration(seconds: 1),
    this.confidenceThreshold = 0.45,
    this.cleanlinessDetector = const NoOpCleanlinessDetector(),
  });

  bool isZoneOccupied(TableZone zone, List<DetectedObject> detections) {
    for (final detection in detections) {
      if (!detection.isPerson) continue;
      if (detection.confidence < confidenceThreshold) continue;
      if (zone.rect.containsPoint(
        detection.bottomCenterX,
        detection.bottomCenterY,
      )) {
        return true;
      }
    }
    return false;
  }

  TableStatus resolveDesiredStatus(
    TableZone zone,
    List<DetectedObject> detections,
    bool rawOccupied,
  ) {
    if (rawOccupied) {
      return TableStatus.occupied;
    }

    if (cleanlinessDetector.isModelAvailable &&
        zone.dirtyDishDetectionEnabled) {
      final needsCleaning = cleanlinessDetector.checkNeedsCleaning(
        zone: zone,
        detections: detections,
      );
      if (needsCleaning == true) {
        return TableStatus.needsCleaning;
      }
    }

    return TableStatus.empty;
  }

  TableMonitorState evaluateZone(
    TableMonitorState current,
    List<DetectedObject> detections,
    DateTime now,
  ) {
    final rawOccupied = isZoneOccupied(current.zone, detections);
    final desiredStatus = resolveDesiredStatus(
      current.zone,
      detections,
      rawOccupied,
    );

    if (desiredStatus == current.status) {
      if (!current.hasPendingTransition) {
        return current.copyWith(isRawOccupied: rawOccupied);
      }

      final mismatchSince = current.pendingMismatchSince ?? now;
      if (now.difference(mismatchSince) < dropoutTolerance) {
        return current.copyWith(
          isRawOccupied: rawOccupied,
          pendingMismatchSince: mismatchSince,
        );
      }

      return current.copyWith(
        isRawOccupied: rawOccupied,
        clearPendingStatus: true,
        clearPendingSince: true,
        clearPendingMismatchSince: true,
      );
    }

    if (current.pendingStatus == desiredStatus && current.pendingSince != null) {
      if (now.difference(current.pendingSince!) >= debounceDuration) {
        return current.copyWith(
          status: desiredStatus,
          isRawOccupied: rawOccupied,
          clearPendingStatus: true,
          clearPendingSince: true,
          clearPendingMismatchSince: true,
        );
      }

      return current.copyWith(
        isRawOccupied: rawOccupied,
        clearPendingMismatchSince: true,
      );
    }

    if (current.hasPendingTransition) {
      final mismatchSince = current.pendingMismatchSince ?? now;
      if (now.difference(mismatchSince) < dropoutTolerance) {
        return current.copyWith(
          isRawOccupied: rawOccupied,
          pendingMismatchSince: mismatchSince,
        );
      }
    }

    return current.copyWith(
      isRawOccupied: rawOccupied,
      pendingStatus: desiredStatus,
      pendingSince: now,
      clearPendingMismatchSince: true,
    );
  }

  List<TableMonitorState> evaluateAll(
    List<TableMonitorState> states,
    List<DetectedObject> detections,
    DateTime now,
  ) {
    return states.map((s) => evaluateZone(s, detections, now)).toList();
  }
}
