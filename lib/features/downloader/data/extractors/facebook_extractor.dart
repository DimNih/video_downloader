import 'package:dio/dio.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts public Facebook videos by parsing `playable_url` / `hd_src` / `og:video`.
class FacebookExtractor implements VideoExtractor {
  final Dio _dio;

  FacebookExtractor({Dio? dio}) : _dio = dio ?? DioClient.create();

  @override
  String get name => 'FacebookHTML';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.facebook;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    try {
      final resp = await _dio.get<String>(
        uri.toString(),
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'Accept':
                'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Sec-Fetch-Mode': 'navigate',
          },
        ),
      );

      final html = resp.data ?? '';
      if (html.isEmpty) {
        throw const ExtractionException('Respons halaman Facebook kosong.');
      }

      final formats = <VideoFormat>[];
      final hdUrl = _matchJsonUrl(html, [
        r'"playable_url_quality_hd"\s*:\s*"([^"]+)"',
        r'"browser_native_hd_url"\s*:\s*"([^"]+)"',
        r'hd_src\s*:\s*"([^"]+)"',
      ]);
      final sdUrl = _matchJsonUrl(html, [
        r'"playable_url"\s*:\s*"([^"]+)"',
        r'"browser_native_sd_url"\s*:\s*"([^"]+)"',
        r'sd_src\s*:\s*"([^"]+)"',
      ]);
      final ogVideo = _extractMeta(html, 'og:video');

      if (hdUrl != null) {
        formats.add(VideoFormat(
          label: 'HD (MP4)',
          quality: '720p',
          ext: 'mp4',
          url: hdUrl,
        ));
      }
      if (sdUrl != null && sdUrl != hdUrl) {
        formats.add(VideoFormat(
          label: 'SD (MP4)',
          quality: '480p',
          ext: 'mp4',
          url: sdUrl,
        ));
      }
      if (formats.isEmpty && ogVideo != null && ogVideo.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'Standard (MP4)',
          quality: 'SD',
          ext: 'mp4',
          url: _unescape(ogVideo),
        ));
      }

      if (formats.isEmpty) {
        throw const ExtractionException(
          'Video Facebook tidak ditemukan (mungkin privat atau membutuhkan login).',
        );
      }

      final title = _extractMeta(html, 'og:title') ?? 'Facebook Video';
      final thumb = _extractMeta(html, 'og:image');

      return VideoInfo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _unescape(title),
        thumbnailUrl: thumb != null ? _unescape(thumb) : null,
        platform: VideoPlatform.facebook.displayName,
        sourceUrl: uri.toString(),
        formats: formats,
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Gagal menghubungi Facebook.', e);
    } catch (e) {
      throw ExtractionException(
        'Gagal mengekstrak video Facebook: $e',
        cause: e,
      );
    }
  }

  String? _matchJsonUrl(String html, List<String> patterns) {
    for (final p in patterns) {
      final match = RegExp(p).firstMatch(html);
      if (match != null && match.group(1) != null) {
        final cleaned = _unescape(match.group(1)!);
        if (cleaned.startsWith('http')) return cleaned;
      }
    }
    return null;
  }

  String? _extractMeta(String html, String property) {
    final m1 = RegExp(
      '<meta[^>]+property=["\']${RegExp.escape(property)}["\'][^>]+content=["\']([^"\']+)["\']',
      caseSensitive: false,
    ).firstMatch(html);
    return m1?.group(1);
  }

  String _unescape(String input) {
    return input
        .replaceAll(r'\/', '/')
        .replaceAll(r'\u0026', '&')
        .replaceAll('&amp;', '&');
  }
}

