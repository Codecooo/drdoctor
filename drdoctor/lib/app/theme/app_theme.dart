import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

ThemeData buildAppTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.green,
    onPrimary: AppColors.background,
    secondary: AppColors.burgundy,
    onSecondary: AppColors.background,
    tertiary: AppColors.gold,
    onTertiary: AppColors.textPrimary,
    error: AppColors.burgundy,
    onError: AppColors.background,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppTypography.bodyFamily,
    textTheme: const TextTheme(
      headlineLarge: AppTypography.heroTitle,
      headlineMedium: AppTypography.pageTitle,
      titleLarge: AppTypography.sectionTitle,
      titleMedium: AppTypography.cardTitle,
      bodyLarge: AppTypography.body,
      bodyMedium: AppTypography.bodyMuted,
      labelLarge: AppTypography.button,
      bodySmall: AppTypography.caption,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.gold, thickness: 1.5),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: TextStyle(
        fontFamily: AppTypography.bodyFamily,
        color: AppColors.background,
        fontSize: 14,
      ),
    ),
  );
}
