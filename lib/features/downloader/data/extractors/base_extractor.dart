import '../../../../core/constants/app_platforms.dart';
import '../models/video_model.dart';

abstract interface class VideoExtractor {
  String get name;

  bool canHandle(Uri uri, VideoPlatform platform);

  Future<VideoInfo> extract(Uri uri);
}

