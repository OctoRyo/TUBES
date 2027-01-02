import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/features/customer_monitoring/controllers/customer_monitoring_controller.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_config.dart';

class CctvSettingsScreen extends StatefulWidget {
  const CctvSettingsScreen({super.key});

  @override
  State<CctvSettingsScreen> createState() => _CctvSettingsScreenState();
}

class _CctvSettingsScreenState extends State<CctvSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _channelController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _formPopulated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialValues();
    });
  }

  Future<void> _loadInitialValues() async {
    final controller = context.read<CustomerMonitoringController>();
    await controller.initialize();
    if (!mounted || _formPopulated) return;

    final config = controller.config;
    _ipController.text = config.ip;
    _portController.text = config.port.toString();
    _channelController.text = config.channel.isEmpty
        ? CctvConfig.defaultChannel
        : config.channel;
    _usernameController.text = config.username;
    _passwordController.text = config.password;
    _formPopulated = true;
    controller.clearTestFeedback();
    setState(() {});
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _channelController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  CctvConfig _buildConfigFromForm() {
    final parsedPort = int.tryParse(_portController.text.trim()) ?? 0;
    final rawChannel = _channelController.text.trim();
    return CctvConfig(
      ip: _ipController.text.trim(),
      port: parsedPort,
      channel: rawChannel.isEmpty ? CctvConfig.defaultChannel : rawChannel,
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );
  }

  Future<void> _handleTestConnection() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = context.read<CustomerMonitoringController>();
    await controller.testConnection(_buildConfigFromForm());
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = context.read<CustomerMonitoringController>();
    final errorMessage = await controller.saveConfig(_buildConfigFromForm());
    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan CCTV disimpan dengan aman.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _handleClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengaturan CCTV'),
        content: const Text(
          'Hapus IP, port, channel, username, dan password CCTV yang tersimpan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final controller = context.read<CustomerMonitoringController>();
    final errorMessage = await controller.clearConfig();
    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _ipController.clear();
    _portController.text = CctvConfig.defaultPort.toString();
    _channelController.text = CctvConfig.defaultChannel;
    _usernameController.clear();
    _passwordController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan CCTV berhasil dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CustomerMonitoringController>();
    final isBusy = controller.isLoading || controller.isSaving || controller.isTesting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan CCTV'),
        actions: [
          IconButton(
            onPressed: isBusy ? null : _handleClear,
            tooltip: 'Hapus Pengaturan',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: controller.isLoading && !_formPopulated
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Koneksi Hikvision (ISAPI)',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kredensial disimpan terenkripsi di perangkat menggunakan penyimpanan aman.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _ipController,
                              enabled: !isBusy,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Alamat IP / Host CCTV',
                                hintText: 'Contoh: IP lokal kamera di Wi-Fi',
                                prefixIcon: Icon(Icons.router_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final text = (value ?? '').trim();
                                if (text.isEmpty) {
                                  return 'Alamat IP atau host wajib diisi.';
                                }
                                if (text.contains('://') ||
                                    text.contains('/') ||
                                    text.contains(' ')) {
                                  return 'Masukkan IP/host saja tanpa http:// atau path.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _portController,
                                    enabled: !isBusy,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'Port HTTP',
                                      prefixIcon: Icon(Icons.lan_outlined),
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      final port = int.tryParse(
                                        (value ?? '').trim(),
                                      );
                                      if (port == null ||
                                          port < 1 ||
                                          port > 65535) {
                                        return 'Port 1–65535';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _channelController,
                                    enabled: !isBusy,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'Channel',
                                      helperText: 'Default: 102',
                                      prefixIcon: Icon(Icons.videocam_outlined),
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      final ch = (value ?? '').trim();
                                      if (ch.isEmpty) {
                                        return 'Channel wajib diisi';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _usernameController,
                              enabled: !isBusy,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Username CCTV wajib diisi.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              enabled: !isBusy,
                              obscureText: _obscurePassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    );
                                  },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  tooltip: _obscurePassword
                                      ? 'Tampilkan password'
                                      : 'Sembunyikan password',
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').isEmpty) {
                                  return 'Password CCTV wajib diisi.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (controller.lastTestMessage != null)
                      _ConnectionFeedbackBanner(
                        isSuccess: controller.lastTestSuccess,
                        isTesting: controller.isTesting,
                        message: controller.lastTestMessage!,
                      ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: isBusy ? null : _handleTestConnection,
                      icon: controller.isTesting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_find),
                      label: Text(
                        controller.isTesting ? 'Menguji Koneksi...' : 'Tes Koneksi',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: isBusy ? null : _handleSave,
                      icon: controller.isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textWhite,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Simpan Pengaturan'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Endpoint: http://IP:PORT/ISAPI/Streaming/channels/CHANNEL/picture\n'
                      'Autentikasi: HTTP Digest Auth (timeout 5 detik).\n'
                      'Aplikasi tidak menyimpan foto pelanggan.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ConnectionFeedbackBanner extends StatelessWidget {
  final bool? isSuccess;
  final bool isTesting;
  final String message;

  const _ConnectionFeedbackBanner({
    required this.isSuccess,
    required this.isTesting,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    if (isTesting) {
      color = AppColors.info;
      icon = Icons.sync;
    } else if (isSuccess == true) {
      color = AppColors.success;
      icon = Icons.check_circle_outline;
    } else {
      color = AppColors.error;
      icon = Icons.error_outline;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
