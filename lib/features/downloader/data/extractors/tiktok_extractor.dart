import 'package:dio/dio.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/formatters.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts TikTok videos (HD, No-Watermark, Watermark, and MP3 Audio)
/// using the TikWM public JSON API.
class TikTokExtractor implements VideoExtractor {
  static const String _apiEndpoint = 'https://www.tikwm.com/api/';
  final Dio _dio;

  TikTokExtractor({Dio? dio}) : _dio = dio ?? DioClient.create();

  @override
  String get name => 'TikWM';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.tiktok;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        _apiEndpoint,
        queryParameters: {
          'url': uri.toString(),
          'hd': 1,
        },
        options: Options(responseType: ResponseType.json),
      );

      final body = resp.data;
      if (body == null || body['code'] != 0 || body['data'] is! Map) {
        final msg = body?['msg']?.toString() ?? 'Gagal mengambil data TikTok.';
        throw ExtractionException(msg);
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final formats = <VideoFormat>[];

      final hdPlay = data['hdplay'] as String?;
      final play = data['play'] as String?;
      final wmPlay = data['wmplay'] as String?;
      final music = data['music'] as String?;

      if (hdPlay != null && hdPlay.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'HD No Watermark (MP4)',
          quality: '1080p',
          ext: 'mp4',
          url: _resolveUrl(hdPlay),
          fileSizeBytes: _toInt(data['hd_size']),
        ));
      }

      if (play != null && play.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'No Watermark (MP4)',
          quality: '720p',
          ext: 'mp4',
          url: _resolveUrl(play),
          fileSizeBytes: _toInt(data['size']),
        ));
      }

      if (wmPlay != null && wmPlay.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'Watermark (MP4)',
          quality: '540p',
          ext: 'mp4',
          url: _resolveUrl(wmPlay),
          fileSizeBytes: _toInt(data['wm_size']),
        ));
      }

      if (music != null && music.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'Audio Only (MP3)',
          quality: 'Audio',
          ext: 'mp3',
          url: _resolveUrl(music),
          isAudioOnly: true,
        ));
      }

      if (formats.isEmpty) {
        throw const ExtractionException(
          'Tidak ada format video yang tersedia untuk link TikTok ini.',
        );
      }

      final authorMap = data['author'];
      final authorName = authorMap is Map
          ? (authorMap['nickname'] ?? authorMap['unique_id'])?.toString()
          : null;

      final durationSec = _toInt(data['duration']);
      final formattedDuration = Formatters.formatDurationSeconds(durationSec);

      final cover = data['cover'] as String? ?? data['origin_cover'] as String?;

      return VideoInfo(
        id: data['id']?.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: (data['title'] as String?)?.trim().isNotEmpty == true
            ? (data['title'] as String).trim()
            : 'TikTok Video',
        author: authorName,
        thumbnailUrl: cover != null ? _resolveUrl(cover) : null,
        duration: formattedDuration.isEmpty ? null : formattedDuration,
        platform: VideoPlatform.tiktok.displayName,
        sourceUrl: uri.toString(),
        formats: formats,
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Gagal menghubungi layanan TikTok.', e);
    } catch (e) {
      throw ExtractionException('Gagal mengekstrak video TikTok: $e', cause: e);
    }
  }

  String _resolveUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('/')) return 'https://www.tikwm.com$url';
    return 'https://www.tikwm.com/$url';
  }

  int? _toInt(dynamic val) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '');
  }
}

