import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get dark => _buildTheme(Brightness.dark);
  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final canvas = isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final surface1 = isDark ? AppColors.darkSurface1 : AppColors.lightSurface1;
    final surface2 = isDark ? AppColors.darkSurface2 : AppColors.lightSurface2;
    final hairline = isDark ? AppColors.darkHairline : AppColors.lightHairline;
    final ink = isDark ? AppColors.darkInk : AppColors.lightInk;
    final inkSubtle = isDark ? AppColors.darkInkSubtle : AppColors.lightInkSubtle;
    final inkTertiary =
        isDark ? AppColors.darkInkTertiary : AppColors.lightInkTertiary;

    final base = isDark ? ThemeData.dark() : ThemeData.light();
    final primary = isDark ? AppColors.primary : AppColors.lightInk;
    final onPrimary = Colors.white;

    return base.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: AppColors.accentOrange,
        onSecondary: Colors.white,
        error: AppColors.error,
        onError: Colors.white,
        surface: surface1,
        onSurface: ink,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: hairline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: hairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: inkTertiary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: hairline, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: hairline,
        thickness: 1,
        space: 0,
      ),
      iconTheme: IconThemeData(color: inkSubtle, size: 20),
    );
  }
}
