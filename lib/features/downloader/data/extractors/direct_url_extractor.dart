import '../../../../core/constants/app_platforms.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Handles direct media file URLs (.mp4, .webm, .mov, .mp3, .m4a).
class DirectUrlExtractor implements VideoExtractor {
  static const _extensions = ['mp4', 'webm', 'mov', 'mkv', 'mp3', 'm4a'];

  @override
  String get name => 'DirectMedia';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) {
    final path = uri.path.toLowerCase();
    return _extensions.any((ext) => path.endsWith('.$ext'));
  }

  @override
  Future<VideoInfo> extract(Uri uri) async {
    final fileName = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : 'direct_media.mp4';
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'mp4';
    final isAudio = ext == 'mp3' || ext == 'm4a';

    return VideoInfo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: fileName,
      platform: 'Direct URL',
      sourceUrl: uri.toString(),
      formats: [
        VideoFormat(
          label: isAudio
              ? 'Direct Audio (${ext.toUpperCase()})'
              : 'Direct Video (${ext.toUpperCase()})',
          quality: isAudio ? 'Audio' : 'Original',
          ext: ext,
          url: uri.toString(),
          isAudioOnly: isAudio,
        ),
      ],
      extractorUsed: name,
    );
  }
}

