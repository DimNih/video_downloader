import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../shared/widgets/app_surface.dart';

class PlatformChipsSection extends StatelessWidget {
  const PlatformChipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EyebrowLabel('Platform Didukung'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppPlatforms.supported.map((meta) {
              return StatusBadge(
                label: meta.name,
                accentColor: AppColors.platformColor(meta.name),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Mendukung ekstraksi multi-engine (YouTubeExplode, TikWM, FxTwitter, Dailymotion, & yt-dlp di Desktop).',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: context.inkSubtleColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

