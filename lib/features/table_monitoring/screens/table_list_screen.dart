import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tracko/common/widgets/custom_snackbar.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/table_monitoring/controllers/table_monitoring_controller.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/widgets/table_list_tile.dart';
import 'package:tracko/features/table_monitoring/widgets/table_name_dialog.dart';
import 'package:tracko/features/table_monitoring/widgets/table_status_summary_bar.dart';

class TableListScreen extends StatelessWidget {
  const TableListScreen({super.key});

  Future<void> _renameTable(
    BuildContext context,
    TableMonitorState state,
  ) async {
    final localization = AppLocalizations.of(context)!;
    final newName = await TableNameDialog.show(
      context,
      title: localization.translate('rename_table_title'),
      initialName: state.zone.name,
    );
    if (!context.mounted || newName == null) return;

    final ok = await context.read<TableMonitoringController>().renameZone(
      state.zone.id,
      newName,
    );
    if (!context.mounted) return;
    if (ok) {
      CustomSnackbar.showSuccess(
        context,
        localization.translate('table_renamed'),
      );
    } else {
      CustomSnackbar.showError(
        context,
        localization.translate('error_saving_zones'),
      );
    }
  }

  Future<void> _deleteTable(
    BuildContext context,
    TableMonitorState state,
  ) async {
    final localization = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.translate('delete_table_title')),
        content: Text(
          '${localization.translate('delete_table_confirm')} (${state.zone.name})',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.translate('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textWhite,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.translate('delete')),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;

    final ok = await context.read<TableMonitoringController>().deleteZone(
      state.zone.id,
    );
    if (!context.mounted) return;
    if (ok) {
      CustomSnackbar.showSuccess(
        context,
        localization.translate('table_deleted'),
      );
    } else {
      CustomSnackbar.showError(
        context,
        localization.translate('error_saving_zones'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localization.translate('table_list_title'))),
      body: Consumer<TableMonitoringController>(
        builder: (context, controller, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TableStatusSummaryBar(
                  emptyCount: controller.emptyCount,
                  occupiedCount: controller.occupiedCount,
                  needsCleaningCount: controller.needsCleaningCount,
                ),
              ),
              if (!controller.isCleanlinessModelAvailable)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          localization.translate(
                            'cleanliness_model_unavailable',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: controller.tables.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.table_restaurant_outlined,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                localization.translate('no_tables'),
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localization.translate('no_tables_hint'),
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.tables.length,
                        itemBuilder: (context, index) {
                          final state = controller.tables[index];
                          return TableListTile(
                            state: state,
                            now: controller.lastEvalTime,
                            debounceDuration: controller.debounceDuration,
                            onRename: () => _renameTable(context, state),
                            onDelete: () => _deleteTable(context, state),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
