import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';

class TrackingInfoWidget extends StatelessWidget {
  final int objectCount;
  final int activeTrackCount;
  final bool isConnected;
  final double fps;

  const TrackingInfoWidget({
    super.key,
    required this.objectCount,
    required this.activeTrackCount,
    required this.isConnected,
    required this.fps,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isConnected ? AppColors.connected : AppColors.disconnected,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${localization.translate('total_objects')}: $objectCount',
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${localization.translate('active_tracks')}: $activeTrackCount',
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${localization.translate('fps')}: ${fps.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
