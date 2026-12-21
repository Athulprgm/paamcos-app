import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography system for the Field Agent portal.
///
/// Every style carries [tabularFigures] so numeric and currency digits align
/// vertically across KPI cards, pipeline banners and commission ledgers.
class AppTypography {
  AppTypography._();

  /// `const FontFeature.tabularFigures()` applied to every numeric style.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle _style({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.25,
    double letterSpacing = 0,
    String fontFamily = 'Inter',
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabularFigures,
    );
  }

  // ── Headings ────────────────────────────────────────────────────────────
  static TextStyle get displayLarge =>
      _style(size: 38, weight: FontWeight.w700, height: 1.1, fontFamily: 'Space Grotesk');

  static TextStyle get headline =>
      _style(size: 22, weight: FontWeight.w700, height: 1.2, fontFamily: 'Space Grotesk');

  static TextStyle get titleLarge =>
      _style(size: 17, weight: FontWeight.w700, height: 1.25, fontFamily: 'Space Grotesk');

  static TextStyle get titleMedium =>
      _style(size: 15, weight: FontWeight.w600, height: 1.3, fontFamily: 'Inter');

  static TextStyle get titleSmall =>
      _style(size: 13, weight: FontWeight.w600, height: 1.35, fontFamily: 'Inter');

  // ── Body ────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge =>
      _style(size: 15, weight: FontWeight.w400, height: 1.45, fontFamily: 'Inter');

  static TextStyle get bodyMedium =>
      _style(size: 13, weight: FontWeight.w400, height: 1.45, fontFamily: 'Inter');

  static TextStyle get bodySmall =>
      _style(size: 12, weight: FontWeight.w400, color: AppColors.muted, height: 1.4, fontFamily: 'Inter');

  static TextStyle get label =>
      _style(size: 13, weight: FontWeight.w600, height: 1.3, letterSpacing: 0.2);

  static TextStyle get caption => _style(
        size: 11.5,
        weight: FontWeight.w500,
        color: AppColors.textSecondary,
        height: 1.35,
        letterSpacing: 0.2,
      );

  static TextStyle get overline => _style(
        size: 10.5,
        weight: FontWeight.w700,
        color: AppColors.textMuted,
        height: 1.2,
        letterSpacing: 1.1,
      );

  // ── Numeric / currency (always tabular) ─────────────────────────────────
  /// Large KPI figure.
  static TextStyle kpiValue({double size = 26, Color color = AppColors.textPrimary}) =>
      _style(size: size, weight: FontWeight.w800, height: 1.05, letterSpacing: -0.4)
          .copyWith(color: color);

  /// Currency amount inside cards and ledgers.
  static TextStyle amount({double size = 16, Color color = AppColors.textPrimary}) =>
      _style(size: size, weight: FontWeight.w700, height: 1.2).copyWith(color: color);

  /// Compact currency amount (₹1.25L).
  static TextStyle amountCompact({double size = 14, Color color = AppColors.primary}) =>
      _style(size: size, weight: FontWeight.w700, height: 1.2).copyWith(color: color);

  /// Percentage / counter pill text.
  static TextStyle numericPill({double size = 12, Color color = AppColors.textPrimary}) =>
      _style(size: size, weight: FontWeight.w700, height: 1.2).copyWith(color: color);
}
