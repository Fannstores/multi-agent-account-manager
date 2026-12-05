import 'package:multi_agent_account_manager/domain/models/quota_info.dart';

/// Layanan kuota per akun.
///
/// v0.1: kuota nyata tiap provider belum bisa disinkronkan tanpa server
/// dan tanpa akses API resmi provider. Jadi layanan ini mengembalikan
/// angka CONTOH yang diberi label jelas (`isSample: true`) supaya UI
/// tidak pernah menampilkan angka contoh sebagai angka nyata.
///
/// Tahap berikut: sinkron kuota nyata dengan membaca halaman kuota
/// provider dari WebView akun itu (sesi login akun sendiri), per provider.
class QuotaService {
  /// Kuota contoh untuk satu akun — HANYA contoh, bukan angka nyata.
  QuotaInfo sampleQuotaFor(String accountId) {
    // Angka tetap per akun supaya tampilannya stabil, bukan acak.
    final seed = accountId.codeUnits.fold<int>(0, (a, b) => a + b);
    final used = 20 + (seed % 60);
    return QuotaInfo(
      accountId: accountId,
      used: used,
      limit: 100,
      periodLabel: 'Hari ini',
      isSample: true,
    );
  }

  /// Kuota untuk banyak akun sekaligus (semua masih contoh).
  List<QuotaInfo> sampleQuotasFor(Iterable<String> accountIds) {
    return accountIds.map(sampleQuotaFor).toList();
  }
}
