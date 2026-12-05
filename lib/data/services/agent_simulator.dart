import 'package:multi_agent_account_manager/domain/models/account.dart';
import 'package:multi_agent_account_manager/domain/models/ai_provider.dart';

/// Simulator balasan anggota group chat (lokal, tanpa server).
///
/// Aplikasi ini tidak punya server dan tidak bisa memaksa akun web
/// provider untuk menjawab di dalam group chat. Jadi balasan anggota
/// pada v0.1 adalah simulasi lokal yang dibuat dari peran tiap provider.
///
/// ATURAN JUJUR: setiap balasan dari simulator ini WAJIB ditampilkan
/// dengan label "Simulasi lokal" di UI, dan tidak boleh diklaim sebagai
/// jawaban nyata dari akun web tersebut.
///
/// Tahap berikut: ganti simulator dengan "mode web" — pengguna membuka
/// tiap akun di WebView-nya, menempel jawaban nyata, dan aplikasi
/// merangkumnya sebagai hasil grup.
class AgentSimulator {
  /// Buat satu balasan simulasi dari [account] untuk [prompt] pengguna.
  String replyFor(Account account, String prompt) {
    final shortPrompt = prompt.length > 80
        ? '${prompt.substring(0, 80)}…'
        : prompt;
    return switch (account.provider) {
      AiProvider.muse =>
        'Muse: saya sudah membaca "$shortPrompt". '
            'Dari sisi saya, ini bisa dikerjakan — saya bantu susun '
            'langkahnya, lalu anggota lain bisa menambahkan.',
      AiProvider.claude =>
        'Claude: untuk "$shortPrompt", saya sarankan kita pecah jadi '
            'bagian kecil dulu, kerjakan satu per satu, dan cek hasilnya '
            'sebelum lanjut.',
      AiProvider.gemini =>
        'Gemini: saya cari sudut pandang lain untuk "$shortPrompt". '
            'Ada beberapa opsi — saya tulis yang paling aman dan yang '
            'paling cepat, tinggal pilih.',
      AiProvider.deepSeek =>
        'DeepSeek: saya uraikan "$shortPrompt" secara teknis — apa '
            'masalah intinya, apa risikonya, dan apa solusi paling '
            'sederhana yang bisa langsung dicoba.',
      AiProvider.hark =>
        'Hark: saya catat "$shortPrompt" sebagai tugas. Saya bantu '
            'pantau progresnya dan ingatkan kalau ada yang tertinggal.',
      AiProvider.cue =>
        'Cue: saya susun "$shortPrompt" jadi rencana rapi — siapa '
            'mengerjakan apa, kapan selesai, dan apa hasil yang diharapkan.',
    };
  }

  /// Rangkuman review: satu anggota merangkum jawaban anggota lain.
  String reviewSummaryFor(Account reviewer, List<String> memberLabels) {
    final members = memberLabels.join(', ');
    return '${reviewer.displayName} (review): saya sudah membaca jawaban '
        'dari $members. Kesimpulannya: lanjutkan dengan opsi yang paling '
        'sederhana dulu, dan simpan opsi lainnya sebagai cadangan.';
  }
}
