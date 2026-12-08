<div align="center">
  <img src="docs/banner.png" alt="VidDrop Studio — Multi-Engine Video Downloader" width="100%" />

  <h1>VidDrop Studio — Cross-Platform Video Downloader</h1>
  <p>
    Modern, multi-engine video &amp; audio downloader built with <strong>Flutter + Riverpod</strong> for
    <strong>Android, iOS, Linux, Windows, macOS, and Web</strong>.
  </p>

  <p>
    <a href="https://github.com/DimNih/video_downloader/actions/workflows/ci.yml">
      <img src="https://github.com/DimNih/video_downloader/actions/workflows/ci.yml/badge.svg" alt="CI" />
    </a>
    <img src="https://img.shields.io/badge/flutter-3.50%2B-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50+" />
    <img src="https://img.shields.io/badge/dart-3.11%2B-0175C2?logo=dart&logoColor=white" alt="Dart 3.11+" />
    <img src="https://img.shields.io/badge/state-Riverpod-5E6AD2" alt="Riverpod" />
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/license-MIT-22C55E" alt="MIT License" />
    </a>
    <img src="https://img.shields.io/badge/tests-21%20passed-22C55E" alt="21 Tests Passed" />
  </p>
</div>

---

**VidDrop Studio** combines native Dart extractors, public JSON metadata APIs, and an automatic desktop `yt-dlp` fallback into one resilient **Extractor Orchestrator**. It features a responsive dual-theme interface (**OLED Dark** and **Clean Light**), real-time streaming downloads to device storage with progress & cancellation, and persistent download history with platform filtering.

## Features

| Area | Capabilities |
| :--- | :--- |
| **Multi-Engine Extraction** | Automatic routing and fallback across **YouTube** (`youtube_explode_dart`), **TikTok** (`TikWM`), **X / Twitter** (`FxTwitter`), **Dailymotion** (Player Metadata API), **Instagram**, **Facebook**, **Direct Media URLs**, and **`yt-dlp`** on Desktop. |
| **Mode Switcher (`Auto` / `Video HD` / `Audio`)** | Cobalt-inspired segmented mode toggle that automatically selects the best muxed HD video or audio-only stream (`MP3` / `M4A`) for you. |
| **In-App Streaming Downloader** | Downloads media directly to `Downloads/VidDrop/` with live byte progress (`%`, `MB/s` received/total), `CancelToken` cancellation, filename sanitization, plus external browser & clipboard fallbacks. |
| **16:9 Rich Media Preview** | Displays video thumbnail, duration badge, platform accent pill, author/channel name, active extractor engine tag, and interactive quality/format chips with file size readouts. |
| **Persistent History & Filtering** | Stores up to 50 recent downloads locally via `SharedPreferences` with horizontal platform filter chips, URL copy, and per-item or bulk deletion. |
| **Adaptive Dual-Theme UI** | Switchable **OLED Dark** and **Clean Light** themes using `Plus Jakarta Sans` + `JetBrains Mono`, with an `82px` `NavigationRail` on desktop/tablet (`>= 720px`) and a bottom `NavigationBar` on mobile. |

---

## App Screenshots

| Home (OLED Dark) | Home (Clean Light) |
| :---: | :---: |
| <img src="docs/screenshots/home_dark.png" width="280" alt="Home OLED Dark" /> | <img src="docs/screenshots/home_light.png" width="280" alt="Home Clean Light" /> |

| Format Preview & Streaming Progress | History & Platform Filters |
| :---: | :---: |
| <img src="docs/screenshots/result_preview.png" width="280" alt="Format Preview and Progress" /> | <img src="docs/screenshots/history.png" width="280" alt="History Screen" /> |

---

## Supported Platforms & Engines

| Platform | Primary Engine | Desktop Fallback | Extracted Formats |
| :--- | :--- | :--- | :--- |
| **YouTube** | `YouTubeExtractor` (`youtube_explode_dart`) | `YtDlpExtractor` | Muxed MP4 (`720p`, `360p`), Video-Only (`1080p+`), Audio-Only (`M4A`/`WebM`) |
| **TikTok** | `TikTokExtractor` (`TikWM API`) | `YtDlpExtractor` | `1080p` HD No-Watermark, `720p` No-Watermark, `540p` Watermark, `MP3` Audio |
| **X / Twitter** | `TwitterExtractor` (`FxTwitter API`) | `YtDlpExtractor` | All MP4 variants sorted by highest bitrate (`1080p` → `360p`) |
| **Dailymotion** | `DailymotionExtractor` (Metadata API) | `YtDlpExtractor` | `720p`, `480p`, `360p`, `Auto` (`MP4` / `M3U8`) |
| **Instagram** | `YtDlpExtractor` (Desktop) / `InstagramExtractor` | `InstagramExtractor` | Public Reels/Posts `MP4` (`og:video` / `video_url`) |
| **Facebook** | `YtDlpExtractor` (Desktop) / `FacebookExtractor` | `FacebookExtractor` | `HD` & `SD` `MP4` (`playable_url_quality_hd` / `playable_url`) |
| **Direct URL** | `DirectUrlExtractor` | `YtDlpExtractor` | Direct `.mp4`, `.webm`, `.mov`, `.mkv`, `.mp3`, `.m4a` links |

