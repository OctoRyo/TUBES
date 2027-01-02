import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tracko/features/customer_monitoring/models/cctv_config.dart';

class CctvCredentialStorage {
  static const String _keyIp = 'customer_monitoring_cctv_ip';
  static const String _keyPort = 'customer_monitoring_cctv_port';
  static const String _keyChannel = 'customer_monitoring_cctv_channel';
  static const String _keyUsername = 'customer_monitoring_cctv_username';
  static const String _keyPassword = 'customer_monitoring_cctv_password';

  final FlutterSecureStorage _storage;

  const CctvCredentialStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<CctvConfig> loadConfig() async {
    final ip = await _storage.read(key: _keyIp) ?? '';
    final portRaw = await _storage.read(key: _keyPort);
    final channel =
        await _storage.read(key: _keyChannel) ?? CctvConfig.defaultChannel;
    final username = await _storage.read(key: _keyUsername) ?? '';
    final password = await _storage.read(key: _keyPassword) ?? '';

    final parsedPort = int.tryParse(portRaw ?? '') ?? CctvConfig.defaultPort;
    final normalizedChannel = channel.trim().isEmpty
        ? CctvConfig.defaultChannel
        : channel.trim();

    return CctvConfig(
      ip: ip.trim(),
      port: parsedPort,
      channel: normalizedChannel,
      username: username.trim(),
      password: password,
    );
  }

  Future<void> saveConfig(CctvConfig config) async {
    await _storage.write(key: _keyIp, value: config.ip.trim());
    await _storage.write(key: _keyPort, value: config.port.toString());
    await _storage.write(key: _keyChannel, value: config.channel.trim());
    await _storage.write(key: _keyUsername, value: config.username.trim());
    await _storage.write(key: _keyPassword, value: config.password);
  }

  Future<void> clearConfig() async {
    await _storage.delete(key: _keyIp);
    await _storage.delete(key: _keyPort);
    await _storage.delete(key: _keyChannel);
    await _storage.delete(key: _keyUsername);
    await _storage.delete(key: _keyPassword);
  }
}
