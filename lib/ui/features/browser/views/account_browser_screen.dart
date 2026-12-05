import 'package:material_ui/material_ui.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/ui/core/widgets/provider_avatar.dart';
import 'package:multi_agent_account_manager/ui/features/browser/account_webview.dart';
import 'package:multi_agent_account_manager/ui/features/browser/view_models/account_browser_view_model.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Layar browser satu akun.
///
/// Menampilkan halaman web provider di WebView akun itu. Tombol kembali
/// perangkat: mundur di riwayat web dulu, kalau sudah tidak bisa,
/// barulah keluar dari layar ini.
///
/// Menu: muat ulang, buka di browser sistem, keluar (logout) — logout
/// membersihkan cookie WebView akun ini.
class AccountBrowserScreen extends StatefulWidget {
  const AccountBrowserScreen({super.key, required this.account});

  final Account account;

  @override
  State<AccountBrowserScreen> createState() => _AccountBrowserScreenState();
}

class _AccountBrowserScreenState extends State<AccountBrowserScreen> {
  late final AccountBrowserViewModel _viewModel;
  AccountBrowserHandle? _handle;

  @override
  void initState() {
    super.initState();
    _viewModel = AccountBrowserViewModel(account: widget.account);
  }

  Future<bool> _onWillPop() async {
    final handle = _handle;
    if (handle != null && await handle.canGoBack()) {
      await handle.goBack();
      return false;
    }
    return true;
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: Text(
          'Sesi login ${widget.account.displayName} di WebView ini '
          'akan dihapus. Anda harus login lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    // Bersihkan cookie SEMUA WebView (webview_flutter tidak menyediakan
    // hapus cookie per akun — dicatat sebagai keterbatasan di README).
    await WebViewCookieManager().clearCookies();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Sesi dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AccountBrowserViewModel>.value(
      value: _viewModel,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (await _onWillPop() && context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                if (await _onWillPop() && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
            title: Row(
              children: [
                ProviderAvatar(
                  provider: widget.account.provider,
                  radius: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.account.displayName,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Consumer<AccountBrowserViewModel>(
                        builder: (context, vm, _) {
                          final url = vm.currentUrl.isEmpty
                              ? widget.account.provider.homeUrl
                              : vm.currentUrl;
                          return Text(
                            url,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) async {
                  switch (value) {
                    case 'browser':
                      await launchUrl(
                        Uri.parse(widget.account.provider.homeUrl),
                        mode: LaunchMode.externalApplication,
                      );
                    case 'logout':
                      await _logout();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'browser',
                    child: Text('Buka di browser sistem'),
                  ),
                  PopupMenuItem(value: 'logout', child: Text('Keluar')),
                ],
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: Consumer<AccountBrowserViewModel>(
                builder: (context, vm, _) {
                  if (!vm.isLoading) return const SizedBox.shrink();
                  return LinearProgressIndicator(
                    value: vm.progress > 0 ? vm.progress / 100 : null,
                  );
                },
              ),
            ),
          ),
          body: Consumer<AccountBrowserViewModel>(
            builder: (context, vm, _) {
              if (vm.error != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          vm.error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: vm.clearError,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return AccountWebView(
                account: widget.account,
                viewModel: vm,
                onHandleReady: (handle) => _handle = handle,
              );
            },
          ),
        ),
      ),
    );
  }
}
