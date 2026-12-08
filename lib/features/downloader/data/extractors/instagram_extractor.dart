import 'package:dio/dio.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts public Instagram Reels/Posts via embed/meta parsing.
/// On Desktop, [YtDlpExtractor] is also used as a primary/fallback engine.
class InstagramExtractor implements VideoExtractor {
  final Dio _dio;

  InstagramExtractor({Dio? dio}) : _dio = dio ?? DioClient.create();

  @override
  String get name => 'InstagramMeta';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.instagram;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    try {
      final cleanUri = _normalizeInstagramEmbed(uri);
      final resp = await _dio.get<String>(
        cleanUri.toString(),
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'Accept':
                'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          },
        ),
      );

      final html = resp.data ?? '';
      if (html.isEmpty) {
        throw const ExtractionException('Respons halaman Instagram kosong.');
      }

      final videoUrl = _extractVideoUrl(html);
      if (videoUrl == null || videoUrl.isEmpty) {
        throw const ExtractionException(
          'Video Instagram tidak ditemukan (mungkin akun privat atau membutuhkan login).',
        );
      }

      final title = _extractMeta(html, 'og:title') ?? 'Instagram Reel';
      final thumb = _extractMeta(html, 'og:image');

      return VideoInfo(
        id: uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _decodeHtmlEntities(title),
        thumbnailUrl: thumb != null ? _decodeHtmlEntities(thumb) : null,
        platform: VideoPlatform.instagram.displayName,
        sourceUrl: uri.toString(),
        formats: [
          VideoFormat(
            label: 'HD Video (MP4)',
            quality: 'HD',
            ext: 'mp4',
            url: _decodeHtmlEntities(videoUrl),
          ),
        ],
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Gagal menghubungi Instagram.', e);
    } catch (e) {
      throw ExtractionException(
        'Gagal mengekstrak video Instagram: $e',
        cause: e,
      );
    }
  }

  Uri _normalizeInstagramEmbed(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2 &&
        (segments[0] == 'reel' || segments[0] == 'p' || segments[0] == 'tv')) {
      return Uri.https('www.instagram.com', '/${segments[0]}/${segments[1]}/embed/captioned/');
    }
    return uri;
  }

  String? _extractVideoUrl(String html) {
    final ogVideo = _extractMeta(html, 'og:video') ??
        _extractMeta(html, 'og:video:secure_url');
    if (ogVideo != null && ogVideo.isNotEmpty) return ogVideo;

    final jsonVideoMatch =
        RegExp(r'"video_url"\s*:\s*"([^"]+)"').firstMatch(html);
    if (jsonVideoMatch != null) {
      return jsonVideoMatch.group(1)!.replaceAll(r'\u0026', '&').replaceAll(r'\/', '/');
    }
    return null;
  }

  String? _extractMeta(String html, String property) {
    final p1 = RegExp(
      '<meta[^>]+property=["\']${RegExp.escape(property)}["\'][^>]+content=["\']([^"\']+)["\']',
      caseSensitive: false,
    ).firstMatch(html);
    if (p1 != null) return p1.group(1);

    final p2 = RegExp(
      '<meta[^>]+content=["\']([^"\']+)["\'][^>]+property=["\']${RegExp.escape(property)}["\']',
      caseSensitive: false,
    ).firstMatch(html);
    return p2?.group(1);
  }

  String _decodeHtmlEntities(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}

