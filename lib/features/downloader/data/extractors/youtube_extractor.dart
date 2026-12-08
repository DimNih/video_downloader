import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Extracts YouTube video & audio streams natively in Dart via `youtube_explode_dart`.
class YouTubeExtractor implements VideoExtractor {
  final YoutubeExplode Function() _clientFactory;

  YouTubeExtractor({YoutubeExplode Function()? clientFactory})
      : _clientFactory = clientFactory ?? YoutubeExplode.new;

  @override
  String get name => 'YouTubeExplode';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      platform == VideoPlatform.youtube;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    final yt = _clientFactory();
    try {
      final video = await yt.videos.get(uri.toString());
      final manifest = await yt.videos.streams.getManifest(video.id);

      final formats = <VideoFormat>[];

      // 1. Muxed streams (video + audio together, ideal for direct download)
      final muxed = manifest.muxed.toList()
        ..sort((a, b) => b.videoResolution.height.compareTo(a.videoResolution.height));

      for (final stream in muxed) {
        final height = stream.videoResolution.height;
        final ext = stream.container.name;
        formats.add(VideoFormat(
          label: '${height}p ${ext.toUpperCase()}',
          quality: '${height}p',
          ext: ext,
          url: stream.url.toString(),
          fileSizeBytes: stream.size.totalBytes,
          hasAudio: true,
        ));
      }

      // 2. High-res video-only streams (1080p/1440p/4K MP4) if not already in muxed
      final videoOnly = manifest.videoOnly
          .where((s) => s.container == StreamContainer.mp4)
          .toList()
        ..sort((a, b) => b.videoResolution.height.compareTo(a.videoResolution.height));

      final seenHeights = formats.map((f) => f.quality).toSet();
      for (final stream in videoOnly) {
        final q = '${stream.videoResolution.height}p';
        if (seenHeights.contains(q)) continue;
        seenHeights.add(q);
        formats.add(VideoFormat(
          label: '$q MP4 (Video Only)',
          quality: q,
          ext: 'mp4',
          url: stream.url.toString(),
          fileSizeBytes: stream.size.totalBytes,
          hasAudio: false,
        ));
      }

      // 3. Audio-only streams (highest bitrate first)
      final audioOnly = manifest.audioOnly.toList()
        ..sort((a, b) => b.bitrate.bitsPerSecond.compareTo(a.bitrate.bitsPerSecond));

      if (audioOnly.isNotEmpty) {
        final bestAudio = audioOnly.first;
        final ext = bestAudio.container.name;
        final kbps = (bestAudio.bitrate.bitsPerSecond / 1000).round();
        formats.add(VideoFormat(
          label: 'Audio Only (${kbps}kbps ${ext.toUpperCase()})',
          quality: '${kbps}kbps',
          ext: ext,
          url: bestAudio.url.toString(),
          fileSizeBytes: bestAudio.size.totalBytes,
          isAudioOnly: true,
          hasAudio: true,
        ));
      }

      if (formats.isEmpty) {
        throw const ExtractionException(
          'Tidak ada stream yang tersedia untuk video YouTube ini.',
        );
      }

      final durationText = Formatters.formatDuration(video.duration);

      return VideoInfo(
        id: video.id.value,
        title: video.title,
        author: video.author,
        thumbnailUrl: video.thumbnails.highResUrl,
        duration: durationText.isEmpty ? null : durationText,
        platform: VideoPlatform.youtube.displayName,
        sourceUrl: uri.toString(),
        formats: formats,
        extractorUsed: name,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ExtractionException('Gagal mengekstrak video YouTube: $e', cause: e);
    } finally {
      yt.close();
    }
  }
}

