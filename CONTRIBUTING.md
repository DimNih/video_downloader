# Contributing

Contributions are welcome — whether it's fixing broken extractors, adding new platform support, improving the UI, or expanding test coverage.

## Development Setup

```bash
git clone https://github.com/DimNih/video_downloader.git
cd video_downloader
flutter pub get
```

Run tests before opening a pull request:

```bash
flutter test test/unit/extractors_test.dart test/widget_test.dart
```

To verify live extraction against real platform URLs:

```bash
flutter test test/integration/live_extractors_test.dart
```

## Architecture & Guidelines

- Keep `lib/core/` free of feature or UI imports.
- Every new platform extractor must implement `VideoExtractor` (`lib/features/downloader/data/extractors/base_extractor.dart`) and use `DioClient.create()` (or an injected `Dio` instance) so it can be unit-tested offline with a mock adapter.
- Guard any `dart:io` usage behind conditional exports (`*_stub.dart` / `*_io.dart`) so Flutter Web builds remain unbroken.
- Avoid `withOpacity()`; use `.withValues(alpha: ...)` for Flutter 3.50+ compatibility.

## Adding a New Platform Extractor

1. Add the platform entry and domains to `lib/core/constants/app_platforms.dart`.
2. Implement `<platform>_extractor.dart` in `lib/features/downloader/data/extractors/`.
3. Register it in `ExtractorOrchestrator` (`lib/features/downloader/data/extractors/extractor_orchestrator.dart`).
4. Add unit tests with mocked responses in `test/unit/extractors_test.dart`.

