# VidDrop — Cross-Platform Multi-Engine Video Downloader

Aplikasi pengunduh video lintas platform (**Android, iOS, Windows, Linux, dan Web**) berbasis **Flutter + Riverpod** dengan arsitektur ekstraksi multi-engine dan antarmuka adaptif (**OLED Dark & Clean Light**).

## Arsitektur Proyek

- **Aplikasi Klien (Flutter):** Root workspace (`/lib`, `/android`, `/ios`, `/windows`, `/linux`, `/macos`, `/web`)
  - **Arsitektur Feature-First & Clean Layered:**
    - `lib/core/` — Design tokens (`app_colors.dart`, `app_theme.dart`), metadata platform (`app_platforms.dart`), typed exceptions (`app_exception.dart`), shared `DioClient`, validator URL, dan formatter.
    - `lib/features/downloader/` — Orkestrasi ekstraktor multi-platform, layanan unduhan file langsung (`DownloadService` dengan progress real-time & pembatalan), controller Riverpod, serta UI input, mode switcher (`Otomatis` / `Video HD` / `Audio`), dan preview 16:9.
    - `lib/features/history/` — Model terstruktur (`HistoryEntry`), repositori persisten (`SharedPreferences`), filter chip per platform, serta aksi salin/hapus riwayat.
    - `lib/features/shell/` — Navigasi adaptif (`NavigationRail` untuk desktop/tablet `>= 720px` dan `NavigationBar` untuk mobile).
    - `lib/shared/` — Komponen UI reusable (`AppSurface`, `AppButton`, `StatusBadge`, `FeedbackBanner`, `EyebrowLabel`).
- **Multi-Engine Extractor Orchestrator (`lib/features/downloader/data/extractors/extractor_orchestrator.dart`):**
  - **YouTube:** Ekstraksi native Dart via `youtube_explode_dart` (stream muxed video+audio, video-only HD, dan audio-only).
  - **TikTok:** Ekstraksi via `TikWM` API (HD No-Watermark, No-Watermark, Watermark, dan MP3 Audio).
  - **X / Twitter:** Ekstraksi via `FxTwitter` API dengan pengurutan varian bitrate tertinggi.
  - **Dailymotion:** Ekstraksi via Dailymotion Player Metadata API.
  - **Instagram & Facebook:** Ekstraksi HTML/meta (`og:video`, `playable_url`) + fallback otomatis ke `yt-dlp` di Desktop.
  - **Desktop Universal Fallback (`yt-dlp`):** Mendeteksi binary `yt-dlp` secara otomatis di Linux/macOS/Windows untuk dukungan ratusan situs tambahan.
  - **Direct Media URL:** Mendukung tautan langsung `.mp4`, `.webm`, `.mov`, `.mkv`, `.mp3`, dan `.m4a`.

## Struktur Direktori

```text
lib/
├── main.dart
├── app.dart
├── viddrop.dart
├── core/
│   ├── constants/        # app_colors.dart, app_platforms.dart
│   ├── errors/           # app_exception.dart
│   ├── network/          # dio_client.dart
│   ├── theme/            # app_theme.dart (Dark & Light)
│   └── utils/            # formatters.dart, url_validator.dart
├── features/
│   ├── downloader/
│   │   ├── data/         # extractors/, models/, services/
│   │   └── presentation/ # controllers/, screens/, widgets/
│   ├── history/
│   │   ├── data/         # models/, repositories/
│   │   └── presentation/ # controllers/, screens/
│   └── shell/
│       └── presentation/ # main_shell.dart
└── shared/
    └── widgets/          # app_buttons.dart, app_surface.dart
```

## Prasyarat & Setup Desktop (`yt-dlp` Opsional)

Untuk dukungan penuh di **Linux / macOS / Windows** (termasuk Instagram, Facebook, dan situs lainnya), pastikan `yt-dlp` terpasang:

```bash
pipx install yt-dlp
yt-dlp --version
```

## Menjalankan Aplikasi Klien Flutter

```bash
flutter pub get
flutter run -d linux       # Linux Desktop
flutter run -d windows     # Windows Desktop
flutter run -d chrome      # Web
flutter run -d android     # Android
```

## Pengujian (Unit, Widget & Integrasi Live)

```bash
flutter analyze
flutter test                                          # Seluruh suite unit, widget, dan integrasi
flutter test test/unit/extractors_test.dart           # Unit test validator, formatter, dan semua extractor
flutter test test/integration/live_extractors_test.dart # Uji live YouTube, TikTok, X, yt-dlp, & unduh file nyata
```
