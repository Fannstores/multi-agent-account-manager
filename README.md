# Manajer Akun Multi-Agent

Satu aplikasi untuk mengatur banyak akun AI dalam satu tempat — dibangun
**dari nol** (bukan clone repo referensi). Tiap akun login lewat web di
WebView-nya sendiri dengan sesi terpisah, bisa ganti akun cepat, dan bisa
diskusi bareng di group chat (paralel / review / A2A relay).

## Layanan

| Layanan | URL web |
| --- | --- |
| Muse | https://muse.ai |
| Claude Web | https://claude.ai |
| Gemini Web | https://gemini.google.com |
| DeepSeek Web | https://chat.deepseek.com |
| Hark | https://hark.com |
| Cue | https://cue.im |

## Cara kerja

- **Seperti browser:** tiap akun dibuka di WebView-nya sendiri.
  Sesi login tinggal di cookie WebView akun itu — aplikasi tidak pernah
  meminta atau menyimpan password Anda.
- **Isolasi akun:** navigasi WebView memakai kebijakan default-deny —
  hanya HTTPS dan hanya host yang diizinkan tiap provider
  (lihat `lib/domain/models/ai_provider.dart` dan
  `lib/core/utils/navigation_policy.dart`).
- **Group chat:** satu pesan dikirim ke semua anggota grup, lalu anggota
  menjawab sesuai mode grup — Paralel, Review, atau A2A Relay (sama
  seperti cara kerja tim developer). Bisa kirim file, foto, dan video
  ke grup (disimpan lokal di perangkat).
- **Tanpa server:** semua akun, chat, dan file tersimpan lokal di
  perangkat. Tidak ada akun cloud, tidak ada data yang dikirim ke mana pun.
- **Kuota per akun:** ditampilkan di kartu akun.
- **Proxy per akun:** bisa diatur per akun (HTTP / SOCKS5).

## Yang masih contoh / belum nyata (jujur)

- **Angka kuota** saat ini adalah CONTOH dan selalu diberi label
  "Contoh" di UI. Sinkron kuota nyata (membaca halaman kuota provider
  dari WebView akun itu) adalah tahap berikut.
- **Balasan anggota group chat** saat ini adalah SIMULASI LOKAL dan
  selalu diberi label "Simulasi lokal" di UI. Tahap berikut: mode web —
  pengguna menempel jawaban nyata dari tiap akun, aplikasi merangkumnya.
- **Proxy per akun** tersimpan per akun, tetapi penegakan proxy di dalam
  WebView tiap platform masih tahap berikut (platform channel).
- **Sinkron terenkripsi antar perangkat** masih tahap berikut (rencana:
  transfer langsung lewat LAN terenkripsi, tanpa server).
- **WebView Linux** belum tersedia — di Linux, akun dibuka di browser
  sistem untuk sementara (rencana: webkit2gtk).
- **Logout** membersihkan cookie SEMUA WebView (webview_flutter tidak
  menyediakan hapus cookie per akun).

## Platform

Satu codebase Flutter untuk:

- **Android** (APK) — WebView penuh (`webview_flutter`).
- **Windows** — WebView2 (`webview_windows`).
- **Linux** — build desktop penuh; WebView masih fallback browser sistem.
- macOS / iOS juga didukung kodenya (WebView penuh), tapi bukan target
  utama v0.1.

## Arsitektur

Mengikuti skill `flutter-apply-architecture-best-practices`
(layered + MVVM) dan `flutter-state-management`
(ChangeNotifier + Provider):

```text
lib/
├── main.dart                  # entry point
├── app.dart                   # root widget + dependency injection
├── core/
│   ├── theme/app_theme.dart   # tema putih-slate + teal (Ruang Kerja Live)
│   ├── constants/             # konstanta aplikasi
│   └── utils/navigation_policy.dart  # kebijakan navigasi (murni, ter-test)
├── domain/
│   ├── models/                # Account, AiProvider, GroupChat,
│   │                          # ChatMessage, QuotaInfo, ProxyConfig
│   └── use_cases/relay_engine.dart   # orkestrasi paralel/review/relay
├── data/
│   ├── services/              # StorageService, QuotaService, AgentSimulator
│   └── repositories/          # AccountRepository, GroupChatRepository
└── ui/
    ├── core/widgets/          # ProviderAvatar, QuotaBar
    └── features/
        ├── home/              # navigasi bawah 3 tab
        ├── accounts/          # daftar akun, tambah akun (MVVM)
        ├── browser/           # WebView per akun + kebijakan navigasi
        ├── group_chat/        # daftar grup, chat grup 3 mode (MVVM)
        └── settings/          # penjelasan tanpa-server, proxy, platform
```

## Cara build

```bash
# 1. Instal Flutter SDK (3.50.1 / Dart 3.14.0) dan jalankan:
flutter pub get

# 2. Cek kode:
flutter analyze
flutter test

# 3. Build APK Android (butuh Android SDK):
flutter build apk --release
# Hasil: build/app/outputs/flutter-apk/app-release.apk

# 4. Build Linux:
flutter build linux --release

# 5. Build Windows (di Windows + Visual Studio):
flutter build windows --release
```

## Status v0.1

- [x] Struktur proyek Flutter lengkap (Android + Linux + Windows)
- [x] Model, repository, ViewModel, layar, dan tema
- [x] WebView per akun + kebijakan navigasi allowlist
- [x] Group chat 3 mode + lampiran file/foto/video
- [x] Unit test: kebijakan navigasi, relay engine, model
- [ ] `flutter analyze` bersih — BELUM BISA dijalankan di mesin ini
      (Flutter SDK tidak tersedia; unduhan sedang dicoba)
- [ ] APK / build Linux / Windows — belum bisa di-build di mesin ini
      (butuh Android SDK untuk APK; build Windows butuh Windows)
