import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:tracko/common/widgets/custom_button.dart';
import 'package:tracko/common/widgets/custom_snackbar.dart';
import 'package:tracko/common/widgets/loading_indicator.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';
import 'package:tracko/features/object_tracking/controllers/tracking_controller.dart';
import 'package:tracko/features/object_tracking/widgets/camera_preview_widget.dart';
import 'package:tracko/features/object_tracking/widgets/detection_overlay_widget.dart';
import 'package:tracko/features/object_tracking/widgets/tracking_info_widget.dart';
import 'package:tracko/features/object_tracking/widgets/tracking_drawer.dart';
import 'package:tracko/features/object_tracking/services/capture_service.dart';

class ObjectTrackingScreen extends StatefulWidget {
  const ObjectTrackingScreen({super.key});

  @override
  State<ObjectTrackingScreen> createState() => _ObjectTrackingScreenState();
}

class _ObjectTrackingScreenState extends State<ObjectTrackingScreen> {
  late TrackingController _controller;
  bool _permissionGranted = false;
  final GlobalKey _screenshotKey = GlobalKey();
  final CaptureService _captureService = CaptureService();

  @override
  void initState() {
    super.initState();
    _controller = TrackingController();
    _requestCameraPermission();
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      setState(() {
        _permissionGranted = true;
      });
      await _controller.initializeCamera();
      await _controller.checkServerConnection();
    } else {
      setState(() {
        _permissionGranted = false;
      });

      if (mounted) {
        final localization = AppLocalizations.of(context)!;
        CustomSnackbar.showError(
          context,
          localization.translate('camera_permission_denied'),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localization.translate('tracking_screen_title')),
          actions: [
            Consumer<TrackingController>(
              builder: (context, controller, _) {
                if (controller.isCameraInitialized) {
                  return Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          controller.flashMode == FlashMode.off
                              ? Icons.flash_off
                              : controller.flashMode == FlashMode.torch
                              ? Icons.flash_on
                              : Icons.flash_auto,
                        ),
                        onPressed: () {
                          final currentMode = controller.flashMode;
                          FlashMode nextMode;
                          if (currentMode == FlashMode.off) {
                            nextMode = FlashMode.torch;
                          } else if (currentMode == FlashMode.torch) {
                            nextMode = FlashMode.auto;
                          } else {
                            nextMode = FlashMode.off;
                          }
                          controller.setFlashMode(nextMode);
                        },
                        tooltip: controller.flashMode == FlashMode.off
                            ? 'Flash Off'
                            : controller.flashMode == FlashMode.torch
                            ? 'Flash On'
                            : 'Flash Auto',
                      ),
                      IconButton(
                        icon: const Icon(Icons.cameraswitch),
                        onPressed: () => controller.switchCamera(),
                        tooltip: localization.translate('switch_camera'),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        drawer: const TrackingDrawer(),
        body: !_permissionGranted
            ? _buildPermissionDenied(localization)
            : Consumer<TrackingController>(
                builder: (context, controller, _) {
                  if (!controller.isCameraInitialized ||
                      controller.isSwitchingCamera) {
                    return LoadingIndicator(
                      message: controller.isSwitchingCamera
                          ? localization.translate('switch_camera')
                          : localization.translate('initializing_camera'),
                    );
                  }

                  return _buildTrackingView(controller, localization);
                },
              ),
      ),
    );
  }

  Widget _buildPermissionDenied(AppLocalizations localization) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              size: 80,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 24),
            Text(
              localization.translate('camera_permission_required'),
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: localization.translate('grant_permission'),
              onPressed: _requestCameraPermission,
              icon: Icons.settings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingView(
    TrackingController controller,
    AppLocalizations localization,
  ) {
    return Stack(
      children: [
        RepaintBoundary(
          key: _screenshotKey,
          child: SizedBox.expand(
            child: Stack(
              children: [
                CameraPreviewWidget(
                  cameraController: controller.cameraController!,
                ),
                if (controller.isTracking)
                  DetectionOverlayWidget(
                    trackingResult: controller.lastTrackingResult,
                    screenSize: MediaQuery.of(context).size,
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: 16,
          child: TrackingInfoWidget(
            objectCount: controller.lastTrackingResult?.count ?? 0,
            activeTrackCount:
                controller.lastTrackingResult?.objects
                    .where((d) => d.trackId >= 0)
                    .length ??
                0,
            isConnected: controller.isConnected,
            fps: controller.fps,
          ),
        ),
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Center(
            child: CustomButton(
              text: controller.isTracking
                  ? localization.translate('stop_tracking')
                  : localization.translate('start_tracking'),
              onPressed: () async {
                if (controller.isTracking) {
                  await controller.stopTracking();
                } else {
                  await controller.startTracking();
                  if (!mounted) return;
                  if (controller.error != null) {
                    CustomSnackbar.showError(context, controller.error!);
                  }
                }
              },
              isLoading: controller.isProcessing && !controller.isTracking,
              backgroundColor: controller.isTracking
                  ? AppColors.error
                  : AppColors.success,
              icon: controller.isTracking ? Icons.stop : Icons.play_arrow,
            ),
          ),
        ),
        if (controller.error != null && !controller.isTracking)
          Positioned(
            bottom: 100,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.textWhite),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      controller.error!,
                      style: const TextStyle(color: AppColors.textWhite),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          bottom: 32,
          right: 16,
          child: FloatingActionButton(
            heroTag: 'screenshot',
            backgroundColor: AppColors.accent,
            onPressed: () async {
              final path = await _captureService.captureScreenshot(
                _screenshotKey,
                'tracking',
              );
              if (!mounted) return;
              if (path != null) {
                CustomSnackbar.showSuccess(
                  context,
                  localization.translate('screenshot_saved'),
                );
              } else {
                CustomSnackbar.showError(context, 'Failed to save screenshot');
              }
            },
            child: const Icon(Icons.camera_alt, color: AppColors.textWhite),
          ),
        ),
      ],
    );
  }
}
