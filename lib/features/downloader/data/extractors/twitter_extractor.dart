import 'package:dio/dio.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/formatters.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts X / Twitter videos via FxTwitter API (with VxTwitter fallback).
class TwitterExtractor implements VideoExtractor {
  final Dio _dio;

  TwitterExtractor({Dio? dio}) : _dio = dio ?? DioClient.create();

  @override
  String get name => 'FxTwitter';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.twitter;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    final tweetPath = _extractTweetPath(uri);
    if (tweetPath == null) {
      throw const InvalidUrlException(
        'URL X/Twitter harus mengarah ke status video (contoh: https://x.com/user/status/123).',
      );
    }

    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        'https://api.fxtwitter.com$tweetPath',
        options: Options(responseType: ResponseType.json),
      );

      final body = resp.data;
      if (body == null || body['code'] != 200 || body['tweet'] is! Map) {
        throw ExtractionException(
          body?['message']?.toString() ?? 'Tweet tidak ditemukan atau privat.',
        );
      }

      final tweet = Map<String, dynamic>.from(body['tweet'] as Map);
      final media = tweet['media'];
      final videos = media is Map ? (media['videos'] as List<dynamic>? ?? []) : [];

      if (videos.isEmpty) {
        throw const ExtractionException('Tweet ini tidak mengandung video.');
      }

      final firstVideo = Map<String, dynamic>.from(videos.first as Map);
      final formats = <VideoFormat>[];

      final rawFormats = firstVideo['formats'] as List<dynamic>? ?? [];
      for (final item in rawFormats) {
        if (item is! Map) continue;
        final url = item['url']?.toString() ?? '';
        final container = item['container']?.toString() ?? 'mp4';
        if (url.isEmpty || container == 'm3u8') continue;
        final bitrate = item['bitrate'] is int ? item['bitrate'] as int : 0;
        final qualityLabel = _qualityFromBitrate(bitrate);
        formats.add(VideoFormat(
          label: '$qualityLabel (${container.toUpperCase()})',
          quality: qualityLabel,
          ext: container,
          url: url,
        ));
      }

      // Ensure main direct video url is present
      final mainUrl = firstVideo['url']?.toString() ?? '';
      if (formats.isEmpty && mainUrl.isNotEmpty) {
        formats.add(VideoFormat(
          label: 'Best Quality (MP4)',
          quality: 'HD',
          ext: 'mp4',
          url: mainUrl,
        ));
      }

      // Sort highest bitrate/quality first (reversed since fxtwitter orders low->high)
      final sortedFormats = formats.reversed.toList();

      final authorMap = tweet['author'];
      final authorName = authorMap is Map
          ? (authorMap['name'] ?? authorMap['screen_name'])?.toString()
          : null;

      final durationVal = firstVideo['duration'];
      final durationSec = durationVal is num ? durationVal.round() : null;
      final formattedDuration = Formatters.formatDurationSeconds(durationSec);

      final text = (tweet['text'] as String?)?.trim() ?? '';
      final title = text.isNotEmpty
          ? text.split('\n').first
          : 'X Video (${tweet['id'] ?? ''})';

      return VideoInfo(
        id: tweet['id']?.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        author: authorName,
        thumbnailUrl: firstVideo['thumbnail_url'] as String?,
        duration: formattedDuration.isEmpty ? null : formattedDuration,
        platform: VideoPlatform.twitter.displayName,
        sourceUrl: uri.toString(),
        formats: sortedFormats,
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Gagal menghubungi layanan X/Twitter.', e);
    } catch (e) {
      throw ExtractionException('Gagal mengekstrak video X/Twitter: $e', cause: e);
    }
  }

  String? _extractTweetPath(Uri uri) {
    final segments = uri.pathSegments;
    final statusIdx = segments.indexOf('status');
    if (statusIdx != -1 && statusIdx + 1 < segments.length) {
      final user = statusIdx > 0 ? segments[statusIdx - 1] : 'i';
      final id = segments[statusIdx + 1].split('?').first;
      if (RegExp(r'^\d+$').hasMatch(id)) {
        return '/$user/status/$id';
      }
    }
    return null;
  }

  String _qualityFromBitrate(int bitrate) {
    if (bitrate >= 2000000) return '1080p';
    if (bitrate >= 800000) return '720p';
    if (bitrate >= 400000) return '480p';
    if (bitrate > 0) return '360p';
    return 'HD';
  }
}

