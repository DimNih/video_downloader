enum DownloadStatus { idle, fetching, ready, downloading, done, error }

class VideoFormat {
  final String label;
  final String quality;
  final String ext;
  final String url;
  final int? fileSizeBytes;
  final bool isAudioOnly;
  final bool hasAudio;
  final Map<String, String>? headers;

  const VideoFormat({
    required this.label,
    required this.quality,
    required this.ext,
    required this.url,
    this.fileSizeBytes,
    this.isAudioOnly = false,
    this.hasAudio = true,
    this.headers,
  });

  int? get fileSizeMb =>
      fileSizeBytes == null ? null : (fileSizeBytes! / (1024 * 1024)).round();

  factory VideoFormat.fromJson(Map<String, dynamic> json) {
    final quality = json['quality']?.toString() ?? '';
    final ext = json['ext'] as String? ?? 'mp4';
    final sizeBytes = json['filesize'] is int
        ? json['filesize'] as int
        : int.tryParse(json['filesize']?.toString() ?? '');
    return VideoFormat(
      label: json['label'] as String? ??
          (quality.isNotEmpty ? '${quality}p ${ext.toUpperCase()}' : ext.toUpperCase()),
      quality: quality,
      ext: ext,
      url: json['url'] as String? ?? '',
      fileSizeBytes: sizeBytes,
      isAudioOnly: json['isAudioOnly'] as bool? ?? false,
      hasAudio: json['hasAudio'] as bool? ?? true,
    );
  }
}

class VideoInfo {
  final String id;
  final String title;
  final String? author;
  final String? thumbnailUrl;
  final String? duration;
  final String? platform;
  final String sourceUrl;
  final List<VideoFormat> formats;
  final String? extractorUsed;

  const VideoInfo({
    required this.id,
    required this.title,
    this.author,
    this.thumbnailUrl,
    this.duration,
    this.platform,
    required this.sourceUrl,
    required this.formats,
    this.extractorUsed,
  });
}

class DownloadItem {
  final String id;
  final VideoInfo info;
  final VideoFormat format;
  DownloadStatus status;
  double progress;
  int receivedBytes;
  int totalBytes;
  String? errorMessage;
  String? savedPath;

  DownloadItem({
    required this.id,
    required this.info,
    required this.format,
    this.status = DownloadStatus.idle,
    this.progress = 0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.errorMessage,
    this.savedPath,
  });
}

