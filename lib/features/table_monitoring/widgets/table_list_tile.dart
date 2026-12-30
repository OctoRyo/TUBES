import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/utils/table_status_style.dart';

class TableListTile extends StatelessWidget {
  final TableMonitorState state;
  final DateTime now;
  final Duration debounceDuration;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const TableListTile({
    super.key,
    required this.state,
    required this.now,
    required this.debounceDuration,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final statusColor = TableStatusStyle.colorFor(state.status);
    final statusLabel = localization.translate(state.status.translationKey);
    final pendingStatus = state.pendingStatus;
    final remainingSeconds =
        (state.remainingTime(now, debounceDuration).inMilliseconds / 1000.0)
            .clamp(0.0, debounceDuration.inSeconds.toDouble());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: statusColor.withValues(alpha: 0.16),
              foregroundColor: statusColor,
              child: Icon(TableStatusStyle.iconFor(state.status)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.zone.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (pendingStatus != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${localization.translate('pending_transition')} '
                      '${localization.translate(pendingStatus.translationKey)} '
                      '(${remainingSeconds.toStringAsFixed(1)}s)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              tooltip: localization.translate('rename'),
              onPressed: onRename,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              tooltip: localization.translate('delete'),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
