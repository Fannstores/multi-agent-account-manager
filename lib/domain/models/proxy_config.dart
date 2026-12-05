/// Konfigurasi proxy per akun.
///
/// Proxy disimpan per akun (bukan global), sesuai kebutuhan aplikasi
/// referensi. Penegakan proxy di dalam WebView bergantung pada dukungan
/// platform — lihat catatan di [ProxyConfig.appliedNote].
class ProxyConfig {
  const ProxyConfig({
    required this.enabled,
    required this.type,
    required this.host,
    required this.port,
    this.username,
    this.password,
  });

  const ProxyConfig.disabled()
    : enabled = false,
      type = ProxyType.http,
      host = '',
      port = 0,
      username = null,
      password = null;

  /// Proxy aktif untuk akun ini atau tidak.
  final bool enabled;

  /// Jenis proxy.
  final ProxyType type;

  /// Host proxy, mis. `127.0.0.1`.
  final String host;

  /// Port proxy, mis. `1080`.
  final int port;

  /// Username autentikasi proxy (opsional, disimpan aman).
  final String? username;

  /// Password autentikasi proxy (opsional, disimpan aman).
  final String? password;

  /// Catatan jujur untuk UI: proxy tersimpan per akun. Penegakan proxy
  /// di dalam WebView tiap platform dikerjakan lewat platform channel
  /// (Android WebView / WKWebView / WebView2) dan masih tahap berikut.
  static const String appliedNote =
      'Proxy tersimpan per akun. Penegakan di WebView tiap platform '
      'masih tahap berikut (platform channel).';

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'type': type.name,
    'host': host,
    'port': port,
    'username': username,
  };

  factory ProxyConfig.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? ProxyType.http.name;
    return ProxyConfig(
      enabled: json['enabled'] as bool? ?? false,
      type: ProxyType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => ProxyType.http,
      ),
      host: json['host'] as String? ?? '',
      port: (json['port'] as num?)?.toInt() ?? 0,
      username: json['username'] as String?,
      // Password TIDAK pernah disimpan di JSON biasa — hanya di secure storage.
      password: null,
    );
  }
}

enum ProxyType { http, socks5 }
