import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/features/customer_monitoring/controllers/customer_monitoring_controller.dart';
import 'package:tracko/features/customer_monitoring/screens/cctv_settings_screen.dart';

class CustomerMonitorScreen extends StatefulWidget {
  const CustomerMonitorScreen({super.key});

  @override
  State<CustomerMonitorScreen> createState() => _CustomerMonitorScreenState();
}

class _CustomerMonitorScreenState extends State<CustomerMonitorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerMonitoringController>().initialize();
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CctvSettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CustomerMonitoringController>();
    final isConfigured = controller.isConfigured;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pelanggan'),
        actions: [
          IconButton(
            onPressed: _openSettings,
            tooltip: 'Pengaturan CCTV',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isConfigured
                        ? Icons.check_circle_outline
                        : Icons.videocam_off_outlined,
                    size: 56,
                    color: isConfigured
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isConfigured
                        ? 'Pengaturan CCTV Tersimpan'
                        : 'CCTV Belum Diatur',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isConfigured
                        ? 'Channel ${controller.config.channel} siap dites. Pengambilan snapshot berulang dan deteksi orang akan ditambahkan pada langkah berikutnya.'
                        : 'Atur IP, port, channel (default 102), username, dan password CCTV Hikvision terlebih dahulu.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(
                      isConfigured ? 'Ubah / Tes CCTV' : 'Atur CCTV',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
