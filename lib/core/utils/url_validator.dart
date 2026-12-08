import '../constants/app_platforms.dart';
import '../errors/app_exception.dart';

abstract class UrlValidator {
  /// Normalizes and validates a user-entered video URL.
  /// Throws [InvalidUrlException] if empty or malformed.
  static Uri normalizeAndValidate(String rawUrl) {
    var trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      throw const InvalidUrlException('URL tidak boleh kosong.');
    }

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty || !uri.host.contains('.')) {
      throw const InvalidUrlException(
        'Format URL tidak valid. Contoh: https://www.tiktok.com/...',
      );
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw const InvalidUrlException('Hanya protokol HTTP/HTTPS yang didukung.');
    }

    return uri;
  }

  /// Detects the platform from a normalized [Uri].
  static VideoPlatform detectPlatform(Uri uri) {
    final host = uri.host.toLowerCase();

    for (final meta in AppPlatforms.supported) {
      for (final domain in meta.domains) {
        if (host == domain || host.endsWith('.$domain')) {
          return meta.platform;
        }
      }
    }

    return VideoPlatform.other;
  }
}

