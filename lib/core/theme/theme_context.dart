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
      isDark ? const Color(0xFF104925) : AppColors.surfaceElevated;

  /// Subtle card structural border.
  Color get cardBorderColor =>
      isDark ? const Color(0xFF14522B) : AppColors.cardBorder;

  /// Accent card border.
  Color get cardBorderGreenColor =>
      isDark ? const Color(0x66D4AF37) : AppColors.cardBorderGreen;

  /// Champagne Gold accent (#D4AF37).
  Color get limeAccent => AppColors.limeAccent;

  /// Midnight Slate dark card color (#121A24).
  Color get midnightCard => AppColors.midnightCard;

  /// Primary high-contrast text color.
  Color get textPrimary => isDark ? Colors.white : AppColors.textPrimary;

  /// Secondary muted text color.
  Color get textSecondary =>
      isDark ? const Color(0xFFA7C4B1) : AppColors.textSecondary;

  /// Tertiary placeholder / hint text color.
  Color get textMuted => isDark ? const Color(0xFF66826F) : AppColors.textMuted;

  /// Brand primary green.
  Color get primaryColor => isDark ? AppColors.accent : AppColors.primary;

  /// Brand accent green.
  Color get accentColor => AppColors.accent;

  /// Deep Forest Green / Midnight Bento surfaces.
  Color get forestGreen => isDark ? const Color(0xFF090F17) : AppColors.midnightCard;

  /// Warm Harvest Gold accent.
  Color get harvestGold => AppColors.harvestGold;

  /// Deep Harvest Gold.
  Color get harvestGoldDark => AppColors.harvestGoldDark;

  /// Soft Harvest Gold surface.
  Color get harvestGoldSurface =>
      isDark ? const Color(0xFF241C06) : AppColors.harvestGoldSurface;

  /// Divider color.
  Color get dividerColor => isDark ? const Color(0xFF1E2E25) : AppColors.divider;
}
