import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';

/// Extension on [BuildContext] to simplify theme-adaptive styling.
extension ThemeContextExtension on BuildContext {
  /// Whether the current brightness is dark.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;

  /// Background color for the scaffold.
  Color get scaffoldBg =>
      isDark ? AppColors.agroBgDark : AppColors.scaffoldBackground;

  /// Surface / card background.
  Color get cardBg => isDark ? AppColors.cardDark : AppColors.surface;

  /// Elevated surface (e.g., input fill, secondary cards, sheets).
  Color get surfaceElevatedColor =>
      isDark ? const Color(0xFF16221C) : AppColors.surfaceElevated;

  /// Subtle card structural border.
  Color get cardBorderColor =>
      isDark ? const Color(0xFF1E2E25) : AppColors.cardBorder;

  /// Accent green card border.
  Color get cardBorderGreenColor =>
      isDark ? const Color(0x4D16A34A) : AppColors.cardBorderGreen;

  /// Primary high-contrast text color.
  Color get textPrimary => isDark ? Colors.white : AppColors.textPrimary;

  /// Secondary muted text color.
  Color get textSecondary =>
      isDark ? const Color(0xFFA0B5AA) : AppColors.textSecondary;

  /// Tertiary placeholder / hint text color.
  Color get textMuted => isDark ? const Color(0xFF6B8074) : AppColors.textMuted;

  /// Brand primary green.
  Color get primaryColor => isDark ? AppColors.accent : AppColors.primary;

  /// Brand accent green.
  Color get accentColor => AppColors.accent;

  /// Divider color.
  Color get dividerColor => isDark ? const Color(0xFF1E2E25) : AppColors.divider;
}
