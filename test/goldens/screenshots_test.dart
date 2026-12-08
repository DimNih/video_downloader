import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_downloader/app.dart';
import 'package:video_downloader/core/constants/app_colors.dart';
import 'package:video_downloader/core/theme/app_theme.dart';
import 'package:video_downloader/features/downloader/data/models/video_model.dart';
import 'package:video_downloader/features/downloader/presentation/controllers/downloader_controller.dart';
import 'package:video_downloader/features/downloader/presentation/widgets/video_result_card.dart';
import 'package:video_downloader/features/history/data/models/history_entry.dart';
import 'package:video_downloader/features/history/presentation/controllers/history_controller.dart';
import 'package:video_downloader/features/history/presentation/screens/history_screen.dart';

Future<void> _loadTestFonts() async {
  final materialIcons = File(
    '/home/dimas/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (await materialIcons.exists()) {
    final loader = FontLoader('MaterialIcons');
    loader.addFont(
      Future.value(ByteData.sublistView(await materialIcons.readAsBytes())),
    );
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadTestFonts();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Render Home Dark screenshot', (tester) async {
    tester.view.physicalSize = const Size(860, 1720);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: VidDropApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(VidDropApp),
      matchesGoldenFile('../../docs/screenshots/home_dark.png'),
    );
  });

  testWidgets('Render Home Light screenshot', (tester) async {
    tester.view.physicalSize = const Size(860, 1720);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          brandThemeProvider.overrideWith((_) => AppBrandTheme.paper),
        ],
        child: const VidDropApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(VidDropApp),
      matchesGoldenFile('../../docs/screenshots/home_light.png'),
    );
  });

  testWidgets('Render Result Preview & Progress screenshot', (tester) async {
    tester.view.physicalSize = const Size(860, 1720);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    const sampleInfo = VideoInfo(
      id: 'yt-demo',
      title: 'Building High-Craft Cross-Platform Apps with Flutter',
      author: 'Flutter Engineering',
      duration: '12:48',
      platform: 'YouTube',
      sourceUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      extractorUsed: 'YouTubeExplode',
      formats: [
        VideoFormat(
          label: '1080p MP4',
          quality: '1080p',
          ext: 'mp4',
          url: 'https://cdn.example.com/1080.mp4',
          fileSizeBytes: 48 * 1024 * 1024,
        ),
        VideoFormat(
          label: '720p MP4',
          quality: '720p',
          ext: 'mp4',
          url: 'https://cdn.example.com/720.mp4',
          fileSizeBytes: 24 * 1024 * 1024,
        ),
        VideoFormat(
          label: 'Audio Only (128kbps M4A)',
          quality: '128kbps',
          ext: 'm4a',
          url: 'https://cdn.example.com/audio.m4a',
          fileSizeBytes: 6 * 1024 * 1024,
          isAudioOnly: true,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: VideoResultCard(
                info: sampleInfo,
                selectedFormat: sampleInfo.formats.first,
                onFormatChanged: (_) {},
                onDownloadDevice: () {},
                onOpenBrowser: () {},
                onCancelDownload: () {},
                isDownloading: true,
                progress: 0.74,
                receivedBytes: 35 * 1024 * 1024,
                totalBytes: 48 * 1024 * 1024,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/result_preview.png'),
    );
  });

  testWidgets('Render History Screen screenshot', (tester) async {
    tester.view.physicalSize = const Size(860, 1720);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final sampleHistory = [
      HistoryEntry(
        id: '1',
        title: 'Starship Second Flight Test Highlights',
        url: 'https://x.com/SpaceX/status/1732824684683784516',
        platform: 'X (Twitter)',
        format: '1080p (MP4)',
        timestamp: DateTime(2026, 12, 8, 21, 30),
      ),
      HistoryEntry(
        id: '2',
        title: 'Minecraft Frogs Community Showcase',
        url: 'https://www.tiktok.com/@tiktok/video/7106594312292453675',
        platform: 'TikTok',
        format: 'HD No Watermark (MP4)',
        timestamp: DateTime(2026, 12, 8, 20, 15),
      ),
      HistoryEntry(
        id: '3',
        title: 'Me at the zoo — First YouTube Video',
        url: 'https://www.youtube.com/watch?v=jNQXAC9IVRw',
        platform: 'YouTube',
        format: '720p MP4',
        timestamp: DateTime(2026, 12, 8, 19, 05),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          historyListProvider.overrideWith((_) async => sampleHistory),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/history.png'),
    );
  });
}
