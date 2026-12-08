import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class AppSurface extends StatelessWidget {
  final Widget child;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;

  const AppSurface({
    super.key,
    required this.child,
    this.radius,
    this.padding,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? context.surface1Color,
        borderRadius: BorderRadius.circular(radius ?? AppRadius.xl),
        border: Border.all(
          color: borderColor ?? context.hairlineColor,
          width: 1,
        ),
      ),
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: child,
    );
  }
}

class EyebrowLabel extends StatelessWidget {
  final String text;

  const EyebrowLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
        color: context.inkTertiaryColor,
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? accentColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.accentColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent != null
            ? accent.withValues(alpha: 0.12)
            : context.surface2Color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: accent != null
              ? accent.withValues(alpha: 0.35)
              : context.hairlineColor,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: accent ?? context.inkMutedColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: accent ?? context.inkMutedColor,
            ),
          ),
        ],
      ),
    );
  }
}

