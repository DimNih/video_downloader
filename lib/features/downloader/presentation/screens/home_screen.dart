import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../data/models/video_model.dart';
import '../controllers/downloader_controller.dart';
import '../widgets/platform_chips.dart';
import '../widgets/url_input_card.dart';
import '../widgets/video_result_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    ref.read(downloaderProvider.notifier).fetchInfo(url);
    FocusScope.of(context).unfocus();
  }

  void _reset() {
    ref.read(downloaderProvider.notifier).reset();
    _urlController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(downloaderProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final isFetching = state.status == DownloadStatus.fetching;
    final isReady = state.status == DownloadStatus.ready;
    final isError = state.status == DownloadStatus.error;
    final isDone = state.status == DownloadStatus.done;
    final isDownloading = state.status == DownloadStatus.downloading;

    return Scaffold(
      backgroundColor: context.canvasColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentOrange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'VidDrop Studio',
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Unduh Video\nTanpa Ribet.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: context.inkColor,
                                  height: 1.12,
                                  letterSpacing: -0.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            if (isReady || isError || isDone)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: IconButton.outlined(
                                  tooltip: 'Reset',
                                  onPressed: _reset,
                                  style: IconButton.styleFrom(
                                    side: BorderSide(color: context.hairlineColor),
                                  ),
                                  icon: Icon(
                                    Icons.refresh_rounded,
                                    color: context.inkSubtleColor,
                                    size: 19,
                                  ),
                                ),
                              ),
                            IconButton.outlined(
                              tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
                              onPressed: () {
                                ref.read(themeModeProvider.notifier).state =
                                    isDark ? ThemeMode.light : ThemeMode.dark;
                              },
                              style: IconButton.styleFrom(
                                side: BorderSide(color: context.hairlineColor),
                              ),
                              icon: Icon(
                                isDark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                color: context.inkSubtleColor,
                                size: 19,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Hero URL Input Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      0,
                    ),
                    child: UrlInputCard(
                      controller: _urlController,
                      mode: state.mode,
                      onModeChanged: (m) =>
                          ref.read(downloaderProvider.notifier).setMode(m),
                      onSubmit: _submit,
                      isFetching: isFetching,
                    ),
                  ),
                ),

                // Error Banner
                if (isError && state.errorMessage != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: FeedbackBanner(
                        message: state.errorMessage!,
                        isError: true,
                        onDismiss: _reset,
                      ),
                    ),
                  ),

                // Done Banner
                if (isDone)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: FeedbackBanner(
                        message: state.savedPath != null
                            ? 'Tersimpan di: ${state.savedPath}'
                            : 'Unduhan dibuka di browser/downloader sistem.',
                      ),
                    ),
                  ),

                // Video Result Card
                if (state.videoInfo != null &&
                    (isReady || isDownloading || isDone))
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: VideoResultCard(
                        info: state.videoInfo!,
                        selectedFormat: state.selectedFormat,
                        onFormatChanged: (f) => ref
                            .read(downloaderProvider.notifier)
                            .selectFormat(f),
                        onDownloadDevice: () => ref
                            .read(downloaderProvider.notifier)
                            .startDownload(openExternally: false),
                        onOpenBrowser: () => ref
                            .read(downloaderProvider.notifier)
                            .startDownload(openExternally: true),
                        onCancelDownload: () => ref
                            .read(downloaderProvider.notifier)
                            .cancelDownload(),
                        isDownloading: isDownloading,
                        progress: state.progress,
                        receivedBytes: state.receivedBytes,
                        totalBytes: state.totalBytes,
                      ),
                    ),
                  ),

                // Supported Platforms Info (idle state)
                if (state.status == DownloadStatus.idle)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: PlatformChipsSection(),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

