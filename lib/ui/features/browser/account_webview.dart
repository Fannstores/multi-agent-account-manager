import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_windows/webview_windows.dart' as win;
import 'package:multi_agent_account_manager/core/theme/app_theme.dart';
import 'package:multi_agent_account_manager/core/utils/navigation_policy.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/ui/features/browser/view_models/account_browser_view_model.dart';

/// Pegangan kecil untuk tombol kembali di layar browser.
///
/// Layar browser memanggil [canGoBack]/[goBack] milik WebView dulu;
/// kalau WebView sudah tidak bisa mundur, barulah route Flutter yang
/// ditutup (lihat [AccountBrowserScreen]).
abstract class AccountBrowserHandle {
  Future<bool> canGoBack();
  Future<void> goBack();

  /// Bebaskan sumber daya (mis. langganan stream riwayat di Windows).
  void dispose() {}
}

/// WebView satu akun.
///
/// Satu widget ini = satu sesi browser yang terisolasi untuk satu akun.
/// Controller dibuat di [initState], BUKAN di `build()` — rebuild Flutter
/// tidak boleh membuat ulang browser.
///
/// Pemilihan implementasi per platform:
/// - Android / iOS / macOS → `webview_flutter` (resmi).
/// - Windows → `webview_windows` (WebView2).
/// - Linux → fallback jujur: buka di browser sistem, karena belum ada
///   WebView Linux yang stabil di paket ini (rencana: webkit2gtk).
///
/// Kebijakan navigasi (mobile & Windows):
/// - Hanya HTTPS.
/// - Hanya host yang ada di [AiProvider.allowedHosts] (default-deny).
///   Host login (mis. accounts.google.com) sudah termasuk di daftar itu.
/// - Skema lain (`javascript:`, `file:`, `intent:`, dsb.) ditolak.
/// - JavaScript aktif karena aplikasi web provider membutuhkannya.
/// - TIDAK ada JavaScript bridge ke Dart — halaman web tidak diberi
///   kemampuan native apa pun. Tidak ada token yang disuntik ke halaman.
class AccountWebView extends StatefulWidget {
  const AccountWebView({
    super.key,
    required this.account,
    required this.viewModel,
    required this.onHandleReady,
  });

  final Account account;

  /// ViewModel layar browser — menerima event loading / error / URL.
  final AccountBrowserViewModel viewModel;

  /// Dipanggil sekali saat pegangan browser siap (untuk tombol kembali).
  final ValueChanged<AccountBrowserHandle> onHandleReady;

  @override
  State<AccountWebView> createState() => _AccountWebViewState();
}

class _AccountWebViewState extends State<AccountWebView> {
  WebViewController? _mobileController;
  win.WebviewController? _windowsController;
  Future<void>? _windowsInit;
  AccountBrowserHandle? _handle;

  void _setHandle(AccountBrowserHandle handle) {
    _handle = handle;
    widget.onHandleReady(handle);
  }

  @override
  void dispose() {
    _handle?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      _initMobileController();
    } else if (Platform.isWindows) {
      _windowsInit = _initWindowsController();
    }
  }

  void _initMobileController() {
    final allowedHosts = widget.account.provider.allowedHosts;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            // Kebijakan default-deny — lihat NavigationPolicy.
            if (!NavigationPolicy.allows(request.url, allowedHosts)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            widget.viewModel.onPageStarted(url);
            _refreshCanGoBack();
          },
          onProgress: (progress) {
            widget.viewModel.onProgress(progress);
          },
          onPageFinished: (url) {
            widget.viewModel.onPageFinished(url);
            _refreshCanGoBack();
          },
          onWebResourceError: (error) {
            widget.viewModel.onError(
              'Gagal memuat halaman: ${error.description}',
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.account.provider.homeUrl));

    _mobileController = controller;
    _setHandle(_MobileBrowserHandle(controller));
  }

  Future<void> _refreshCanGoBack() async {
    final controller = _mobileController;
    if (controller == null) return;
    final canGoBack = await controller.canGoBack();
    widget.viewModel.onCanGoBackChanged(canGoBack);
  }

  Future<void> _initWindowsController() async {
    final controller = win.WebviewController();
    await controller.initialize();
    await controller.loadUrl(widget.account.provider.homeUrl);
    _windowsController = controller;
    _setHandle(_WindowsBrowserHandle(controller));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      final controller = _mobileController;
      if (controller == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return WebViewWidget(controller: controller);
    }

    if (Platform.isWindows) {
      return FutureBuilder<void>(
        future: _windowsInit,
        builder: (context, snapshot) {
          final controller = _windowsController;
          if (snapshot.connectionState != ConnectionState.done ||
              controller == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return win.Webview(controller);
        },
      );
    }

    // Linux: fallback jujur — belum ada WebView Linux di paket ini.
    return _LinuxFallback(account: widget.account);
  }
}

class _MobileBrowserHandle implements AccountBrowserHandle {
  _MobileBrowserHandle(this._controller);

  final WebViewController _controller;

  @override
  void dispose() {}

  @override
  Future<bool> canGoBack() => _controller.canGoBack();

  @override
  Future<void> goBack() => _controller.goBack();
}

class _WindowsBrowserHandle implements AccountBrowserHandle {
  _WindowsBrowserHandle(this._controller) {
    // webview_windows tidak punya canGoBack() — status riwayat datang
    // lewat stream historyChanged.
    _subscription = _controller.historyChanged.listen((event) {
      _canGoBack = event.canGoBack;
    });
  }

  final win.WebviewController _controller;
  StreamSubscription<win.HistoryChanged>? _subscription;
  bool _canGoBack = false;

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<bool> canGoBack() async => _canGoBack;

  @override
  Future<void> goBack() => _controller.goBack();
}

/// Fallback Linux: buka akun di browser sistem.
///
/// Jujur di UI: WebView Linux belum tersedia di build ini. Rencana
/// berikutnya: integrasi webkit2gtk agar Linux punya WebView sendiri.
class _LinuxFallback extends StatelessWidget {
  const _LinuxFallback({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.open_in_browser, size: 48, color: AppTheme.teal),
            const SizedBox(height: 16),
            Text(
              'WebView Linux belum tersedia',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Di Linux, akun ${account.provider.label} dibuka di browser '
              'sistem untuk sementara. Rencana berikutnya: WebView Linux '
              '(webkit2gtk).',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri.parse(account.provider.homeUrl);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.open_in_new),
              label: Text('Buka ${account.provider.label}'),
            ),
          ],
        ),
      ),
    );
  }
}
