/// Info kuota / pemakaian satu akun.
///
/// PENTING: sampai ada sinkron kuota nyata dari tiap provider, angka di
/// sini adalah CONTOH dan harus selalu ditampilkan dengan label "Contoh"
/// di UI. Jangan pernah menampilkan angka contoh seolah-olah angka nyata.
class QuotaInfo {
  const QuotaInfo({
    required this.accountId,
    required this.used,
    required this.limit,
    required this.periodLabel,
    this.isSample = true,
  });

  /// ID akun pemilik kuota ini.
  final String accountId;

  /// Pemakaian saat ini (satuan tergantung provider, mis. pesan).
  final int used;

  /// Batas pemakaian pada periode ini.
  final int limit;

  /// Label periode, mis. "Hari ini" atau "Bulan ini".
  final String periodLabel;

  /// `true` = angka contoh (belum ada sinkron kuota nyata).
  final bool isSample;

  /// Sisa kuota.
  int get remaining => (limit - used).clamp(0, limit);

  /// Persentase pemakaian 0.0 – 1.0.
  double get usedFraction {
    if (limit <= 0) return 0;
    return (used / limit).clamp(0.0, 1.0);
  }
}
