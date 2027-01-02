class CctvConfig {
  static const int defaultPort = 80;
  static const String defaultChannel = '102';

  final String ip;
  final int port;
  final String channel;
  final String username;
  final String password;

  const CctvConfig({
    this.ip = '',
    this.port = defaultPort,
    this.channel = defaultChannel,
    this.username = '',
    this.password = '',
  });

  bool get isComplete =>
      ip.trim().isNotEmpty &&
      port >= 1 &&
      port <= 65535 &&
      channel.trim().isNotEmpty &&
      username.trim().isNotEmpty &&
      password.isNotEmpty;

  /// Builds the Hikvision ISAPI snapshot endpoint URL.
  /// Format: http://IP:PORT/ISAPI/Streaming/channels/CHANNEL/picture
  Uri? get snapshotUri {
    final host = ip.trim();
    final ch = channel.trim();
    if (host.isEmpty || port < 1 || port > 65535 || ch.isEmpty) {
      return null;
    }
    return Uri(
      scheme: 'http',
      host: host,
      port: port,
      pathSegments: ['ISAPI', 'Streaming', 'channels', ch, 'picture'],
    );
  }

  /// Validates the configuration and returns an Indonesian error message if invalid.
  String? validate() {
    final host = ip.trim();
    if (host.isEmpty) {
      return 'Alamat IP atau host CCTV wajib diisi.';
    }
    if (host.contains('://') || host.contains('/') || host.contains(' ')) {
      return 'Masukkan IP atau host saja tanpa http:// atau path.';
    }
    if (port < 1 || port > 65535) {
      return 'Port harus antara 1 sampai 65535.';
    }
    final ch = channel.trim();
    if (ch.isEmpty) {
      return 'Channel CCTV wajib diisi (contoh: 102).';
    }
    if (!RegExp(r'^\d+$').hasMatch(ch)) {
      return 'Channel harus berupa angka (contoh: 101 atau 102).';
    }
    if (username.trim().isEmpty) {
      return 'Username CCTV wajib diisi.';
    }
    if (password.isEmpty) {
      return 'Password CCTV wajib diisi.';
    }
    return null;
  }

  CctvConfig copyWith({
    String? ip,
    int? port,
    String? channel,
    String? username,
    String? password,
  }) {
    return CctvConfig(
      ip: ip ?? this.ip,
      port: port ?? this.port,
      channel: channel ?? this.channel,
      username: username ?? this.username,
      password: password ?? this.password,
    );
  }

  @override
  String toString() {
    // Intentionally omits credentials from string representation.
    return 'CctvConfig(hostConfigured: ${ip.trim().isNotEmpty}, port: $port, channel: $channel, authConfigured: ${username.trim().isNotEmpty && password.isNotEmpty})';
  }
}
