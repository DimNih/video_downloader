import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_downloader/core/constants/app_platforms.dart';
import 'package:video_downloader/core/errors/app_exception.dart';
import 'package:video_downloader/core/utils/formatters.dart';
import 'package:video_downloader/core/utils/url_validator.dart';
import 'package:video_downloader/features/downloader/data/extractors/base_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/dailymotion_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/direct_url_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/extractor_orchestrator.dart';
import 'package:video_downloader/features/downloader/data/extractors/facebook_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/instagram_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/remote_backend_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/tiktok_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/twitter_extractor.dart';
import 'package:video_downloader/features/downloader/data/extractors/ytdlp_extractor_io.dart';
import 'package:video_downloader/features/downloader/data/models/video_model.dart';

class _MockAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) handler;

  _MockAdapter(this.handler);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }
}

Dio _mockDio(Map<String, dynamic> jsonMap, {int statusCode = 200}) {
  final dio = Dio();
  dio.httpClientAdapter = _MockAdapter((_) {
    return ResponseBody.fromString(
      json.encode(jsonMap),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  });
  return dio;
}

Dio _mockHtmlDio(String html, {int statusCode = 200}) {
  final dio = Dio();
  dio.httpClientAdapter = _MockAdapter((_) {
    return ResponseBody.fromString(
      html,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['text/html'],
      },
    );
  });
  return dio;
}

class _FakeExtractor implements VideoExtractor {
  @override
  final String name;
  final VideoInfo? result;
  final Object? error;

  _FakeExtractor({
    required this.name,
    this.result,
    this.error,
  });

  @override
  bool canHandle(Uri uri, VideoPlatform platform) => true;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    if (error != null) throw error!;
    return result!;
  }
}

