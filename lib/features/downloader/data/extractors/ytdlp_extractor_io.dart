import 'dart:convert';
import 'dart:io';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/url_validator.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Desktop/CLI universal video extractor backed by `yt-dlp`.
class YtDlpExtractor implements VideoExtractor {
  static String? _cachedBinary;

  @override
  String get name => 'yt-dlp';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) =>
      Platform.isLinux || Platform.isMacOS || Platform.isWindows;

  static Future<String?> findBinary() async {
    if (_cachedBinary != null && await File(_cachedBinary!).exists()) {
      return _cachedBinary;
    }

    final home = Platform.environment['HOME'] ?? '';
    final candidates = <String>[
      if (home.isNotEmpty) '$home/.local/bin/yt-dlp',
      '/usr/local/bin/yt-dlp',
      '/usr/bin/yt-dlp',
      'yt-dlp',
    ];

    for (final candidate in candidates) {
      try {
        final res = await Process.run(candidate, ['--version']);
        if (res.exitCode == 0) {
          _cachedBinary = candidate;
          return candidate;
        }
      } catch (_) {
        // Try next candidate
      }
    }
    return null;
  }

  static Future<bool> isAvailable() async => (await findBinary()) != null;

  @override
  Future<VideoInfo> extract(Uri uri) async {
    final binary = await findBinary();
    if (binary == null) {
      throw const ExtractionException(
        'yt-dlp tidak ditemukan di sistem. Install yt-dlp untuk dukungan penuh.',
      );
    }

    final result = await Process.run(
      binary,
      [
        '--dump-single-json',
        '--no-playlist',
        '--no-warnings',
        '--no-check-certificates',
        uri.toString(),
      ],
    ).timeout(const Duration(seconds: 40));

    if (result.exitCode != 0) {
      final errText = result.stderr.toString().trim();
      throw ExtractionException(
        errText.isNotEmpty
            ? errText.split('\n').last
            : 'yt-dlp gagal mengekstrak URL ini.',
      );
    }

    final rawJson = result.stdout.toString().trim();
    if (rawJson.isEmpty) {
      throw const ExtractionException('Output yt-dlp kosong.');
    }

    final decoded = json.decode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const ExtractionException('Format JSON yt-dlp tidak valid.');
    }

    return parseYtDlpJson(decoded, uri);
  }

  static VideoInfo parseYtDlpJson(Map<String, dynamic> data, Uri sourceUri) {
    final formats = <VideoFormat>[];
    final rawFormats = data['formats'] as List<dynamic>? ?? [];
    final seenUrls = <String>{};

    // Prefer muxed HTTP/HTTPS MP4 formats with both video & audio
    final sorted = rawFormats.whereType<Map<String, dynamic>>().toList()
      ..sort((a, b) {
        final aHeight = (a['height'] as num?)?.toInt() ?? 0;
        final bHeight = (b['height'] as num?)?.toInt() ?? 0;
        return bHeight.compareTo(aHeight);
      });

    for (final f in sorted) {
      final url = f['url']?.toString() ?? '';
      if (url.isEmpty || seenUrls.contains(url)) continue;

      final protocol = f['protocol']?.toString() ?? '';
      if (!protocol.startsWith('http')) continue;

      final vcodec = f['vcodec']?.toString() ?? 'none';
      final acodec = f['acodec']?.toString() ?? 'none';
      final ext = f['ext']?.toString() ?? 'mp4';
      final height = (f['height'] as num?)?.toInt();
      final abr = (f['abr'] as num?)?.round();
      final filesize = (f['filesize'] as num?)?.toInt() ??
          (f['filesize_approx'] as num?)?.toInt();

      final isAudioOnly = vcodec == 'none' && acodec != 'none';
      final hasAudio = acodec != 'none';

      // Skip storyboard/mhtml
      if (ext == 'mhtml' || (vcodec == 'none' && acodec == 'none')) continue;

      if (isAudioOnly) {
        if (formats.where((x) => x.isAudioOnly).length >= 2) continue;
        seenUrls.add(url);
        formats.add(VideoFormat(
          label: 'Audio Only (${abr ?? 128}kbps ${ext.toUpperCase()})',
          quality: '${abr ?? 128}kbps',
          ext: ext,
          url: url,
          fileSizeBytes: filesize,
          isAudioOnly: true,
          hasAudio: true,
        ));
      } else if (height != null && height > 0) {
        // Prioritize muxed streams first; allow top 6 video formats
        if (formats.where((x) => !x.isAudioOnly).length >= 6) continue;
        seenUrls.add(url);
        final suffix = hasAudio ? '' : ' (Video Only)';
        formats.add(VideoFormat(
          label: '${height}p ${ext.toUpperCase()}$suffix',
          quality: '${height}p',
          ext: ext,
          url: url,
          fileSizeBytes: filesize,
          hasAudio: hasAudio,
        ));
      }
    }

    // Fallback to top-level url if formats list yielded nothing
    if (formats.isEmpty && data['url'] != null) {
      final directUrl = data['url'].toString();
      final ext = data['ext']?.toString() ?? 'mp4';
      formats.add(VideoFormat(
        label: 'Best Quality (${ext.toUpperCase()})',
        quality: 'HD',
        ext: ext,
        url: directUrl,
      ));
    }

    if (formats.isEmpty) {
      throw const ExtractionException(
        'Tidak ada format unduhan yang kompatibel ditemukan.',
      );
    }

    // Move muxed formats ahead of video-only formats
    formats.sort((a, b) {
      if (a.isAudioOnly != b.isAudioOnly) return a.isAudioOnly ? 1 : -1;
      if (a.hasAudio != b.hasAudio) return a.hasAudio ? -1 : 1;
      return 0;
    });

    final detectedPlatform = UrlValidator.detectPlatform(sourceUri);
    final extractorName = data['extractor_key']?.toString();
    final platformLabel = detectedPlatform != VideoPlatform.other
        ? detectedPlatform.displayName
        : (extractorName ?? detectedPlatform.displayName);

    final durationSec = (data['duration'] as num?)?.round();
    final formattedDuration = Formatters.formatDurationSeconds(durationSec);

    return VideoInfo(
      id: data['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: (data['title'] as String?)?.trim().isNotEmpty == true
          ? (data['title'] as String).trim()
          : 'Video',
      author: (data['uploader'] ?? data['channel'])?.toString(),
      thumbnailUrl: data['thumbnail']?.toString(),
      duration: formattedDuration.isEmpty ? null : formattedDuration,
      platform: platformLabel,
      sourceUrl: sourceUri.toString(),
      formats: formats,
      extractorUsed: 'yt-dlp',
    );
  }
}

