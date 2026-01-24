import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/object_tracking/screens/session_history_screen.dart';

class TrackingDrawer extends StatelessWidget {
  const TrackingDrawer({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.construction, color: AppColors.warning),
            const SizedBox(width: 12),
            const Text('Coming Soon'),
          ],
        ),
        content: Text(
          '$feature is currently under development and will be available in a future update.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.center_focus_strong,
                  size: 40,
                  color: AppColors.textWhite,
                ),
                const SizedBox(height: 8),
                Text(
                  localization.translate('object_tracking'),
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildSection(
            context,
            localization.translate('recording_capture'),
            Icons.videocam_rounded,
            [
              _DrawerItem(
                Icons.camera_alt,
                localization.translate('take_screenshot'),
                () =>
                    _showComingSoon(context, 'Screenshot capture from drawer'),
              ),
              _DrawerItem(
                Icons.fiber_manual_record,
                localization.translate('record_video'),
                () => _showComingSoon(context, 'Video recording'),
              ),
              _DrawerItem(
                Icons.history,
                localization.translate('session_history'),
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SessionHistoryScreen(),
                    ),
                  );
                },
              ),
              _DrawerItem(
                Icons.file_download,
                localization.translate('export_data'),
                () => _showComingSoon(context, 'Data export'),
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            localization.translate('analytics'),
            Icons.analytics_rounded,
            [
              _DrawerItem(
                Icons.bar_chart,
                localization.translate('detection_stats'),
                () => _showComingSoon(context, 'Detection statistics'),
              ),
              _DrawerItem(
                Icons.speed,
                localization.translate('speed_estimation'),
                () => _showComingSoon(context, 'Speed estimation'),
              ),
              _DrawerItem(
                Icons.timer,
                localization.translate('dwell_time'),
                () => _showComingSoon(context, 'Dwell time tracking'),
              ),
              _DrawerItem(
                Icons.wb_sunny,
                localization.translate('heat_map'),
                () => _showComingSoon(context, 'Heat map visualization'),
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            localization.translate('advanced_tracking'),
            Icons.track_changes_rounded,
            [
              _DrawerItem(
                Icons.crop_square,
                localization.translate('zone_detection'),
                () => _showComingSoon(context, 'Zone detection'),
              ),
              _DrawerItem(
                Icons.timeline,
                localization.translate('path_tracking'),
                () => _showComingSoon(context, 'Path tracking'),
              ),
              _DrawerItem(
                Icons.filter_list,
                localization.translate('object_filtering'),
                () => _showComingSoon(context, 'Object filtering'),
              ),
              _DrawerItem(
                Icons.my_location,
                localization.translate('focus_mode'),
                () => _showComingSoon(context, 'Focus mode'),
              ),
              _DrawerItem(
                Icons.warning_amber,
                localization.translate('collision_alerts'),
                () => _showComingSoon(context, 'Collision alerts'),
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            localization.translate('settings'),
            Icons.settings_rounded,
            [
              _DrawerItem(
                Icons.tune,
                localization.translate('tracking_settings'),
                () => _showComingSoon(context, 'Tracking settings'),
              ),
              _DrawerItem(
                Icons.model_training,
                localization.translate('model_selection'),
                () => _showComingSoon(context, 'Model selection'),
              ),
              _DrawerItem(
                Icons.notifications,
                localization.translate('alerts_config'),
                () => _showComingSoon(context, 'Alerts configuration'),
              ),
              _DrawerItem(
                Icons.palette,
                localization.translate('ui_customization'),
                () => _showComingSoon(context, 'UI customization'),
              ),
            ],
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.share, color: AppColors.accent),
            title: Text(localization.translate('share')),
            onTap: () {
              Navigator.pop(context);
              _showComingSoon(context, 'Share functionality');
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.info),
            title: Text(localization.translate('about')),
            onTap: () {
              Navigator.pop(context);
              _showComingSoon(context, 'About');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<_DrawerItem> items,
  ) {
    return ExpansionTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      children: items
          .map(
            (item) => ListTile(
              leading: Icon(
                item.icon,
                size: 20,
                color: AppColors.textSecondary,
              ),
              title: Text(item.title, style: const TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(context);
                item.onTap();
              },
            ),
          )
          .toList(),
    );
  }
}

class _DrawerItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _DrawerItem(this.icon, this.title, this.onTap);
}
