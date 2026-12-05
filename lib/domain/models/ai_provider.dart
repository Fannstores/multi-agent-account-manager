/// Layanan AI yang bisa dikelola aplikasinya.
///
/// Semua layanan login lewat WEB — aplikasi ini bertindak seperti browser:
/// tiap akun dibuka di WebView-nya sendiri dengan cookie/penyimpanan
/// terpisah, jadi satu akun tidak bisa membaca sesi akun lain.
enum AiProvider {
  muse('Muse', 'https://muse.ai', 'M'),
  claude('Claude Web', 'https://claude.ai', 'C'),
  gemini('Gemini Web', 'https://gemini.google.com', 'G'),
  deepSeek('DeepSeek Web', 'https://chat.deepseek.com', 'D'),
  hark('Hark', 'https://hark.com', 'H'),
  cue('Cue', 'https://cue.im', 'Q');

  const AiProvider(this.label, this.homeUrl, this.shortLabel);

  /// Nama yang tampil di UI.
  final String label;

  /// URL awal saat akun dibuka di WebView.
  final String homeUrl;

  /// Huruf singkat untuk avatar provider.
  final String shortLabel;

  /// Host yang diizinkan di dalam WebView akun ini.
  ///
  /// Navigasi ke host lain ditolak (kebijakan default-deny, lihat
  /// [AccountBrowserViewModel]). Host turunan login (mis. accounts.google.com
  /// untuk login Google) ditambahkan secara eksplisit per provider.
  List<String> get allowedHosts {
    final host = Uri.parse(homeUrl).host;
    return switch (this) {
      AiProvider.muse => [host, 'accountscenter.meta.com', 'meta.com'],
      AiProvider.claude => [host, 'claude.ai', 'anthropic.com'],
      AiProvider.gemini => [
        host,
        'accounts.google.com',
        'google.com',
        'myaccount.google.com',
      ],
      AiProvider.deepSeek => [host, 'deepseek.com'],
      AiProvider.hark => [host, 'www.hark.com'],
      AiProvider.cue => [host, 'www.cue.im'],
    };
  }
}
