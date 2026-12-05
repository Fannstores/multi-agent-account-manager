import 'package:flutter/foundation.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';

/// ViewModel layar browser akun (MVVM).
///
/// WebViewController sendiri TIDAK disimpan di sini — ia tinggal di
/// lapisan presentasi ([AccountWebView]), sesuai panduan WebView.
/// ViewModel ini hanya memegang state tampilan browser.
class AccountBrowserViewModel extends ChangeNotifier {
  AccountBrowserViewModel({required this.account});

  final Account account;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  int _progress = 0;
  int get progress => _progress;

  String? _error;
  String? get error => _error;

  String _currentUrl = '';
  String get currentUrl => _currentUrl;

  bool _canGoBack = false;
  bool get canGoBack => _canGoBack;

  void onPageStarted(String url) {
    _isLoading = true;
    _error = null;
    _currentUrl = url;
    notifyListeners();
  }

  void onProgress(int progress) {
    _progress = progress;
    notifyListeners();
  }

  void onPageFinished(String url) {
    _isLoading = false;
    _progress = 100;
    _currentUrl = url;
    notifyListeners();
  }

  void onError(String message) {
    _isLoading = false;
    _error = message;
    notifyListeners();
  }

  void onCanGoBackChanged(bool value) {
    if (_canGoBack == value) return;
    _canGoBack = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
