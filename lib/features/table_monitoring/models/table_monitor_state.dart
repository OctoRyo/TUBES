import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';

class TableMonitorState {
  final TableZone zone;
  final TableStatus status;
  final bool isRawOccupied;
  final TableStatus? pendingStatus;
  final DateTime? pendingSince;
  final DateTime? pendingMismatchSince;

  const TableMonitorState({
    required this.zone,
    this.status = TableStatus.empty,
    this.isRawOccupied = false,
    this.pendingStatus,
    this.pendingSince,
    this.pendingMismatchSince,
  });

  bool get hasPendingTransition =>
      pendingStatus != null && pendingSince != null;

  Duration elapsedPending(DateTime now) {
    if (pendingSince == null) return Duration.zero;
    final diff = now.difference(pendingSince!);
    return diff.isNegative ? Duration.zero : diff;
  }

  double pendingProgress(DateTime now, Duration debounceDuration) {
    if (!hasPendingTransition || debounceDuration.inMilliseconds <= 0) {
      return 0.0;
    }
    return (elapsedPending(now).inMilliseconds /
            debounceDuration.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  Duration remainingTime(DateTime now, Duration debounceDuration) {
    if (!hasPendingTransition) return Duration.zero;
    final remaining = debounceDuration - elapsedPending(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  TableMonitorState copyWith({
    TableZone? zone,
    TableStatus? status,
    bool? isRawOccupied,
    TableStatus? pendingStatus,
    DateTime? pendingSince,
    DateTime? pendingMismatchSince,
    bool clearPendingStatus = false,
    bool clearPendingSince = false,
    bool clearPendingMismatchSince = false,
  }) {
    return TableMonitorState(
      zone: zone ?? this.zone,
      status: status ?? this.status,
      isRawOccupied: isRawOccupied ?? this.isRawOccupied,
      pendingStatus: clearPendingStatus
          ? null
          : (pendingStatus ?? this.pendingStatus),
      pendingSince: clearPendingSince
          ? null
          : (pendingSince ?? this.pendingSince),
      pendingMismatchSince: clearPendingMismatchSince
          ? null
          : (pendingMismatchSince ?? this.pendingMismatchSince),
    );
  }
}
