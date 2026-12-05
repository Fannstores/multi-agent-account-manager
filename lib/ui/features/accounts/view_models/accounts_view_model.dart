import 'package:flutter/foundation.dart';
import 'package:multi_agent_account_manager/data/repositories/account_repository.dart';
import 'package:multi_agent_account_manager/data/services/quota_service.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';
import 'package:multi_agent_account_manager/domain/models/quota_info.dart';
import 'package:uuid/uuid.dart';

/// ViewModel daftar akun (MVVM).
///
/// Satu sumber kebenaran untuk daftar akun di UI. Repository yang
/// memegang data; ViewModel hanya mengatur state tampilan.
class AccountsViewModel extends ChangeNotifier {
  AccountsViewModel({
    required AccountRepository accountRepository,
    QuotaService? quotaService,
    Uuid? uuid,
  }) : _repository = accountRepository,
       _quotaService = quotaService ?? QuotaService(),
       _uuid = uuid ?? const Uuid();

  final AccountRepository _repository;
  final QuotaService _quotaService;
  final Uuid _uuid;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  List<Account> get accounts => _repository.accounts;

  Account? get activeAccount => _repository.activeAccount;

  Map<String, QuotaInfo> _quotas = <String, QuotaInfo>{};

  /// Kuota (contoh) per akun.
  Map<String, QuotaInfo> get quotas => Map<String, QuotaInfo>.unmodifiable(
    _quotas,
  );

  QuotaInfo? quotaOf(String accountId) => _quotas[accountId];

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.load();
      _refreshQuotas();
    } catch (e) {
      _error = 'Gagal memuat akun: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _refreshQuotas() {
    _quotas = {
      for (final account in _repository.accounts)
        account.id: _quotaService.sampleQuotaFor(account.id),
    };
  }

  /// Tambah akun baru untuk [provider] dengan [displayName].
  Future<Account> addAccount({
    required AiProvider provider,
    required String displayName,
  }) async {
    final account = Account(
      id: _uuid.v4(),
      provider: provider,
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.add(account);
    _refreshQuotas();
    notifyListeners();
    return account;
  }

  /// Jadikan akun ini akun aktif (dibuka di WebView).
  Future<void> setActive(Account account) async {
    await _repository.setActive(account.id);
    notifyListeners();
  }

  /// Nyalakan / matikan akun (akun mati tidak ikut group chat).
  Future<void> toggleEnabled(Account account) async {
    await _repository.update(
      account.copyWith(isEnabled: !account.isEnabled),
    );
    notifyListeners();
  }

  /// Hapus akun beserta sesinya.
  Future<void> remove(Account account) async {
    await _repository.remove(account.id);
    _refreshQuotas();
    notifyListeners();
  }
}
