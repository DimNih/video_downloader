import 'package:dio/dio.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/formatters.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts Dailymotion videos via Dailymotion Player Metadata API.
class DailymotionExtractor implements VideoExtractor {
  final Dio _dio;

  DailymotionExtractor({Dio? dio}) : _dio = dio ?? DioClient.create();

  @override
  String get name => 'Dailymotion';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.dailymotion;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    final videoId = _extractVideoId(uri);
    if (videoId == null) {
      throw const InvalidUrlException(
        'URL Dailymotion tidak valid. Contoh: https://www.dailymotion.com/video/x8...',
      );
    }

    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        'https://www.dailymotion.com/player/metadata/video/$videoId',
        options: Options(responseType: ResponseType.json),
      );

      final data = resp.data;
      if (data == null || data['error'] != null) {
        final msg = (data?['error'] is Map)
            ? data!['error']['message']?.toString()
            : 'Video Dailymotion tidak ditemukan.';
        throw ExtractionException(msg ?? 'Video Dailymotion tidak ditemukan.');
      }

      final qualities = data['qualities'] as Map<String, dynamic>? ?? {};
      final formats = <VideoFormat>[];

      for (final entry in qualities.entries) {
        if (entry.value is! List) continue;
        for (final item in (entry.value as List)) {
          if (item is! Map) continue;
          final url = item['url']?.toString() ?? '';
          final type = item['type']?.toString() ?? '';
          if (url.isEmpty) continue;
          final ext = type.contains('mp4') ? 'mp4' : 'm3u8';
          final quality = entry.key == 'auto' ? 'Auto' : '${entry.key}p';
          formats.add(VideoFormat(
            label: '$quality (${ext.toUpperCase()})',
            quality: quality,
            ext: ext,
            url: url,
          ));
        }
      }

      if (formats.isEmpty) {
        throw const ExtractionException(
          'Tidak ada stream yang tersedia untuk video Dailymotion ini.',
        );
      }

      final posters = data['posters'] as Map<String, dynamic>?;
      final thumb = (posters?['720'] ??
              posters?['480'] ??
              posters?['240'] ??
              posters?.values.firstOrNull)
          ?.toString();

      final owner = data['owner'] as Map<String, dynamic>?;
      final durationSec = data['duration'] is int ? data['duration'] as int : null;
      final formattedDuration = Formatters.formatDurationSeconds(durationSec);

      return VideoInfo(
        id: data['id']?.toString() ?? videoId,
        title: (data['title'] as String?)?.trim().isNotEmpty == true
            ? (data['title'] as String).trim()
            : 'Dailymotion Video',
        author: owner?['screenname']?.toString(),
        thumbnailUrl: thumb,
        duration: formattedDuration.isEmpty ? null : formattedDuration,
        platform: VideoPlatform.dailymotion.displayName,
        sourceUrl: uri.toString(),
        formats: formats,
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Gagal menghubungi layanan Dailymotion.', e);
    } catch (e) {
      throw ExtractionException(
        'Gagal mengekstrak video Dailymotion: $e',
        cause: e,
      );
    }
  }

  String? _extractVideoId(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    if (uri.host.contains('dai.ly')) {
      return segments.first;
    }
    final videoIdx = segments.indexOf('video');
    if (videoIdx != -1 && videoIdx + 1 < segments.length) {
      return segments[videoIdx + 1].split('_').first;
    }
    return null;
  }
}

