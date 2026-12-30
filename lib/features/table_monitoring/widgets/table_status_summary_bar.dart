import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';

class TableStatusSummaryBar extends StatelessWidget {
  final int emptyCount;
  final int occupiedCount;
  final int needsCleaningCount;
  final bool compact;

  const TableStatusSummaryBar({
    super.key,
    required this.emptyCount,
    required this.occupiedCount,
    required this.needsCleaningCount,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: compact
            ? AppColors.textPrimary.withValues(alpha: 0.65)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: compact
            ? null
            : Border.all(color: AppColors.textSecondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _SummaryChip(
            color: AppColors.tableEmpty,
            label: localization.translate('status_empty_short'),
            count: emptyCount,
            compact: compact,
          ),
          SizedBox(width: compact ? 10 : 8),
          _SummaryChip(
            color: AppColors.tableOccupied,
            label: localization.translate('status_occupied_short'),
            count: occupiedCount,
            compact: compact,
          ),
          SizedBox(width: compact ? 10 : 8),
          _SummaryChip(
            color: AppColors.tableNeedsCleaning,
            label: localization.translate('status_needs_cleaning_short'),
            count: needsCleaningCount,
            compact: compact,
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final bool compact;

  const _SummaryChip({
    required this.color,
    required this.label,
    required this.count,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: TextStyle(
            color: compact ? AppColors.textWhite : AppColors.textPrimary,
            fontSize: compact ? 12 : 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
