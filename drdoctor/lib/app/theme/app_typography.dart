import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography tokens using the bundled Outfit and Inter font families.
abstract final class AppTypography {
  static const String headingFamily = 'Outfit';
  static const String bodyFamily = 'Inter';

  static const TextStyle pageTitle = TextStyle(
    fontFamily: headingFamily,
    fontWeight: FontWeight.w700,
    fontSize: 26,
    color: AppColors.textPrimary,
    height: 1.15,
  );

  static const TextStyle heroTitle = TextStyle(
    fontFamily: headingFamily,
    fontWeight: FontWeight.w700,
    fontSize: 32,
    color: AppColors.textPrimary,
    height: 1.08,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: headingFamily,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: headingFamily,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w700,
    fontSize: 11,
    letterSpacing: 1.25,
    color: AppColors.burgundy,
  );

  static const TextStyle bannerHeader = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w700,
    fontSize: 12,
    letterSpacing: 1.15,
    color: AppColors.background,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.textMuted,
  );

  static const TextStyle button = TextStyle(
    fontFamily: bodyFamily,
    fontWeight: FontWeight.w700,
    fontSize: 15,
    letterSpacing: 0.3,
  );
}
