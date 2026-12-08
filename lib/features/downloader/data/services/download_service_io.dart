import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/formatters.dart';
import '../models/video_model.dart';

class DownloadService {
  final Dio _dio;

  DownloadService({Dio? dio}) : _dio = dio ?? DioClient.create();

  /// Downloads [format] directly to the user's Downloads folder (or app documents fallback)
  /// with real-time progress callbacks and cancellation support.
  Future<String> downloadToDevice({
    required VideoInfo info,
    required VideoFormat format,
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
  }) async {
    try {
      final dir = await _resolveDownloadDir();
      final baseName = Formatters.sanitizeFileName(info.title);
      final qualityTag = format.quality.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
      final ext = format.ext.isEmpty ? 'mp4' : format.ext;
      final fileName = '${baseName}_$qualityTag.$ext';
      final savePath = '${dir.path}${Platform.pathSeparator}$fileName';

      await _dio.download(
        format.url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onProgress,
        options: Options(
          headers: format.headers,
          receiveTimeout: const Duration(minutes: 10),
        ),
      );

      final file = File(savePath);
      if (!await file.exists() || await file.length() == 0) {
        throw const DownloadException('File hasil unduhan kosong atau gagal disimpan.');
      }

      return savePath;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        throw const DownloadException('Unduhan dibatalkan.');
      }
      throw DownloadException('Gagal mengunduh file: ${e.message}', cause: e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw DownloadException('Gagal menyimpan video: $e', cause: e);
    }
  }

  Future<Directory> _resolveDownloadDir() async {
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {}
    dir ??= await getApplicationDocumentsDirectory();

    final target = Directory('${dir.path}${Platform.pathSeparator}VidDrop');
    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    return target;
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

