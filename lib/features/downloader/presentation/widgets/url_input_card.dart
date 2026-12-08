import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_surface.dart';
import '../controllers/downloader_controller.dart';

class UrlInputCard extends StatefulWidget {
  final TextEditingController controller;
  final DownloadMode mode;
  final ValueChanged<DownloadMode> onModeChanged;
  final VoidCallback onSubmit;
  final bool isFetching;

  const UrlInputCard({
    super.key,
    required this.controller,
    required this.mode,
    required this.onModeChanged,
    required this.onSubmit,
    this.isFetching = false,
  });

  @override
  State<UrlInputCard> createState() => _UrlInputCardState();
}

class _UrlInputCardState extends State<UrlInputCard> {
  VideoPlatform? _detectedPlatform;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text.trim().toLowerCase();
    VideoPlatform? matched;
    if (text.isNotEmpty) {
      for (final meta in AppPlatforms.supported) {
        if (meta.domains.any((d) => text.contains(d))) {
          matched = meta.platform;
          break;
        }
      }
    }
    if (matched != _detectedPlatform) {
      setState(() => _detectedPlatform = matched);
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      widget.controller.text = text;
      widget.controller.selection = TextSelection.fromPosition(
        TextPosition(offset: text.length),
      );
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const EyebrowLabel('Tautan Video'),
              if (_detectedPlatform != null)
                StatusBadge(
                  label: _detectedPlatform!.displayName,
                  accentColor:
                      AppColors.platformColor(_detectedPlatform!.displayName),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // URL TextField
          TextField(
            controller: widget.controller,
            enabled: !widget.isFetching,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 13,
              color: context.inkColor,
            ),
            decoration: InputDecoration(
              hintText: 'https://www.tiktok.com/... atau youtu.be/...',
              prefixIcon: Icon(
                Icons.link_rounded,
                color: context.inkSubtleColor,
                size: 20,
              ),
              suffixIcon: widget.controller.text.isNotEmpty
                  ? IconButton(
                      onPressed: widget.isFetching
                          ? null
                          : () {
                              widget.controller.clear();
                              setState(() => _detectedPlatform = null);
                            },
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: context.inkSubtleColor,
                      ),
                    )
                  : null,
            ),
            onSubmitted: (_) => widget.onSubmit(),
            textInputAction: TextInputAction.go,
          ),

          const SizedBox(height: AppSpacing.md),

          // Cobalt-style Mode Segmented Switcher
          _ModeSwitcher(
            selected: widget.mode,
            onChanged: widget.onModeChanged,
          ),

          const SizedBox(height: AppSpacing.md),

          // Blend-wrk 50/50 Split Action Buttons
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  label: 'Tempel',
                  icon: Icons.content_paste_rounded,
                  secondary: true,
                  onPressed: widget.isFetching ? null : _pasteFromClipboard,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 3,
                child: AppButton(
                  label: 'Ambil Video',
                  icon: Icons.bolt_rounded,
                  isLoading: widget.isFetching,
                  onPressed: widget.isFetching ? null : widget.onSubmit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeSwitcher extends StatelessWidget {
  final DownloadMode selected;
  final ValueChanged<DownloadMode> onChanged;

  const _ModeSwitcher({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.surface2Color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: context.hairlineColor),
      ),
      child: Row(
        children: [
          _ModeTab(
            label: 'Otomatis',
            icon: Icons.auto_awesome_rounded,
            active: selected == DownloadMode.auto,
            onTap: () => onChanged(DownloadMode.auto),
          ),
          _ModeTab(
            label: 'Video HD',
            icon: Icons.videocam_rounded,
            active: selected == DownloadMode.video,
            onTap: () => onChanged(DownloadMode.video),
          ),
          _ModeTab(
            label: 'Audio',
            icon: Icons.audiotrack_rounded,
            active: selected == DownloadMode.audio,
            onTap: () => onChanged(DownloadMode.audio),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeBg = isDark ? AppColors.darkSurface3 : Colors.white;
    final fg = active ? context.inkColor : context.inkSubtleColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: active ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: active
                ? Border.all(color: context.hairlineColor)
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

