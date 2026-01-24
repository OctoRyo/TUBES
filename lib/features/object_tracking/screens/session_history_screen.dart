import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/object_tracking/models/session_model.dart';
import 'package:tracko/features/object_tracking/services/session_storage_service.dart';
import 'package:tracko/features/object_tracking/services/export_service.dart';
import 'package:tracko/common/widgets/custom_snackbar.dart';

class SessionHistoryScreen extends StatefulWidget {
  const SessionHistoryScreen({super.key});

  @override
  State<SessionHistoryScreen> createState() => _SessionHistoryScreenState();
}

class _SessionHistoryScreenState extends State<SessionHistoryScreen> {
  final SessionStorageService _storage = SessionStorageService();
  final ExportService _export = ExportService();
  List<SessionModel> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    final sessions = await _storage.loadSessions();
    setState(() {
      _sessions = sessions;
      _isLoading = false;
    });
  }

  Future<void> _deleteSession(String id) async {
    final success = await _storage.deleteSession(id);
    if (success) {
      await _loadSessions();
      if (mounted) {
        CustomSnackbar.showSuccess(context, 'Session deleted');
      }
    }
  }

  Future<void> _exportAllToJson() async {
    final path = await _export.exportToJson(_sessions, 'sessions');
    if (mounted) {
      if (path != null) {
        CustomSnackbar.showSuccess(
          context,
          AppLocalizations.of(context)!.translate('export_success'),
        );
      } else {
        CustomSnackbar.showError(context, 'Export failed');
      }
    }
  }

  Future<void> _exportAllToCsv() async {
    final path = await _export.exportToCsv(_sessions, 'sessions');
    if (mounted) {
      if (path != null) {
        CustomSnackbar.showSuccess(
          context,
          AppLocalizations.of(context)!.translate('export_success'),
        );
      } else {
        CustomSnackbar.showError(context, 'Export failed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.translate('session_history')),
        actions: [
          if (_sessions.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.file_download),
              onPressed: _exportAllToJson,
              tooltip: 'Export JSON',
            ),
            IconButton(
              icon: const Icon(Icons.table_chart),
              onPressed: _exportAllToCsv,
              tooltip: 'Export CSV',
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
          ? Center(
              child: Text(
                localization.translate('no_sessions'),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: session.isActive
                          ? AppColors.success
                          : AppColors.primary,
                      child: Icon(
                        session.isActive ? Icons.play_arrow : Icons.check,
                        color: AppColors.textWhite,
                      ),
                    ),
                    title: Text(
                      '${session.totalDetections} ${localization.translate('total_detections')}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${localization.translate('average_speed')}: ${session.averageFps.toStringAsFixed(1)} FPS',
                        ),
                        Text(
                          'Duration: ${session.duration.inMinutes}m ${session.duration.inSeconds % 60}s',
                        ),
                        if (session.objectCounts.isNotEmpty)
                          Text(
                            'Objects: ${session.objectCounts.keys.take(3).join(", ")}',
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      onPressed: () => _deleteSession(session.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
