import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/studio_backdrop.dart';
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
    final activeBrand = ref.watch(brandThemeProvider);
    final p = context.palette;

    final isFetching = state.status == DownloadStatus.fetching;
    final isReady = state.status == DownloadStatus.ready;
    final isError = state.status == DownloadStatus.error;
    final isDone = state.status == DownloadStatus.done;
    final isDownloading = state.status == DownloadStatus.downloading;

    return Scaffold(
      backgroundColor: p.canvas,
      body: StudioBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: CustomScrollView(
                slivers: [
                  // Branded Header + Theme Picker
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        'assets/images/app_logo.png',
                                        width: 34,
                                        height: 34,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            gradient: p.ctaGradient,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.download_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'VidDrop Studio',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: p.ink,
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          Text(
                                            'MULTI-ENGINE',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.jetBrainsMono(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w600,
                                              color: p.primary,
                                              letterSpacing: 0.7,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                children: [
                                  if (isReady || isError || isDone)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: IconButton.outlined(
                                        tooltip: 'Reset',
                                        onPressed: _reset,
                                        style: IconButton.styleFrom(
                                          side: BorderSide(color: p.hairline),
                                          minimumSize: const Size(36, 36),
                                        ),
                                        icon: Icon(
                                          Icons.refresh_rounded,
                                          color: p.inkSubtle,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  _ThemePickerPill(
                                    active: activeBrand,
                                    onChanged: (t) => ref
                                        .read(brandThemeProvider.notifier)
                                        .state = t,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Unduh Video\nCepat & Tanpa Ribet.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: p.ink,
                              height: 1.12,
                              letterSpacing: -0.9,
                            ),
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
                              ? 'Tersimpan ke perangkatmu: ${state.savedPath}'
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

                  // Supported Platforms Capability Grid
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

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.xxl),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemePickerPill extends StatelessWidget {
  final AppBrandTheme active;
  final ValueChanged<AppBrandTheme> onChanged;

  const _ThemePickerPill({required this.active, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surface1,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: p.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppBrandTheme.values.map((t) {
          final selected = t == active;
          final dotColor = AppColors.forTheme(t).primary;
          return GestureDetector(
            onTap: () => onChanged(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? p.surface2 : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: selected
                    ? Border.all(color: p.hairline)
                    : Border.all(color: Colors.transparent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 5),
                    Text(
                      t.label,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
