import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../history/data/models/history_entry.dart';
import '../../../history/presentation/controllers/history_controller.dart';
import '../../data/extractors/extractor_orchestrator.dart';
import '../../data/models/video_model.dart';
import '../../data/services/download_service.dart';

enum DownloadMode { auto, video, audio }

class DownloaderState {
  final DownloadStatus status;
  final DownloadMode mode;
  final VideoInfo? videoInfo;
  final VideoFormat? selectedFormat;
  final double progress;
  final int receivedBytes;
  final int totalBytes;
  final String? savedPath;
  final String? errorMessage;

  const DownloaderState({
    this.status = DownloadStatus.idle,
    this.mode = DownloadMode.auto,
    this.videoInfo,
    this.selectedFormat,
    this.progress = 0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.savedPath,
    this.errorMessage,
  });

  DownloaderState copyWith({
    DownloadStatus? status,
    DownloadMode? mode,
    VideoInfo? videoInfo,
    bool clearVideoInfo = false,
    VideoFormat? selectedFormat,
    bool clearSelectedFormat = false,
    double? progress,
    int? receivedBytes,
    int? totalBytes,
    String? savedPath,
    bool clearSavedPath = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DownloaderState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      videoInfo: clearVideoInfo ? null : (videoInfo ?? this.videoInfo),
      selectedFormat:
          clearSelectedFormat ? null : (selectedFormat ?? this.selectedFormat),
      progress: progress ?? this.progress,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      savedPath: clearSavedPath ? null : (savedPath ?? this.savedPath),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final brandThemeProvider =
    StateProvider<AppBrandTheme>((_) => AppBrandTheme.cobalt);

final themeModeProvider = Provider<ThemeMode>((ref) {
  final brand = ref.watch(brandThemeProvider);
  return brand.isDark ? ThemeMode.dark : ThemeMode.light;
});

final extractorOrchestratorProvider = Provider<ExtractorOrchestrator>(
  (_) => ExtractorOrchestrator(),
);

final downloadServiceProvider = Provider<DownloadService>(
  (_) => DownloadService(),
);

final downloaderProvider =
    StateNotifierProvider<DownloaderNotifier, DownloaderState>(
  (ref) => DownloaderNotifier(
    ref.read(extractorOrchestratorProvider),
    ref.read(downloadServiceProvider),
    ref,
  ),
);

class DownloaderNotifier extends StateNotifier<DownloaderState> {
  final ExtractorOrchestrator _orchestrator;
  final DownloadService _downloadService;
  final Ref _ref;
  CancelToken? _cancelToken;

  DownloaderNotifier(this._orchestrator, this._downloadService, this._ref)
      : super(const DownloaderState());

  void setMode(DownloadMode mode) {
    final info = state.videoInfo;
    VideoFormat? nextFormat = state.selectedFormat;
    if (info != null && info.formats.isNotEmpty) {
      nextFormat = _pickDefaultFormat(info.formats, mode);
    }
    state = state.copyWith(mode: mode, selectedFormat: nextFormat);
  }

  Future<void> fetchInfo(String url) async {
    if (url.trim().isEmpty) return;

    state = state.copyWith(
      status: DownloadStatus.fetching,
      clearVideoInfo: true,
      clearSelectedFormat: true,
      clearSavedPath: true,
      clearError: true,
      progress: 0,
      receivedBytes: 0,
      totalBytes: 0,
    );

    try {
      final info = await _orchestrator.fetchVideoInfo(url);
      final preferred = _pickDefaultFormat(info.formats, state.mode);
      state = state.copyWith(
        status: DownloadStatus.ready,
        videoInfo: info,
        selectedFormat: preferred,
      );
    } catch (e) {
      state = state.copyWith(
        status: DownloadStatus.error,
        errorMessage: _friendlyError(e),
      );
    }
  }

  VideoFormat _pickDefaultFormat(List<VideoFormat> formats, DownloadMode mode) {
    if (mode == DownloadMode.audio) {
      return formats.firstWhere(
        (f) => f.isAudioOnly,
        orElse: () => formats.first,
      );
    }
    if (mode == DownloadMode.video) {
      return formats.firstWhere(
        (f) => !f.isAudioOnly && f.hasAudio,
        orElse: () => formats.first,
      );
    }
    return formats.first;
  }

  void selectFormat(VideoFormat format) {
    state = state.copyWith(selectedFormat: format);
  }

  Future<void> startDownload({bool openExternally = false}) async {
    final info = state.videoInfo;
    final format = state.selectedFormat;
    if (info == null || format == null) return;

    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    try {
      state = state.copyWith(
        status: DownloadStatus.downloading,
        progress: 0,
        receivedBytes: 0,
        totalBytes: format.fileSizeBytes ?? 0,
        clearSavedPath: true,
        clearError: true,
      );

      String? savedPath;
      if (openExternally) {
        await _downloadService.openInBrowser(format);
      } else {
        savedPath = await _downloadService.downloadToDevice(
          info: info,
          format: format,
          cancelToken: _cancelToken,
          onProgress: (received, total) {
            final effectiveTotal = total > 0 ? total : (format.fileSizeBytes ?? 0);
            final fraction = effectiveTotal > 0
                ? (received / effectiveTotal).clamp(0.0, 1.0)
                : 0.0;
            state = state.copyWith(
              progress: fraction,
              receivedBytes: received,
              totalBytes: effectiveTotal,
            );
          },
        );
      }

      await _ref.read(historyRepositoryProvider).add(
            HistoryEntry(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: info.title,
              url: info.sourceUrl,
              platform: info.platform ?? 'Lainnya',
              format: format.label,
              thumbnailUrl: info.thumbnailUrl,
              savedPath: savedPath,
              timestamp: DateTime.now(),
            ),
          );
      _ref.invalidate(historyListProvider);

      state = state.copyWith(
        status: DownloadStatus.done,
        progress: 1.0,
        savedPath: savedPath,
      );
    } catch (e) {
      state = state.copyWith(
        status: DownloadStatus.error,
        errorMessage: _friendlyError(e),
      );
    }
  }

  void cancelDownload() {
    _cancelToken?.cancel('Dibatalkan pengguna');
    state = state.copyWith(
      status: state.videoInfo != null ? DownloadStatus.ready : DownloadStatus.idle,
      progress: 0,
      receivedBytes: 0,
    );
  }

  void reset() {
    _cancelToken?.cancel();
    state = DownloaderState(mode: state.mode);
  }

  String _friendlyError(Object e) {
    if (e is AppException) return e.message;
    final msg = e.toString().toLowerCase();
    if (msg.contains('timeout')) {
      return 'Koneksi timeout. Periksa internet dan coba lagi.';
    }
    if (msg.contains('socketexception') || msg.contains('host lookup')) {
      return 'Tidak ada koneksi internet atau DNS gagal.';
    }
    return 'Gagal memproses video: ${e.toString().replaceAll('Exception: ', '')}';
  }
}

