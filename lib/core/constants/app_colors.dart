import 'package:flutter/material.dart';

/// Design tokens inspired by cobalt.tools (OLED Dark) & modern Dribbble/M3 cards (Light).
abstract class AppColors {
  // Brand & Semantic Accents
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryHover = Color(0xFF60A5FA);
  static const Color accentOrange = Color(0xFFF46016);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Dark Palette (OLED-first)
  static const Color darkCanvas = Color(0xFF050507);
  static const Color darkSurface1 = Color(0xFF111216);
  static const Color darkSurface2 = Color(0xFF181A20);
  static const Color darkSurface3 = Color(0xFF20232B);
  static const Color darkHairline = Color(0xFF252833);
  static const Color darkInk = Color(0xFFF5F6F8);
  static const Color darkInkMuted = Color(0xFFC4C8D4);
  static const Color darkInkSubtle = Color(0xFF8B91A0);
  static const Color darkInkTertiary = Color(0xFF5E6473);

  // Light Palette (Clean Editorial Card)
  static const Color lightCanvas = Color(0xFFF6F7F9);
  static const Color lightSurface1 = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFF0F2F5);
  static const Color lightSurface3 = Color(0xFFE6E9EF);
  static const Color lightHairline = Color(0xFFE4E6EC);
  static const Color lightInk = Color(0xFF0D0D12);
  static const Color lightInkMuted = Color(0xFF3F4451);
  static const Color lightInkSubtle = Color(0xFF6B7280);
  static const Color lightInkTertiary = Color(0xFF9CA3AF);

  // Platform Brand Colors
  static Color platformColor(String? platform) {
    final p = (platform ?? '').toLowerCase();
    if (p.contains('youtube')) return const Color(0xFFFF0033);
    if (p.contains('tiktok')) return const Color(0xFF00F2EA);
    if (p.contains('instagram')) return const Color(0xFFE1306C);
    if (p.contains('twitter') || p == 'x') return const Color(0xFF1DA1F2);
    if (p.contains('facebook')) return const Color(0xFF1877F2);
    if (p.contains('dailymotion')) return const Color(0xFF0066DC);
    return primary;
  }
}

abstract class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 22;
  static const double xxl = 28;
  static const double pill = 9999;
}

abstract class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Theme-aware color helper extension on BuildContext.
extension AppPaletteX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get canvasColor => isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
  Color get surface1Color => isDark ? AppColors.darkSurface1 : AppColors.lightSurface1;
  Color get surface2Color => isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
  Color get hairlineColor => isDark ? AppColors.darkHairline : AppColors.lightHairline;
  Color get inkColor => isDark ? AppColors.darkInk : AppColors.lightInk;
  Color get inkMutedColor => isDark ? AppColors.darkInkMuted : AppColors.lightInkMuted;
  Color get inkSubtleColor => isDark ? AppColors.darkInkSubtle : AppColors.lightInkSubtle;
  Color get inkTertiaryColor =>
      isDark ? AppColors.darkInkTertiary : AppColors.lightInkTertiary;
}