---

## Quick Start

### 1. Clone & install dependencies

```bash
git clone https://github.com/DimNih/video_downloader.git
cd video_downloader
flutter pub get
```

### 2. Optional: Enable universal `yt-dlp` support on Desktop

On **Linux, macOS, and Windows**, `YtDlpExtractor` automatically detects `yt-dlp` on `PATH` or `~/.local/bin/yt-dlp` for Instagram, Facebook, and hundreds of additional sites:

```bash
pipx install yt-dlp
yt-dlp --version
```

### 3. Run the app

```bash
flutter run -d linux       # Linux Desktop
flutter run -d windows     # Windows Desktop
flutter run -d chrome      # Web
flutter run -d android     # Android
```

---

## Documentation

- [Architecture Overview](docs/architecture.md) — Feature-First Clean Architecture, layering rules, Riverpod state flow, and IO/Web conditional exports.
- [Extractor & Download Specification](docs/extractors.md) — technical breakdown of all 8 extractors, routing/fallback order, and `DownloadService` storage behavior.
- [Troubleshooting Guide](docs/troubleshooting.md) — common fixes for extraction errors, `yt-dlp` detection, Web CORS, and build issues.
- [Changelog](CHANGELOG.md) — version history and notable changes.
- [Contributing](CONTRIBUTING.md) — development setup, test conventions, and adding new extractors.
- [Security Policy](SECURITY.md) — privacy scope, URL/filename sanitization, and vulnerability reporting.

---

## Project Structure

```text
video_downloader/
├── lib/
│   ├── main.dart                         # App entry point & portrait orientation lock
│   ├── app.dart                          # VidDropApp root (Light/Dark theme wiring)
│   ├── viddrop.dart                      # Barrel exports
│   ├── core/
│   │   ├── constants/                    # app_colors.dart (tokens), app_platforms.dart
│   │   ├── errors/                       # Typed AppException hierarchy
│   │   ├── network/                      # Shared DioClient factory
│   │   ├── theme/                        # AppTheme.dark & AppTheme.light
│   │   └── utils/                        # UrlValidator & Formatters
│   ├── features/
│   │   ├── downloader/
│   │   │   ├── data/
│   │   │   │   ├── extractors/           # 8 extractors + ExtractorOrchestrator
│   │   │   │   ├── models/               # VideoInfo, VideoFormat, DownloadItem
│   │   │   │   └── services/             # DownloadService (IO + Web stub)
│   │   │   └── presentation/
│   │   │       ├── controllers/          # DownloaderNotifier & Riverpod providers
│   │   │       ├── screens/              # HomeScreen
│   │   │       └── widgets/              # UrlInputCard, VideoResultCard, PlatformChips
│   │   ├── history/
│   │   │   ├── data/                     # HistoryEntry model & HistoryRepository
│   │   │   └── presentation/             # HistoryController & HistoryScreen
│   │   └── shell/
│   │       └── presentation/             # MainShell (NavigationRail / NavigationBar)
│   └── shared/
│       └── widgets/                      # AppButton, AppSurface, StatusBadge, FeedbackBanner
├── test/
│   ├── unit/extractors_test.dart         # Unit tests for validators, formatters, & extractors
│   ├── integration/live_extractors_test.dart # Live E2E extraction & real file download tests
│   └── widget_test.dart                  # UI render, mode switcher, & navigation smoke tests
└── docs/                                 # Architecture, extractor specs, & troubleshooting
```

---

## Development & Testing

```bash
# Run static analyzer
flutter analyze

# Run full test suite (unit + widget + live integration)
flutter test

# Run only offline unit & widget tests
flutter test test/unit/extractors_test.dart test/widget_test.dart

# Run live end-to-end downloader & file-save verification
flutter test test/integration/live_extractors_test.dart
```

---

## Disclaimer & Legal

VidDrop Studio is an independent open-source utility intended for downloading public or personally owned media and content you have permission to save. Users are responsible for complying with the Terms of Service of each platform and applicable copyright laws.

## License

Licensed under the [MIT License](LICENSE).
