import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../extractors/remote_backend_extractor.dart';
import '../models/video_model.dart';

class DownloadService {
  DownloadService({Dio? dio});

  Future<String> downloadToDevice({
    required VideoInfo info,
    required VideoFormat format,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    final baseName = Formatters.sanitizeFileName(info.title);
    final qualityTag = format.quality.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final ext = format.ext.isEmpty ? 'mp4' : format.ext;
    final fileName = '${baseName}_$qualityTag.$ext';

    final downloadUrl = AppConfig.backendBaseUrl.isNotEmpty
        ? RemoteBackendExtractor.buildSignedDownloadUrl(
            mediaUrl: format.url,
            fileName: fileName,
          )
        : format.url;

    final uri = Uri.parse(downloadUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      throw const DownloadException(
        'Tidak dapat memulai unduhan di browser.',
      );
    }
    return fileName;
  }

  Future<void> openInBrowser(VideoFormat format) async {
    final uri = Uri.parse(format.url);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      throw const DownloadException(
        'Tidak dapat membuka tautan unduhan di browser.',
      );
    }
  }
}
