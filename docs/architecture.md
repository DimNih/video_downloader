# Architecture

VidDrop Studio follows a **Feature-First Clean Architecture** built on **Flutter** and **Riverpod**, keeping platform extraction, download I/O, and UI presentation strictly decoupled.

```text
lib/
├── main.dart                     Entry point (ProviderScope)
├── app.dart                      Root MaterialApp (Light & Dark ThemeMode)
├── viddrop.dart                  Public barrel export
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       OLED Dark & Clean Light design tokens + BuildContext extension
│   │   └── app_platforms.dart    VideoPlatform enum & domain metadata
│   ├── errors/
│   │   └── app_exception.dart    Sealed AppException hierarchy
│   ├── network/
│   │   └── dio_client.dart       Shared Dio factory with browser-like headers & timeouts
│   ├── theme/
│   │   └── app_theme.dart        ThemeData builders (Plus Jakarta Sans + JetBrains Mono)
│   └── utils/
│       ├── formatters.dart       Duration, byte-size, and filename sanitizers
│       └── url_validator.dart    Scheme normalization, URI validation, platform detection
├── features/
│   ├── downloader/
│   │   ├── data/
│   │   │   ├── extractors/       Platform extractors + ExtractorOrchestrator
│   │   │   ├── models/           VideoInfo, VideoFormat, DownloadItem, DownloadStatus
│   │   │   └── services/         DownloadService (conditional IO/Web export)
│   │   └── presentation/
│   │       ├── controllers/      DownloaderNotifier, DownloaderState, DownloadMode
│   │       ├── screens/          HomeScreen
│   │       └── widgets/          UrlInputCard, VideoResultCard, PlatformChipsSection
│   ├── history/
│   │   ├── data/
│   │   │   ├── models/           HistoryEntry (typed JSON round-trip)
│   │   │   └── repositories/     HistoryRepository (SharedPreferences, max 50 items)
│   │   └── presentation/
│   │       ├── controllers/      historyListProvider, historyFilterProvider
│   │       └── screens/          HistoryScreen
│   └── shell/
│       └── presentation/
│           └── screens/          MainShell (responsive NavigationRail / NavigationBar)
└── shared/
    └── widgets/
        ├── app_buttons.dart      AppButton & FeedbackBanner
        └── app_surface.dart      AppSurface, EyebrowLabel, StatusBadge
```

## Layering Rules

1. **`core/`** has zero dependency on `features/` or `shared/`. Validators and formatters are pure functions and 100% unit-testable.
2. **Extractors (`features/downloader/data/extractors/`)** implement the `VideoExtractor` interface (`name`, `canHandle`, `extract`) and never depend on Flutter UI or Riverpod.
3. **`ExtractorOrchestrator`** is the single entry point used by `DownloaderNotifier` to validate URLs, detect platforms, and execute the primary + fallback extractor chain.
4. **Platform-specific I/O (`dart:io`)** is isolated behind Dart conditional exports (`ytdlp_extractor.dart` and `download_service.dart`), ensuring the codebase compiles cleanly for both native targets and Flutter Web.

## Data Flow

```text
User Input (URL)
   │
   ▼
UrlValidator.normalizeAndValidate() ──▶ VideoPlatform
   │
   ▼
ExtractorOrchestrator.fetchVideoInfo()
   ├── Primary Extractor (e.g. YouTubeExplode / TikWM / FxTwitter)
   └── Fallback Extractor (YtDlpExtractor on Desktop)
   │
   ▼
DownloaderNotifier (VideoInfo + selected VideoFormat)
   │
   ├──▶ DownloadService.downloadToDevice() ──▶ Downloads/VidDrop/<title>_<quality>.<ext>
   │                                           (streams progress via Dio CancelToken)
   └──▶ HistoryRepository.add(HistoryEntry) ──▶ SharedPreferences
```

## Adding Support for a New Platform

1. Add the new enum value and domain list to `VideoPlatform` and `AppPlatforms.supported` in `lib/core/constants/app_platforms.dart`.
2. Create `<platform>_extractor.dart` inside `lib/features/downloader/data/extractors/` implementing `VideoExtractor`.
3. Register the extractor in `ExtractorOrchestrator` (`lib/features/downloader/data/extractors/extractor_orchestrator.dart`).
4. Add unit tests using a mocked `Dio` adapter in `test/unit/extractors_test.dart` and live verification in `test/integration/live_extractors_test.dart`.

