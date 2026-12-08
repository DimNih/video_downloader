# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-12-08

### Added
- **Multi-Engine Extractor Orchestrator** (`ExtractorOrchestrator`) replacing the legacy `SaveFromService`:
  - `YouTubeExtractor` powered by `youtube_explode_dart` (muxed MP4, video-only HD, audio-only).
  - `TikTokExtractor` powered by TikWM API (HD No-Watermark, No-Watermark, Watermark, MP3).
  - `TwitterExtractor` powered by FxTwitter API (all MP4 bitrate variants).
  - `DailymotionExtractor` powered by Dailymotion Player Metadata API.
  - `InstagramExtractor`, `FacebookExtractor`, and `DirectUrlExtractor`.
  - `YtDlpExtractor` (Desktop IO conditional import) with automatic binary detection for Linux/macOS/Windows.
- **In-App Streaming Downloader** (`DownloadService`):
  - Saves files directly to `Downloads/VidDrop/` with real-time progress (`receivedBytes` / `totalBytes`), `CancelToken` cancellation, and filename sanitization.
- **Production Feature-First Structure**:
  - Reorganized codebase into `lib/core/`, `lib/features/downloader/`, `lib/features/history/`, `lib/features/shell/`, and `lib/shared/`.
- **UI/UX Remake (Dual-Theme)**:
  - Added switchable **OLED Dark** and **Clean Light** themes with `Plus Jakarta Sans` + `JetBrains Mono`.
  - Responsive `MainShell` (`82px` `NavigationRail` on `>= 720px`, `NavigationBar` on mobile).
  - Live platform detection pill, `Otomatis` / `Video HD` / `Audio` mode switcher, 16:9 thumbnail preview card, and horizontal platform filter chips in History.
- **Comprehensive Test Suite & Documentation**:
  - Added 11 unit tests (`test/unit/extractors_test.dart`), widget smoke test (`test/widget_test.dart`), and 5 live integration tests (`test/integration/live_extractors_test.dart`).
  - Added full documentation (`README.md`, `docs/architecture.md`, `docs/extractors.md`, `docs/troubleshooting.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `LICENSE`).

## [1.0.0] - 2026-12-01

### Added
- Initial VidDrop Flutter prototype with `SaveFromService`, `url_launcher` download trigger, and basic `SharedPreferences` history.

