class HistoryEntry {
  final String id;
  final String title;
  final String url;
  final String platform;
  final String format;
  final String? thumbnailUrl;
  final String? savedPath;
  final DateTime timestamp;

  const HistoryEntry({
    required this.id,
    required this.title,
    required this.url,
    required this.platform,
    required this.format,
    this.thumbnailUrl,
    this.savedPath,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'platform': platform,
        'format': format,
        'thumbnail': thumbnailUrl,
        'savedPath': savedPath,
        'timestamp': timestamp.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final tsRaw = json['timestamp'] as String?;
    return HistoryEntry(
      id: json['id']?.toString() ??
          tsRaw ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? 'Video',
      url: json['url'] as String? ?? '',
      platform: json['platform'] as String? ?? 'Lainnya',
      format: json['format'] as String? ?? 'MP4',
      thumbnailUrl: json['thumbnail'] as String?,
      savedPath: json['savedPath'] as String?,
      timestamp: tsRaw != null
          ? (DateTime.tryParse(tsRaw) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

