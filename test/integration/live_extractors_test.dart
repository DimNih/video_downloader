import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_downloader/core/network/dio_client.dart';
import 'package:video_downloader/features/downloader/data/extractors/dailymotion_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/direct_url_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/extractor_orchestrator.dart';
import 'package:video_downloader/features/downloader/data/extractors/tiktok_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/twitter_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/youtube_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/ytdlp_extractor_io.dart';

void main() {
  final orchestrator = ExtractorOrchestrator();

  group('Live Downloader Integration Tests', () {
    test('YouTube live extraction succeeds with muxed + audio formats', () async {
      final info = await YouTubeExtractor().extract(
        Uri.parse('https://www.youtube.com/watch?v=jNQXAC9IVRw'),
      );
      expect(info.title, isNotEmpty);
      expect(info.formats, isNotEmpty);
      expect(info.formats.any((f) => f.url.startsWith('http')), isTrue);
    }, timeout: const Timeout(Duration(seconds: 45)));

    test('TikTok live extraction succeeds via TikWM', () async {
      final info = await TikTokExtractor().extract(
        Uri.parse('https://www.tiktok.com/@tiktok/video/7106594312292453675'),
      );
      expect(info.title, isNotEmpty);
      expect(info.formats, isNotEmpty);
      expect(info.formats.first.url, startsWith('http'));
    }, timeout: const Timeout(Duration(seconds: 45)));

    test('X / Twitter live extraction succeeds via FxTwitter', () async {
      final info = await TwitterExtractor().extract(
        Uri.parse('https://x.com/SpaceX/status/1732824684683784516'),
      );
      expect(info.title, isNotEmpty);
      expect(info.formats, isNotEmpty);
      expect(info.formats.first.url, startsWith('http'));
    }, timeout: const Timeout(Duration(seconds: 45)));

    test('Dailymotion live extraction succeeds via Metadata API', () async {
      final info = await DailymotionExtractor().extract(
        Uri.parse('https://www.dailymotion.com/video/x84sh87'),
      );
      expect(info.title, isNotEmpty);
      expect(info.formats, isNotEmpty);
    }, timeout: const Timeout(Duration(seconds: 45)));

    test('Direct MP4 URL extraction succeeds', () async {
      final info = await DirectUrlExtractor().extract(
        Uri.parse('https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'),
      );
      expect(info.title, 'ForBiggerBlazes.mp4');
      expect(info.formats.first.ext, 'mp4');
    });

    test('yt-dlp binary is available and extracts video info', () async {
      final available = await YtDlpExtractor.isAvailable();
      expect(available, isTrue);

      final info = await YtDlpExtractor().extract(
        Uri.parse('https://www.youtube.com/watch?v=jNQXAC9IVRw'),
      );
      expect(info.title, isNotEmpty);
      expect(info.formats, isNotEmpty);
    }, timeout: const Timeout(Duration(seconds: 45)));

    test('Orchestrator end-to-end extraction + real file download succeeds', () async {
      final info = await orchestrator.fetchVideoInfo(
        'https://www.tiktok.com/@tiktok/video/7106594312292453675',
      );
      expect(info.formats, isNotEmpty);

      final format = info.formats.last; // smallest/audio or SD stream for fast test
      final tempDir = await Directory.systemTemp.createTemp('viddrop_e2e_');
      final savePath = '${tempDir.path}/test_download.${format.ext}';

      try {
        final dio = DioClient.create();
        int lastReceived = 0;
        await dio.download(
          format.url,
          savePath,
          onReceiveProgress: (received, total) {
            lastReceived = received;
          },
          options: Options(receiveTimeout: const Duration(seconds: 45)),
        );

        final file = File(savePath);
        expect(await file.exists(), isTrue);
        expect(await file.length(), greaterThan(1024));
        expect(lastReceived, greaterThan(1024));
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    }, timeout: const Timeout(Duration(seconds: 60)));
  });
}

