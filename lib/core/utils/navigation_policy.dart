/// Kebijakan navigasi WebView — fungsi murni, bisa di-unit-test.
///
/// Aturan (default-deny):
/// - URL harus bisa di-parse.
/// - Skema harus `https`.
/// - Host harus ada di daftar host yang diizinkan untuk provider itu.
/// - Semua yang lain ditolak (termasuk `javascript:`, `file:`,
///   `intent:`, dan host yang hanya "mengandung" nama terpercaya).
class NavigationPolicy {
  NavigationPolicy._();

  /// Bolehkan [url] dimuat di WebView akun ini?
  static bool allows(String url, List<String> allowedHosts) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme != 'https') return false;
    if (!allowedHosts.contains(uri.host)) return false;
    return true;
  }
}
