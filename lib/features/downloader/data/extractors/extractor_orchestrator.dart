import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/url_validator.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';
import 'dailymotion_extractor.dart';
import 'direct_url_extractor.dart';
import 'facebook_extractor.dart';
import 'instagram_extractor.dart';
import 'remote_backend_extractor.dart';
import 'tiktok_extractor.dart';
import 'twitter_extractor.dart';
import 'youtube_extractor.dart';
import 'ytdlp_extractor.dart';

/// Coordinates URL validation, platform detection, primary extraction,
/// and automatic fallback across multiple downloader engines.
class ExtractorOrchestrator {
  final List<VideoExtractor> _extractors;
  final YtDlpExtractor? _ytDlp;
  final RemoteBackendExtractor? _remoteBackend;

  ExtractorOrchestrator({
    List<VideoExtractor>? extractors,
    YtDlpExtractor? ytDlp,
    RemoteBackendExtractor? remoteBackend,
  })  : _extractors = extractors ??
            [
              DirectUrlExtractor(),
              YouTubeExtractor(),
              TikTokExtractor(),
              TwitterExtractor(),
              DailymotionExtractor(),
              InstagramExtractor(),
              FacebookExtractor(),
            ],
        _ytDlp = ytDlp ?? YtDlpExtractor(),
        _remoteBackend = remoteBackend ?? RemoteBackendExtractor();

  Future<VideoInfo> fetchVideoInfo(String rawUrl) async {
    final uri = UrlValidator.normalizeAndValidate(rawUrl);
    final platform = UrlValidator.detectPlatform(uri);

    final candidates = <VideoExtractor>[
      ..._extractors.where((e) => e.canHandle(uri, platform)),
    ];

    if (_ytDlp != null && _ytDlp.canHandle(uri, platform)) {
      // On desktop, Instagram & Facebook are much more reliable with yt-dlp first
      if (platform == VideoPlatform.instagram ||
          platform == VideoPlatform.facebook ||
          platform == VideoPlatform.other) {
        candidates.insert(0, _ytDlp);
      } else {
        candidates.add(_ytDlp);
      }
    } else if (_remoteBackend != null && _remoteBackend.canHandle(uri, platform)) {
      // On Web, RemoteBackend handles all platforms first to avoid browser CORS
      // On mobile, use RemoteBackend first for IG/FB/Other and fallback for others
      if (kIsWeb ||
          platform == VideoPlatform.instagram ||
          platform == VideoPlatform.facebook ||
          platform == VideoPlatform.other) {
        candidates.insert(0, _remoteBackend);
      } else {
        candidates.add(_remoteBackend);
      }
    }

    if (candidates.isEmpty) {
      throw const ExtractionException(
        'Platform belum didukung di perangkat ini. Coba link YouTube, TikTok, X, atau Dailymotion.',
      );
    }

    Object? lastError;
    for (final extractor in candidates) {
      try {
        final info = await extractor.extract(uri);
        if (info.formats.isNotEmpty) {
          return info;
        }
      } catch (e) {
        lastError = e;
      }
    }

    if (lastError is AppException) {
      throw lastError;
    }

    throw ExtractionException(
      lastError?.toString() ?? 'Gagal mengambil informasi video.',
      cause: lastError,
    );
  }
}

