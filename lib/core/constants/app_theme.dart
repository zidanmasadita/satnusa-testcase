import 'package:flutter/material.dart';
import 'package:test_case/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData get theme {
    const fontFamily = 'sans-serif';
    final base = ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.red,
        onPrimary: Colors.white,
        surface: AppColors.surface,
      ),
      textTheme: base.textTheme.apply(fontFamily: fontFamily).copyWith(
        bodyLarge: const TextStyle(fontFamily: fontFamily, color: AppColors.darkText),
        bodyMedium: const TextStyle(fontFamily: fontFamily, color: AppColors.mutedText),
        bodySmall: const TextStyle(fontFamily: fontFamily, color: AppColors.subtleText),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.darkText),
      ),
    );
  }
}
