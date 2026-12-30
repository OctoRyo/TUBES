import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:tracko/common/widgets/custom_button.dart';
import 'package:tracko/common/widgets/custom_snackbar.dart';
import 'package:tracko/common/widgets/loading_indicator.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/table_monitoring/controllers/table_monitoring_controller.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/screens/table_list_screen.dart';
import 'package:tracko/features/table_monitoring/utils/yolo_stream_adapter.dart';
import 'package:tracko/features/table_monitoring/widgets/table_name_dialog.dart';
import 'package:tracko/features/table_monitoring/widgets/table_status_summary_bar.dart';
import 'package:tracko/features/table_monitoring/widgets/table_zone_editor_layer.dart';
import 'package:tracko/features/table_monitoring/widgets/table_zone_overlay.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class TableMonitorScreen extends StatefulWidget {
  const TableMonitorScreen({super.key});

  @override
  State<TableMonitorScreen> createState() => _TableMonitorScreenState();
}

class _TableMonitorScreenState extends State<TableMonitorScreen>
    with WidgetsBindingObserver {
  static const String _modelId = 'yolo26n';
  static const double _minZoneDimension = 0.04;

  final YOLOViewController _yoloController = YOLOViewController();
  bool _permissionGranted = false;
  bool _permissionChecked = false;
  NormalizedRect? _draftRect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();

    final controller = context.read<TableMonitoringController>();
    _yoloController.setShowOverlays(false);
    _yoloController.setConfidenceThreshold(controller.confidenceThreshold);
    controller.initialize();
    _requestCameraPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WakelockPlus.enable();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      WakelockPlus.disable();
    }
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    setState(() {
      _permissionChecked = true;
      _permissionGranted = status.isGranted;
    });

    if (!status.isGranted) {
      final localization = AppLocalizations.of(context)!;
      CustomSnackbar.showError(
        context,
        localization.translate('camera_permission_denied'),
      );
    }
  }

  Future<void> _handleZoneDrawn(NormalizedRect rect) async {
    final localization = AppLocalizations.of(context)!;
    if (rect.width < _minZoneDimension || rect.height < _minZoneDimension) {
      CustomSnackbar.showError(
        context,
        localization.translate('zone_too_small'),
      );
      return;
    }

    final name = await TableNameDialog.show(
      context,
      title: localization.translate('new_table_title'),
    );
    if (!mounted || name == null) return;

    final controller = context.read<TableMonitoringController>();
    final saved = await controller.addZone(name, rect);
    if (!mounted) return;

    if (saved) {
      CustomSnackbar.showSuccess(
        context,
        localization.translate('table_added'),
      );
    } else {
      CustomSnackbar.showError(
        context,
        localization.translate('error_saving_zones'),
      );
    }
  }

  Future<void> _handleZoneTapped(Offset normalizedPoint) async {
    final controller = context.read<TableMonitoringController>();
    final target = controller.findZoneAt(normalizedPoint);
    if (target == null) return;

    final localization = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                target.zone.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                localization.translate(target.status.translationKey),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
              title: Text(localization.translate('rename')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _renameZone(target);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(localization.translate('delete')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _confirmDeleteZone(target);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _renameZone(TableMonitorState state) async {
    final localization = AppLocalizations.of(context)!;
    final newName = await TableNameDialog.show(
      context,
      title: localization.translate('rename_table_title'),
      initialName: state.zone.name,
    );
    if (!mounted || newName == null) return;

    final ok = await context.read<TableMonitoringController>().renameZone(
      state.zone.id,
      newName,
    );
    if (!mounted) return;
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

  Future<void> _confirmDeleteZone(TableMonitorState state) async {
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
    if (!mounted || confirmed != true) return;

    final ok = await context.read<TableMonitoringController>().deleteZone(
      state.zone.id,
    );
    if (!mounted) return;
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

  void _openTableList() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TableListScreen()),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _yoloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final statusLabels = {
      for (final status in TableStatus.values)
        status: localization.translate(status.translationKey),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.translate('monitor_screen_title')),
        actions: [
          Consumer<TableMonitoringController>(
            builder: (context, controller, _) => IconButton(
              icon: Icon(
                controller.isDebugMode
                    ? Icons.bug_report
                    : Icons.bug_report_outlined,
                color: controller.isDebugMode
                    ? AppColors.accent
                    : AppColors.textWhite,
              ),
              tooltip: localization.translate('debug_mode'),
              onPressed: () {
                controller.toggleDebugMode();
                CustomSnackbar.show(
                  context,
                  localization.translate(
                    controller.isDebugMode ? 'debug_mode_on' : 'debug_mode_off',
                  ),
                  duration: const Duration(seconds: 2),
                );
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: localization.translate('table_list_title'),
            onPressed: _openTableList,
          ),
        ],
      ),
      body: !_permissionChecked
          ? LoadingIndicator(
              message: localization.translate('initializing_camera'),
            )
          : !_permissionGranted
          ? _buildPermissionDenied(localization)
          : _buildMonitorBody(localization, statusLabels),
    );
  }

  Widget _buildPermissionDenied(AppLocalizations localization) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              size: 72,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 20),
            Text(
              localization.translate('camera_permission_required'),
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: localization.translate('grant_permission'),
              icon: Icons.camera_alt,
              onPressed: _requestCameraPermission,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: openAppSettings,
              child: Text(localization.translate('open_settings')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonitorBody(
    AppLocalizations localization,
    Map<TableStatus, String> statusLabels,
  ) {
    return Consumer<TableMonitoringController>(
      builder: (context, controller, _) {
        return Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final previewSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  controller.updatePreviewLayout(
                    previewSize,
                    fit: BoxFit.cover,
                  );

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      YOLOView(
                        modelPath: _modelId,
                        task: YOLOTask.detect,
                        lensFacing: LensFacing.back,
                        controller: _yoloController,
                        confidenceThreshold: controller.confidenceThreshold,
                        streamingConfig: const YOLOStreamingConfig.custom(
                          includeDetections: true,
                          includeClassifications: false,
                          includeProcessingTimeMs: true,
                          includeFps: true,
                          includeMasks: false,
                          includePoses: false,
                          includeOBB: false,
                          includeOriginalImage: false,
                          maxFPS: 15,
                        ),
                        onStreamingData: (streamData) {
                          final parsed = YoloStreamAdapter.parse(streamData);
                          controller.updateDetections(
                            parsed.detections,
                            frameSize: parsed.frameSize,
                          );
                        },
                      ),
                      TableZoneOverlay(
                        tables: controller.tables,
                        detections: controller.mappedDetections,
                        draftRect: _draftRect,
                        isDebugMode: controller.isDebugMode,
                        confidenceThreshold: controller.confidenceThreshold,
                        now: controller.lastEvalTime,
                        debounceDuration: controller.debounceDuration,
                        statusLabels: statusLabels,
                        isPersonInsideAnyZone: controller.isPersonInsideAnyZone,
                      ),
                      TableZoneEditorLayer(
                        isDrawingMode: controller.isDrawingMode,
                        onDraftChanged: (rect) {
                          setState(() => _draftRect = rect);
                        },
                        onZoneDrawn: _handleZoneDrawn,
                        onTapNormalized: _handleZoneTapped,
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: TableStatusSummaryBar(
                          emptyCount: controller.emptyCount,
                          occupiedCount: controller.occupiedCount,
                          needsCleaningCount: controller.needsCleaningCount,
                          compact: true,
                        ),
                      ),
                      if (controller.isDebugMode)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: _DebugInfoBadge(
                            frameSize: controller.lastFrameSize,
                            previewSize: previewSize,
                            personCount: controller.detectedPersonCount,
                          ),
                        ),
                      if (controller.isDrawingMode)
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.75,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              localization.translate('draw_table_hint'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textWhite,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: AppColors.surface,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: localization.translate(
                          controller.isDrawingMode
                              ? 'cancel_add_table'
                              : 'add_table',
                        ),
                        icon: controller.isDrawingMode
                            ? Icons.close
                            : Icons.add_box_outlined,
                        backgroundColor: controller.isDrawingMode
                            ? AppColors.error
                            : AppColors.primary,
                        onPressed: controller.toggleDrawingMode,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text:
                            '${localization.translate('table_list_title')} (${controller.tables.length})',
                        icon: Icons.table_restaurant,
                        backgroundColor: AppColors.withValue(
                          AppColors.primary,
                          0.35,
                        ),
                        onPressed: _openTableList,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DebugInfoBadge extends StatelessWidget {
  final Size? frameSize;
  final Size previewSize;
  final int personCount;

  const _DebugInfoBadge({
    required this.frameSize,
    required this.previewSize,
    required this.personCount,
  });

  @override
  Widget build(BuildContext context) {
    final frameLabel = frameSize == null
        ? '-'
        : '${frameSize!.width.toInt()}x${frameSize!.height.toInt()}';
    final previewLabel =
        '${previewSize.width.toInt()}x${previewSize.height.toInt()}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.debugPersonBox),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: AppColors.textWhite, fontSize: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('DEBUG • person: $personCount'),
            Text('Frame: $frameLabel'),
            Text('View: $previewLabel'),
          ],
        ),
      ),
    );
  }
}
