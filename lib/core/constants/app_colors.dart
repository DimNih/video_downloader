import 'package:flutter/material.dart';

enum AppBrandTheme {
  cobalt('Cobalt'),
  ember('Ember'),
  paper('Paper');

  final String label;
  const AppBrandTheme(this.label);

  bool get isDark => this != AppBrandTheme.paper;
}

class AppThemePalette {
  final AppBrandTheme id;
  final Color canvas;
  final Color surface1;
  final Color surface2;
  final Color surface3;
  final Color hairline;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color inkTertiary;
  final Color primary;
  final Color secondary;
  final Color glow;

  const AppThemePalette({
    required this.id,
    required this.canvas,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.hairline,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.inkTertiary,
    required this.primary,
    required this.secondary,
    required this.glow,
  });

  LinearGradient get ctaGradient => LinearGradient(
        colors: [primary, secondary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

abstract class AppColors {
  static const Color primary = Color(0xFF3B82F6);
  static const Color accentOrange = Color(0xFFF46016);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static const AppThemePalette cobaltPalette = AppThemePalette(
    id: AppBrandTheme.cobalt,
    canvas: Color(0xFF06070B),
    surface1: Color(0xFF0F1118),
    surface2: Color(0xFF161923),
    surface3: Color(0xFF1E2230),
    hairline: Color(0xFF242838),
    ink: Color(0xFFF5F7FB),
    inkMuted: Color(0xFFC7CEDE),
    inkSubtle: Color(0xFF8C95AA),
    inkTertiary: Color(0xFF5D667B),
    primary: Color(0xFF3B82F6),
    secondary: Color(0xFF6366F1),
    glow: Color(0xFF3B82F6),
  );

  static const AppThemePalette emberPalette = AppThemePalette(
    id: AppBrandTheme.ember,
    canvas: Color(0xFF0B0807),
    surface1: Color(0xFF15100E),
    surface2: Color(0xFF1F1714),
    surface3: Color(0xFF2A1F1B),
    hairline: Color(0xFF362620),
    ink: Color(0xFFFAF6F4),
    inkMuted: Color(0xFFD9CBC4),
    inkSubtle: Color(0xFFA38F85),
    inkTertiary: Color(0xFF705E56),
    primary: Color(0xFFF46016),
    secondary: Color(0xFFEC4899),
    glow: Color(0xFFF46016),
  );

  static const AppThemePalette paperPalette = AppThemePalette(
    id: AppBrandTheme.paper,
    canvas: Color(0xFFF4F6FA),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFEDF0F7),
    surface3: Color(0xFFE2E8F0),
    hairline: Color(0xFFDCE2EE),
    ink: Color(0xFF0F172A),
    inkMuted: Color(0xFF334155),
    inkSubtle: Color(0xFF64748B),
    inkTertiary: Color(0xFF94A3B8),
    primary: Color(0xFF0F172A),
    secondary: Color(0xFF2563EB),
    glow: Color(0xFF3B82F6),
  );

  static AppThemePalette forTheme(AppBrandTheme theme) {
    switch (theme) {
      case AppBrandTheme.cobalt:
        return cobaltPalette;
      case AppBrandTheme.ember:
        return emberPalette;
      case AppBrandTheme.paper:
        return paperPalette;
    }
  }

  static Color platformColor(String? platform) {
    final p = (platform ?? '').toLowerCase();
    if (p.contains('youtube')) return const Color(0xFFFF0033);
    if (p.contains('tiktok')) return const Color(0xFF00D8D0);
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

class AppPaletteTheme extends ThemeExtension<AppPaletteTheme> {
  final AppThemePalette palette;

  const AppPaletteTheme(this.palette);

  @override
  AppPaletteTheme copyWith({AppThemePalette? palette}) =>
      AppPaletteTheme(palette ?? this.palette);

  @override
  AppPaletteTheme lerp(ThemeExtension<AppPaletteTheme>? other, double t) => this;
}

extension AppPaletteX on BuildContext {
  AppThemePalette get palette =>
      Theme.of(this).extension<AppPaletteTheme>()?.palette ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.cobaltPalette
          : AppColors.paperPalette);

  bool get isDark => palette.id.isDark;
  Color get canvasColor => palette.canvas;
  Color get surface1Color => palette.surface1;
  Color get surface2Color => palette.surface2;
  Color get surface3Color => palette.surface3;
  Color get hairlineColor => palette.hairline;
  Color get inkColor => palette.ink;
  Color get inkMutedColor => palette.inkMuted;
  Color get inkSubtleColor => palette.inkSubtle;
  Color get inkTertiaryColor => palette.inkTertiary;
}
