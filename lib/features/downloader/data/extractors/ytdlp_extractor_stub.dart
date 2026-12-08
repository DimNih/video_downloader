import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

class YtDlpExtractor implements VideoExtractor {
  @override
  String get name => 'yt-dlp (Unavailable on Web)';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) => false;

  @override
  Future<VideoInfo> extract(Uri uri) {
    throw const ExtractionException('yt-dlp tidak tersedia di platform Web.');
  }

  static Future<bool> isAvailable() async => false;
}

