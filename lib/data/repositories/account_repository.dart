import 'package:multi_agent_account_manager/data/services/storage_service.dart';
import 'package:multi_agent_account_manager/domain/models/account.dart';

/// Repository akun — satu-satunya sumber data akun di aplikasi.
///
/// Menyimpan daftar akun di penyimpanan lokal (SharedPreferences).
/// Login TIDAK disimpan di sini: sesi login tinggal di cookie WebView
/// tiap akun, bukan di repository ini.
class AccountRepository {
  AccountRepository({required StorageService storage}) : _storage = storage;

  final StorageService _storage;

  static const String _accountsKey = 'accounts_v1';
  static const String _activeAccountKey = 'active_account_id_v1';

  List<Account> _cache = <Account>[];
  bool _loaded = false;

  /// Semua akun, diurutkan sesuai urutan simpan.
  List<Account> get accounts => List<Account>.unmodifiable(_cache);

  /// Akun yang sedang aktif, kalau ada.
  Account? get activeAccount {
    for (final account in _cache) {
      if (account.isActive) return account;
    }
    return null;
  }

  /// Muat akun dari penyimpanan lokal ke cache.
  Future<void> load() async {
    final raw = await _storage.readJsonList(_accountsKey);
    _cache = raw.map(Account.fromJson).toList();
    _loaded = true;
  }

  Future<void> _save() async {
    await _storage.writeJsonList(
      _accountsKey,
      _cache.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _ensureLoaded() async {
    if (!_loaded) await load();
  }

  /// Tambah akun baru.
  Future<Account> add(Account account) async {
    await _ensureLoaded();
    _cache = [..._cache, account];
    await _save();
    return account;
  }

  /// Perbarui akun yang sudah ada (dicocokkan dari id).
  Future<void> update(Account account) async {
    await _ensureLoaded();
    _cache = _cache
        .map((e) => e.id == account.id ? account : e)
        .toList();
    await _save();
  }

  /// Hapus akun. Sesi WebView akun itu ikut dibersihkan di layar browser.
  Future<void> remove(String accountId) async {
    await _ensureLoaded();
    _cache = _cache.where((e) => e.id != accountId).toList();
    await _save();
    final activeId = await _storage.readString(_activeAccountKey);
    if (activeId == accountId) {
      await _storage.remove(_activeAccountKey);
    }
  }

  /// Jadikan [accountId] akun aktif (hanya satu akun aktif).
  Future<void> setActive(String accountId) async {
    await _ensureLoaded();
    _cache = _cache
        .map((e) => e.copyWith(isActive: e.id == accountId))
        .toList();
    await _save();
    await _storage.writeString(_activeAccountKey, accountId);
  }
}
