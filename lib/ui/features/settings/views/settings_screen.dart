import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/core/constants/app_constants.dart';
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/domain/models/proxy_config.dart';

/// Layar pengaturan.
///
/// Menjelaskan dengan jujur cara kerja aplikasi: tanpa server, data
/// lokal, proxy per akun, dan status platform.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _InfoCard(
          icon: Icons.cloud_off,
          title: 'Tanpa server',
          body: AppConstants.noServerNote,
        ),
        SizedBox(height: 12),
        _InfoCard(
          icon: Icons.vpn_lock,
          title: 'Proxy per akun',
          body:
              'Setiap akun bisa memakai proxy sendiri (HTTP / SOCKS5). '
              'Proxy disimpan per akun.\n\n${ProxyConfig.appliedNote}',
        ),
        SizedBox(height: 12),
        _InfoCard(
          icon: Icons.sync,
          title: 'Sinkron antar perangkat',
          body:
              'Sinkron terenkripsi antar perangkat masih tahap berikut. '
              'Rencana: transfer langsung lewat jaringan lokal (LAN) '
              'dengan enkripsi ujung-ke-ujung, tanpa server perantara.',
        ),
        SizedBox(height: 12),
        _InfoCard(
          icon: Icons.devices,
          title: 'Platform',
          body:
              'Satu codebase Flutter untuk Android (APK), Linux, dan '
              'Windows.\n\n'
              '• Android / macOS / iOS: WebView penuh.\n'
              '• Windows: WebView2 penuh.\n'
              '• Linux: untuk sementara akun dibuka di browser sistem '
              '(WebView Linux masih tahap berikut).',
        ),
        SizedBox(height: 12),
        _InfoCard(
          icon: Icons.info_outline,
          title: 'Tentang',
          body:
              '${AppConstants.appName} v0.1.0\n'
              'Dibangun dari nol. Tanpa server, tanpa akun cloud.',
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.teal),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
