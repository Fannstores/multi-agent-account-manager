# Catatan Build — Manajer Akun Multi-Agent

Status per 2026-12-05 malam (WIT):
- `flutter pub get` — OK (104 dependensi).
- `flutter analyze` — bersih, No issues found.
- `flutter test` — 15/15 lolos.
- Android SDK sudah terpasang di VM ini: `~/Android`
  (platform 35 & 36, build-tools 35.0.0 & 36.0.0, NDK 28.2.13676358,
  cmdline-tools, lisensi sudah ditulis).
- JDK 17 (Temurin) di `~/jdk17`, Gradle 8.10.2 sudah diunduh dan
  ditempatkan di folder wrapper (`~/.gradle` dan `/root/.gradle`).
- Proxy Gradle sudah dikonfigurasi di `~/.gradle/gradle.properties`
  dan `/root/.gradle/gradle.properties`.

## Cara build APK

```sh
export JAVA_HOME=~/jdk17
flutter build apk --release
# Hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Yang masih menghalangi (per 2026-12-05)

Build APK di VM ini tertahan karena Gradle tidak bisa bicara dengan
daemon-nya: koneksi TCP loopback dari proses Java dicegat sandbox
("Other TCP connections is turned off... switch other_tcp from Deny
to Ask" di Muse Settings → Permissions → Direct network protocols).
Solusinya: ubah pengaturan itu ke Ask, lalu jalankan ulang perintah
build di atas. Alternatif: build di PC Boss lewat bridge (di sana
Android SDK masih harus diinstal dulu — buka Android Studio sekali).

## GitHub

Target: https://github.com/Fannstores/multi-agent-account-manager
(private, sudah dibuat kosong). Push dari VM ini belum bisa karena
konektor GitHub di Muse belum terhubung — perlu otorisasi Boss dulu
di https://agent.meta.ai/connectors/connect/github lalu pilih repo itu.
