import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_surface.dart';
import '../../data/models/video_model.dart';

class VideoResultCard extends StatelessWidget {
  final VideoInfo info;
  final VideoFormat? selectedFormat;
  final ValueChanged<VideoFormat> onFormatChanged;
  final VoidCallback onDownloadDevice;
  final VoidCallback onOpenBrowser;
  final VoidCallback onCancelDownload;
  final bool isDownloading;
  final double progress;
  final int receivedBytes;
  final int totalBytes;

  const VideoResultCard({
    super.key,
    required this.info,
    required this.selectedFormat,
    required this.onFormatChanged,
    required this.onDownloadDevice,
    required this.onOpenBrowser,
    required this.onCancelDownload,
    this.isDownloading = false,
    this.progress = 0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
  });

  @override
  Widget build(BuildContext context) {
    final platformAccent = AppColors.platformColor(info.platform);

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 16:9 Thumbnail Preview Card (Seal-inspired)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (info.thumbnailUrl != null)
                    Image.network(
                      info.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _PlaceholderBanner(),
                    )
                  else
                    _PlaceholderBanner(),

                  // Subtle gradient scrim
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Top-left platform badge
                  if (info.platform != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: platformAccent.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          info.platform!,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // Bottom-right duration badge
                  if (info.duration != null && info.duration!.isNotEmpty)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          info.duration!,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Title & Author
          Text(
            info.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.inkColor,
              height: 1.3,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (info.author != null && info.author!.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: context.inkSubtleColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      info.author!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: context.inkSubtleColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              if (info.extractorUsed != null)
                StatusBadge(
                  label: 'Engine: ${info.extractorUsed}',
                  icon: Icons.memory_rounded,
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          Divider(color: context.hairlineColor),
          const SizedBox(height: AppSpacing.md),

          // Format Selector
          const EyebrowLabel('Pilih Kualitas & Format'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: info.formats.map((format) {
              final selected = selectedFormat == format;
              final sizeText = Formatters.formatBytes(format.fileSizeBytes);
              return _FormatChip(
                format: format,
                sizeText: sizeText,
                selected: selected,
                onTap: isDownloading ? null : () => onFormatChanged(format),
              );
            }).toList(),
          ),

          // Active Download Progress (Blend wrk inspired)
          if (isDownloading) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.surface2Color,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: context.hairlineColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        totalBytes > 0
                            ? '${(progress * 100).round()}% • ${Formatters.formatBytes(receivedBytes)} / ${Formatters.formatBytes(totalBytes)}'
                            : 'Mengunduh… ${Formatters.formatBytes(receivedBytes)}',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.inkColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: onCancelDownload,
                        child: Text(
                          'Batalkan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalBytes > 0 ? progress : null,
                      minHeight: 6,
                      backgroundColor: context.hairlineColor,
                      color: AppColors.accentOrange,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.lg),

          // Download Action Buttons
          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppButton(
                  label: isDownloading ? 'Mengunduh…' : 'Simpan ke Perangkat',
                  icon: Icons.download_rounded,
                  isLoading: isDownloading,
                  onPressed: isDownloading ? null : onDownloadDevice,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.outlined(
                tooltip: 'Buka di Browser',
                onPressed: isDownloading ? null : onOpenBrowser,
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  side: BorderSide(color: context.hairlineColor),
                ),
                icon: Icon(
                  Icons.open_in_new_rounded,
                  size: 19,
                  color: context.inkColor,
                ),
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                tooltip: 'Salin Link Unduhan',
                onPressed: selectedFormat == null
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(text: selectedFormat!.url),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Link unduhan disalin ke clipboard.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  side: BorderSide(color: context.hairlineColor),
                ),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: context.inkColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormatChip extends StatelessWidget {
  final VideoFormat format;
  final String sizeText;
  final bool selected;
  final VoidCallback? onTap;

  const _FormatChip({
    required this.format,
    required this.sizeText,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : context.surface2Color,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? accent : context.hairlineColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              format.isAudioOnly
                  ? Icons.music_note_rounded
                  : (format.hasAudio
                      ? Icons.movie_outlined
                      : Icons.videocam_off_outlined),
              size: 15,
              color: selected ? accent : context.inkSubtleColor,
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  format.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? context.inkColor : context.inkMutedColor,
                  ),
                ),
                if (sizeText.isNotEmpty)
                  Text(
                    sizeText,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: context.inkTertiaryColor,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.surface2Color,
      child: Center(
        child: Icon(
          Icons.play_circle_outline_rounded,
          size: 44,
          color: context.inkTertiaryColor,
        ),
      ),
    );
  }
}

