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

  static const _quickSamples = [
    ('YouTube', 'https://www.youtube.com/watch?v=jNQXAC9IVRw'),
    ('TikTok', 'https://www.tiktok.com/@tiktok/video/7106594312292453675'),
    ('X', 'https://x.com/SpaceX/status/1732824684683784516'),
    ('Dailymotion', 'https://www.dailymotion.com/video/x84sh87'),
  ];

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

  void _fillSample(String url) {
    widget.controller.text = url;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: url.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: p.hairline,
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

          _ModeSwitcher(
            selected: widget.mode,
            onChanged: widget.onModeChanged,
          ),

          const SizedBox(height: AppSpacing.md),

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

          const SizedBox(height: AppSpacing.md),

          // Quick-try demo chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Coba cepat:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: context.inkTertiaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              ..._quickSamples.map((sample) {
                return GestureDetector(
                  onTap: widget.isFetching ? null : () => _fillSample(sample.$2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.surface2Color,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: context.hairlineColor),
                    ),
                    child: Text(
                      sample.$1,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: context.inkMutedColor,
                      ),
                    ),
                  ),
                );
              }),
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
    final p = context.palette;
    final activeBg = p.id.isDark ? p.surface3 : Colors.white;
    final fg = active ? p.ink : p.inkSubtle;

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
                ? Border.all(color: p.hairline)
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
