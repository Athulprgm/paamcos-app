import 'package:flutter/material.dart';

/// Brand palette for the Multicred Field Agent portal.
///
/// Light Minimal Premium — crisp white surfaces with a fresh forest-green
/// primary accent and clean semantic status colours.
class AppColors {
  AppColors._();

  // ── Brand Fintech Agro Palette ──────────────────────────────────────────
  /// Primary agro green: #15803D
  static const Color primary = Color(0xFF15803D);
  /// Accent vibrant emerald: #16A34A
  static const Color accent = Color(0xFF16A34A);
  /// Dark forest green: #14532D
  static const Color greenDark = Color(0xFF14532D);

  /// Tablet & Desktop light background: #F0FDF4
  static const Color agroBgLight = Color(0xFFF0FDF4);
  /// Tablet & Desktop dark background: #070B09
  static const Color agroBgDark = Color(0xFF070B09);
  /// Dark mode bottom sheet & card surface: #111A15
  static const Color cardDark = Color(0xFF111A15);
  /// Light mode card surface: #FFFFFF
  static const Color cardLight = Color(0xFFFFFFFF);

  // ── Surfaces ────────────────────────────────────────────────────────────
  /// Scaffold background — Pure Off-White (#F0FDF4 / #F6F9F6).
  static const Color scaffoldBackground = Color(0xFFF0FDF4);

  /// Card / surface background — White.
  static const Color surface = Color(0xFFFFFFFF);

  /// Elevated surface used for sheets and dialogs.
  static const Color surfaceElevated = Color(0xFFF0FDF4);

  /// Default 1px structural card border — subtle warm-green tint.
  static const Color cardBorder = Color(0x1A15803D); // green @ 10 %

  /// Accent card border — Forest Green @ 30% alpha.
  static const Color cardBorderGreen = Color(0x4D15803D);

  // ── Secondary / gradient containers ─────────────────────────────────────
  static const Color greenLight = Color(0xFF16A34A);
  static const Color primaryAlt = Color(0xFF40916C);   // Mid Green
  static const Color primaryLight = Color(0xFFB7E4C7); // Mint tint
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ── Semantic status ─────────────────────────────────────────────────────
  /// Success / Active / Converted / Paid / Promoted.
  static const Color success = Color(0xFF059669);

  /// Warning / Pending / Due Today / Under Review.
  static const Color warning = Color(0xFFD97706);

  /// Danger / Overdue / Rejected / Inactive.
  static const Color danger = Color(0xFFDC2626);

  /// Info / Contacted / Approved / Payable.
  static const Color info = Color(0xFF0284C7);

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0D1F17);
  static const Color textSecondary = Color(0xFF4A6358);
  static const Color textMuted = Color(0xFF8FA89A);
  static const Color textOnGreen = Color(0xFFFFFFFF);

  // ── Misc ────────────────────────────────────────────────────────────────
  static const Color divider = Color(0x1A2D6A4F);
  static const Color overlayScrim = Color(0x66000000);
  static const Color glowGreen = Color(0x2B2D6A4F);

  // ── Legacy aliases kept for backward compat ─────────────────────────────
  /// @deprecated Use [cardBorderGreen].
  static const Color cardBorderLime = cardBorderGreen;
  /// @deprecated Use [greenDark].
  static const Color oliveDark = greenDark;
  /// @deprecated Use [greenLight].
  static const Color oliveLight = greenLight;
  /// @deprecated Use [glowGreen].
  static const Color glowLime = glowGreen;
  /// @deprecated Use [textOnGreen].
  static const Color textOnLime = textOnGreen;
  /// @deprecated Use [primaryAlt].
  static const Color primaryAlt_ = primaryAlt;

  /// Alpha variants of the semantic colours for soft pill backgrounds.
  static Color soft(Color color, {double alpha = 0.18}) =>
      color.withValues(alpha: alpha);
}