void main() {
  group('UrlValidator & Formatters', () {
    test('normalizes URLs without scheme and detects all platforms', () {
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('youtube.com/watch?v=dQw4w9WgXcQ'),
        ),
        VideoPlatform.youtube,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://youtu.be/dQw4w9WgXcQ'),
        ),
        VideoPlatform.youtube,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://vt.tiktok.com/ZSY123/'),
        ),
        VideoPlatform.tiktok,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://www.instagram.com/reel/abc/'),
        ),
        VideoPlatform.instagram,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://x.com/SpaceX/status/123'),
        ),
        VideoPlatform.twitter,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://fb.watch/xyz/'),
        ),
        VideoPlatform.facebook,
      );
      expect(
        UrlValidator.detectPlatform(
          UrlValidator.normalizeAndValidate('https://dai.ly/x8m3u7q'),
        ),
        VideoPlatform.dailymotion,
      );
    });

    test('throws InvalidUrlException on empty or malformed URLs', () {
      expect(
        () => UrlValidator.normalizeAndValidate('   '),
        throwsA(isA<InvalidUrlException>()),
      );
      expect(
        () => UrlValidator.normalizeAndValidate('not_a_url'),
        throwsA(isA<InvalidUrlException>()),
      );
      expect(
        () => UrlValidator.normalizeAndValidate('ftp://example.com/file.mp4'),
        throwsA(isA<InvalidUrlException>()),
      );
    });

    test('formats durations, bytes, and filenames accurately', () {
      expect(Formatters.formatDurationSeconds(65), '01:05');
      expect(Formatters.formatDurationSeconds(3665), '1:01:05');
      expect(Formatters.formatBytes(1536), '1.5 KB');
      expect(Formatters.formatBytes(5 * 1024 * 1024), '5.0 MB');
      expect(Formatters.sanitizeFileName('Video: Test / 100%?'), 'Video Test 100%');
    });
  });

  group('Platform Extractors (Unit)', () {
    test('TikTokExtractor parses HD, No-WM, WM, and MP3 formats', () async {
      final dio = _mockDio({
        'code': 0,
        'msg': 'success',
        'data': {
          'id': '7106594312292453675',
          'title': 'Frog Minecraft',
          'duration': 18,
          'cover': 'https://cdn.example.com/cover.jpg',
          'author': {'nickname': 'TikTokCreator'},
          'hdplay': 'https://cdn.example.com/hd.mp4',
          'hd_size': 10485760,
          'play': 'https://cdn.example.com/sd.mp4',
          'wmplay': 'https://cdn.example.com/wm.mp4',
          'music': 'https://cdn.example.com/audio.mp3',
        },
      });

      final extractor = TikTokExtractor(dio: dio);
      final info = await extractor.extract(
        Uri.parse('https://www.tiktok.com/@tiktok/video/7106594312292453675'),
      );

      expect(info.title, 'Frog Minecraft');
      expect(info.author, 'TikTokCreator');
      expect(info.duration, '00:18');
      expect(info.platform, 'TikTok');
      expect(info.formats.length, 4);
      expect(info.formats.first.quality, '1080p');
      expect(info.formats.last.isAudioOnly, true);
    });

    test('TwitterExtractor parses FxTwitter response and reverses quality order', () async {
      final dio = _mockDio({
        'code': 200,
        'message': 'OK',
        'tweet': {
          'id': '1732824684683784516',
          'text': 'Starship launch\nhttps://t.co/abc',
          'author': {'name': 'SpaceX'},
          'media': {
            'videos': [
              {
                'duration': 42.3,
                'thumbnail_url': 'https://pbs.twimg.com/thumb.jpg',
                'url': 'https://video.twimg.com/720.mp4',
                'formats': [
                  {
                    'url': 'https://video.twimg.com/360.mp4',
                    'container': 'mp4',
                    'bitrate': 300000,
                  },
                  {
                    'url': 'https://video.twimg.com/1080.mp4',
                    'container': 'mp4',
                    'bitrate': 2500000,
                  },
                ],
              }
            ],
          },
        },
      });

      final extractor = TwitterExtractor(dio: dio);
      final info = await extractor.extract(
        Uri.parse('https://x.com/SpaceX/status/1732824684683784516'),
      );

      expect(info.title, 'Starship launch');
      expect(info.author, 'SpaceX');
      expect(info.duration, '00:42');
      expect(info.formats.length, 2);
      expect(info.formats.first.quality, '1080p');
      expect(info.formats.last.quality, '360p');
    });

    test('DailymotionExtractor parses qualities and metadata', () async {
      final dio = _mockDio({
        'id': 'x8test',
        'title': 'Dailymotion Sample',
        'duration': 125,
        'owner': {'screenname': 'DMChannel'},
        'posters': {'720': 'https://dm.example.com/poster.jpg'},
        'qualities': {
          '720': [
            {'type': 'video/mp4', 'url': 'https://dm.example.com/720.mp4'},
          ],
          '480': [
            {'type': 'video/mp4', 'url': 'https://dm.example.com/480.mp4'},
          ],
        },
      });

      final extractor = DailymotionExtractor(dio: dio);
      final info = await extractor.extract(
        Uri.parse('https://www.dailymotion.com/video/x8test'),
      );

      expect(info.title, 'Dailymotion Sample');
      expect(info.author, 'DMChannel');
      expect(info.duration, '02:05');
      expect(info.formats.length, 2);
      expect(info.formats.first.quality, '720p');
    });

    test('InstagramExtractor parses og:video and og:title from embed HTML', () async {
      final dio = _mockHtmlDio('''
        <html><head>
          <meta property="og:title" content="Cool Reel &amp; More" />
          <meta property="og:image" content="https://cdn.ig.com/thumb.jpg" />
          <meta property="og:video" content="https://cdn.ig.com/reel.mp4" />
        </head></html>
      ''');

      final extractor = InstagramExtractor(dio: dio);
      final info = await extractor.extract(
        Uri.parse('https://www.instagram.com/reel/C12345/'),
      );

      expect(info.title, 'Cool Reel & More');
      expect(info.formats.first.url, 'https://cdn.ig.com/reel.mp4');
    });

    test('FacebookExtractor parses HD and SD playable URLs', () async {
      final dio = _mockHtmlDio(r'''
        <html><head>
          <meta property="og:title" content="FB Clip" />
        </head><body>
          <script>
            {"playable_url_quality_hd":"https:\/\/video.fb.com\/hd.mp4","playable_url":"https:\/\/video.fb.com\/sd.mp4"}
          </script>
        </body></html>
      ''');

      final extractor = FacebookExtractor(dio: dio);
      final info = await extractor.extract(
        Uri.parse('https://www.facebook.com/watch/?v=123456'),
      );

      expect(info.title, 'FB Clip');
      expect(info.formats.length, 2);
      expect(info.formats.first.url, 'https://video.fb.com/hd.mp4');
    });

    test('DirectUrlExtractor handles direct mp4 and mp3 links', () async {
      final extractor = DirectUrlExtractor();
      final uri = Uri.parse('https://example.com/media/demo_clip.mp4');
      expect(extractor.canHandle(uri, VideoPlatform.other), true);
      final info = await extractor.extract(uri);
      expect(info.title, 'demo_clip.mp4');
      expect(info.formats.first.ext, 'mp4');
    });

    test('YtDlpExtractor.parseYtDlpJson prioritizes muxed video+audio streams', () {
      final info = YtDlpExtractor.parseYtDlpJson({
        'id': 'yt123',
        'title': 'Complex Test Video',
        'uploader': 'TestUploader',
        'duration': 95,
        'thumbnail': 'https://img.youtube.com/vi/yt123/maxresdefault.jpg',
        'formats': [
          {
            'url': 'https://cdn.example.com/1080_video_only.mp4',
            'protocol': 'https',
            'vcodec': 'avc1',
            'acodec': 'none',
            'ext': 'mp4',
            'height': 1080,
          },
          {
            'url': 'https://cdn.example.com/720_muxed.mp4',
            'protocol': 'https',
            'vcodec': 'avc1',
            'acodec': 'mp4a',
            'ext': 'mp4',
            'height': 720,
          },
          {
            'url': 'https://cdn.example.com/audio.m4a',
            'protocol': 'https',
            'vcodec': 'none',
            'acodec': 'mp4a',
            'ext': 'm4a',
            'abr': 128,
          },
        ],
      }, Uri.parse('https://www.youtube.com/watch?v=yt123'));

      expect(info.title, 'Complex Test Video');
      expect(info.duration, '01:35');
      expect(info.formats.first.quality, '720p');
      expect(info.formats.first.hasAudio, true);
      expect(info.formats.last.isAudioOnly, true);
    });

    test('ExtractorOrchestrator falls back to next extractor on failure', () async {
      final orchestrator = ExtractorOrchestrator(
        extractors: [
          _FakeExtractor(
            name: 'PrimaryFail',
            error: const ExtractionException('Primary failed'),
          ),
          _FakeExtractor(
            name: 'FallbackOK',
            result: const VideoInfo(
              id: '1',
              title: 'Recovered Video',
              sourceUrl: 'https://www.tiktok.com/@a/video/1',
              extractorUsed: 'FallbackOK',
              formats: [
                VideoFormat(
                  label: '720p MP4',
                  quality: '720p',
                  ext: 'mp4',
                  url: 'https://cdn.example.com/1.mp4',
                ),
              ],
            ),
          ),
        ],
        ytDlp: null,
      );

      final info = await orchestrator.fetchVideoInfo('https://www.tiktok.com/@a/video/1');
      expect(info.title, 'Recovered Video');
      expect(info.extractorUsed, 'FallbackOK');
    });

    test('RemoteBackendExtractor signs requests with HMAC-SHA256 and parses response', () async {
      late Map<String, dynamic> capturedHeaders;
      final dio = Dio();
      dio.httpClientAdapter = _MockAdapter((options) {
        capturedHeaders = options.headers;
        return ResponseBody.fromString(
          json.encode({
            'ok': true,
            'data': {
              'id': '999',
              'title': 'Backend Extracted Clip',
              'author': 'DimNih',
              'duration': '00:45',
              'platform': 'TikTok',
              'extractorUsed': 'Backend:TikWM',
              'formats': [
                {
                  'label': 'HD No Watermark (MP4)',
                  'quality': '1080p',
                  'ext': 'mp4',
                  'url': 'https://cdn.example.com/999.mp4',
                },
              ],
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final extractor = RemoteBackendExtractor(
        dio: dio,
        baseUrl: 'https://dimaserlan.my.id/downloader',
        secret: 'test_secret',
      );

      final info = await extractor.extract(
        Uri.parse('https://www.tiktok.com/@user/video/999'),
      );

      expect(capturedHeaders['X-VidDrop-Timestamp'], isNotNull);
      expect(capturedHeaders['X-VidDrop-Nonce'], isNotNull);
      expect(capturedHeaders['X-VidDrop-Signature'], hasLength(64));
      expect(info.title, 'Backend Extracted Clip');
      expect(info.extractorUsed, 'Backend:TikWM');
      expect(info.formats.first.url, 'https://cdn.example.com/999.mp4');
    });
  });
}
