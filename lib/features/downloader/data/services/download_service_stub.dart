import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/video_model.dart';

class DownloadService {
  DownloadService({Dio? dio});

  Future<String> downloadToDevice({
    required VideoInfo info,
    required VideoFormat format,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    await openInBrowser(format);
    return format.url;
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

