import 'package:flutter/material.dart';

/// Refreshed Brand Palette for Pristine Agro Field Agent Portal.
///
/// Modern Forest Green (#0A4D24) & Champagne Gold (#D4AF37) Premium Fintech System:
/// - Crisp off-white background (#F6F8F7)
/// - Pure white surface cards (#FFFFFF)
/// - Rich forest green ink & hero containers (#0A4D24)
/// - Luxury Champagne Gold CTAs & active accents (#D4AF37)
/// - Warm gold card accents (#F59E0B)
class AppColors {
  AppColors._();

  // ── Pristine Agro Core Tokens ──────────────────────────────────────────
  /// Light Scaffold Background: #F6F8F7
  static const Color bg = Color(0xFFF6F8F7);

  /// Card Surface: #FFFFFF
  static const Color surface = Color(0xFFFFFFFF);

  /// Card Border: #DCE5DF
  static const Color border = Color(0xFFDCE5DF);

  /// Ink Primary Text & Rich Forest Green: #0A4D24
  static const Color ink = Color(0xFF0A4D24);

  /// Muted Text: #465B4D
  static const Color muted = Color(0xFF465B4D);

  /// Primary Champagne Gold Accent: #D4AF37
  static const Color accentLime = Color(0xFFD4AF37);

  // ── Reference Design System Palette ──────────────────────────────────────
  /// Champagne Gold: #D4AF37
  static const Color limeAccent = Color(0xFFD4AF37);

  /// Dark text on Soft Tint background: #0A4D24
  static const Color limeAccentDark = Color(0xFF0A4D24);

  /// Rich Forest Green (Hero bento containers): #0A4D24
  static const Color midnightCard = Color(0xFF0A4D24);

  /// Crisp Off-White Scaffold background: #F6F8F7
  static const Color sageBackground = Color(0xFFF6F8F7);

  /// Champagne Gold Accent: #D4AF37
  static const Color yellowCard = Color(0xFFD4AF37);

  /// Soft Champagne Tint for pill containers & badges: #FAF3D8
  static const Color softLimeTint = Color(0xFFFAF3D8);

  /// Soft Yellow Tint for income badges: #FEF3C7
  static const Color softYellowTint = Color(0xFFFEF3C7);

  /// Soft Surface for cards: #F9FBFA
  static const Color sageSurface = Color(0xFFF9FBFA);

  /// Soft Input Fill: #EEF3F0
  static const Color sageInputFill = Color(0xFFEEF3F0);

  // ── Brand Fintech Agro Palette ──────────────────────────────────────────
  /// Primary rich agro green: #0A4D24
  static const Color primary = Color(0xFF0A4D24);
  /// Accent Champagne Gold: #D4AF37
  static const Color accent = Color(0xFFD4AF37);
  /// Dark forest green: #063518
  static const Color greenDark = Color(0xFF063518);
  /// Rich Forest Green for Bento cards & hero containers: #0A4D24
  static const Color forestGreen = Color(0xFF0A4D24);
  /// Forest Green gradient end: #063518
  static const Color forestGreenDark = Color(0xFF063518);
  /// Vibrant Emerald Green: #10B981
  static const Color emerald = Color(0xFF10B981);

  // ── Warm Harvest Gold Palette ───────────────────────────────────────────
  /// Warm harvest gold: #F59E0B
  static const Color harvestGold = Color(0xFFF59E0B);
  /// Deep harvest gold / dark amber: #D97706
  static const Color harvestGoldDark = Color(0xFFD97706);
  /// Soft harvest gold tint: #FEF08A
  static const Color harvestGoldLight = Color(0xFFFEF08A);
  /// Subtle warm gold background surface: #FEFCE8
  static const Color harvestGoldSurface = Color(0xFFFEFCE8);
  /// Vibrant gold accent for primary buttons / badges: #F59E0B
  static const Color goldAccent = Color(0xFFF59E0B);

  /// Tablet & Desktop light background: #F4F7F6
  static const Color agroBgLight = Color(0xFFF4F7F6);
  /// Tablet & Desktop dark background: #062B14
  static const Color agroBgDark = Color(0xFF062B14);
  /// Dark mode bottom sheet & card surface: #0B3D1E
  static const Color cardDark = Color(0xFF0B3D1E);
  /// Light mode card surface: #FFFFFF
  static const Color cardLight = Color(0xFFFFFFFF);

  // ── Surfaces ────────────────────────────────────────────────────────────
  /// Scaffold background — Crisp Off-White (#F4F7F6).
  static const Color scaffoldBackground = Color(0xFFF4F7F6);

  /// Card / surface background — Pure White (#FFFFFF).
  static const Color cardSurface = Color(0xFFFFFFFF);

  /// Elevated surface used for sheets and dialogs.
  static const Color surfaceElevated = Color(0xFFEDF3F0);

  /// Default 1px structural card border — #DCE5DF.
  static const Color cardBorder = Color(0xFFDCE5DF);

  /// Accent card border — Champagne Gold @ 50% alpha.
  static const Color cardBorderGreen = Color(0x80D4AF37);

  // ── Secondary / gradient containers ─────────────────────────────────────
  static const Color greenLight = Color(0xFF10B981);
  static const Color primaryAlt = Color(0xFF065F46);   // Deep Emerald
  static const Color primaryLight = Color(0xFFD1FAE5); // Mint tint
  static const Color onPrimary = Colors.white;

  // ── Semantic status ─────────────────────────────────────────────────────
  /// Success / Active / Converted / Paid / Promoted.
  static const Color success = Color(0xFF16A34A);

  /// Warning / Pending / Due Today / Under Review.
  static const Color warning = Color(0xFFD97706);

  /// Danger / Overdue / Rejected / Inactive.
  static const Color danger = Color(0xFFEF4444);

  /// Info / Contacted / Approved / Payable.
  static const Color info = Color(0xFF0284C7);

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0A4D24);
  static const Color textSecondary = Color(0xFF465B4D);
  static const Color textMuted = Color(0xFF465B4D);
  static const Color textOnGreen = Colors.white;

  // ── Misc ────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFFDCE5DF);
  static const Color overlayScrim = Color(0x66000000);
  static const Color glowGreen = Color(0x33D4AF37);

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
  static Color soft(Color color, {double alpha = 0.14}) =>
      color.withValues(alpha: alpha);
}
