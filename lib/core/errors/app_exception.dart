sealed class AppException implements Exception {
  final String message;
  final String code;
  final Object? cause;

  const AppException(this.message, {required this.code, this.cause});

  @override
  String toString() => message;
}

class InvalidUrlException extends AppException {
  const InvalidUrlException([
    super.message = 'URL tidak valid. Pastikan format link diawali https://.',
  ]) : super(code: 'invalid_url');
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Gagal terhubung ke server. Periksa koneksi internet kamu.',
    Object? cause,
  ]) : super(code: 'network_error', cause: cause);
}

class ExtractionException extends AppException {
  const ExtractionException(
    super.message, {
    super.code = 'extraction_failed',
    super.cause,
  });
}

class DownloadException extends AppException {
  const DownloadException(
    super.message, {
    super.code = 'download_failed',
    super.cause,
  });
}

