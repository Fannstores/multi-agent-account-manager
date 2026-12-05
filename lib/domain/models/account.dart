import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';
import 'package:multi_agent_account_manager/domain/models/proxy_config.dart';

/// Satu akun AI yang dikelola aplikasi.
///
/// Satu akun = satu sesi browser yang terisolasi. Akun TIDAK menyimpan
/// password pengguna: login dilakukan langsung di halaman web provider
/// lewat WebView, dan sesi login tinggal di cookie WebView akun itu.
class Account {
  const Account({
    required this.id,
    required this.provider,
    required this.displayName,
    this.isActive = false,
    this.isEnabled = true,
    this.proxy = const ProxyConfig.disabled(),
    this.createdAt,
  });

  /// ID unik akun.
  final String id;

  /// Layanan AI akun ini.
  final AiProvider provider;

  /// Nama tampilan, mis. "Muse — Kerja" atau email akun.
  final String displayName;

  /// Akun yang sedang aktif (dibuka di WebView / dipakai di group chat).
  final bool isActive;

  /// Akun dimatikan sementara (tidak ikut group chat & tidak dihitung).
  final bool isEnabled;

  /// Proxy khusus akun ini.
  final ProxyConfig proxy;

  /// Waktu akun dibuat.
  final DateTime? createdAt;

  Account copyWith({
    String? id,
    AiProvider? provider,
    String? displayName,
    bool? isActive,
    bool? isEnabled,
    ProxyConfig? proxy,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      provider: provider ?? this.provider,
      displayName: displayName ?? this.displayName,
      isActive: isActive ?? this.isActive,
      isEnabled: isEnabled ?? this.isEnabled,
      proxy: proxy ?? this.proxy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'provider': provider.name,
    'displayName': displayName,
    'isActive': isActive,
    'isEnabled': isEnabled,
    'proxy': proxy.toJson(),
    'createdAt': createdAt?.toIso8601String(),
  };

  factory Account.fromJson(Map<String, dynamic> json) {
    final providerName = json['provider'] as String? ?? AiProvider.muse.name;
    return Account(
      id: json['id'] as String? ?? '',
      provider: AiProvider.values.firstWhere(
        (e) => e.name == providerName,
        orElse: () => AiProvider.muse,
      ),
      displayName: json['displayName'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      isEnabled: json['isEnabled'] as bool? ?? true,
      proxy: json['proxy'] is Map<String, dynamic>
          ? ProxyConfig.fromJson(json['proxy'] as Map<String, dynamic>)
          : const ProxyConfig.disabled(),
      createdAt: json['createdAt'] is String
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
