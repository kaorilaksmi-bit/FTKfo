import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Konfigurasi tema Material 3 FTKfo dengan warna biru-putih dan font Plus Jakarta Sans.
class AppTheme {
  AppTheme._();

  /// Menghasilkan [ThemeData] terang berstandar Material 3.
  static ThemeData light({bool useGoogleFonts = true}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.ftkBlue,
      brightness: Brightness.light,
      primary: AppColors.ftkBlue,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.sky,
      onPrimaryContainer: AppColors.darkBlue,
      secondary: AppColors.darkBlue,
      onSecondary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textMuted,
      outline: AppColors.border,
    );

    final rawTextTheme = useGoogleFonts
        ? GoogleFonts.plusJakartaSansTextTheme()
        : ThemeData(useMaterial3: true, brightness: Brightness.light)
            .textTheme
            .apply(fontFamily: 'Plus Jakarta Sans');

    final baseTextTheme = rawTextTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.white,
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ftkBlue,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          textStyle: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ftkBlue,
          backgroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: AppColors.border, width: 1.5),
          shape: const StadiumBorder(),
          textStyle: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
