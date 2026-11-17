import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Light Minimal Premium — White & Green Material 3 theme.
class AppTheme {
  AppTheme._();

  // ── Theme ───────────────────────────────────────────────────────────────
  static ThemeData get light {
    const ColorScheme scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: AppColors.greenDark,
      secondary: AppColors.primaryAlt,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: Color(0xFFD8F3DC),
      onSecondaryContainer: AppColors.greenDark,
      tertiary: AppColors.info,
      onTertiary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceElevated,
      onSurfaceVariant: AppColors.textSecondary,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.textMuted,
      outlineVariant: AppColors.divider,
      shadow: Color(0x1A2D6A4F),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      canvasColor: AppColors.scaffoldBackground,
      fontFamily: 'Roboto',
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: Color(0x14000000),
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFeatures: AppTypography.tabularFigures,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.cardBorder),
        ),
        shadowColor: Color(0x0F2D6A4F),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: AppColors.cardBorderGreen),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceElevated,
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 14,
          fontFeatures: AppTypography.tabularFigures,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontFeatures: AppTypography.tabularFigures,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _inputBorder(AppColors.cardBorder),
        enabledBorder: _inputBorder(AppColors.cardBorder),
        focusedBorder: _inputBorder(AppColors.primary, width: 1.6),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.6),
        errorStyle: const TextStyle(
          fontSize: 11.5,
          color: AppColors.danger,
          height: 1.3,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.30),
          disabledForegroundColor: AppColors.onPrimary.withValues(alpha: 0.55),
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            fontFeatures: AppTypography.tabularFigures,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.cardBorderGreen, width: 1.5),
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTypography.tabularFigures,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFeatures: AppTypography.tabularFigures,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 66,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        shadowColor: const Color(0x14000000),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textMuted,
            fontFeatures: AppTypography.tabularFigures,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textMuted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.greenDark,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          height: 1.4,
          fontFeatures: AppTypography.tabularFigures,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceElevated,
        selectedColor: AppColors.primary.withValues(alpha: 0.14),
        side: const BorderSide(color: AppColors.cardBorder),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          fontFeatures: AppTypography.tabularFigures,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: Color(0x1A000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        dragHandleColor: AppColors.cardBorderGreen,
      ),      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primary.withValues(alpha: 0.12),
        circularTrackColor: AppColors.primary.withValues(alpha: 0.12),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textMuted,
        dividerColor: AppColors.divider,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          fontFeatures: AppTypography.tabularFigures,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          fontFeatures: AppTypography.tabularFigures,
        ),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.primary, width: 2.5),
        ),
        indicatorSize: TabBarIndicatorSize.label,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: 0.18),
        selectionHandleColor: AppColors.primary,
      ),
    );
  }

  // ── Dark Theme ─────────────────────────────────────────────────────────
  static ThemeData get dark {
    const ColorScheme scheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      primaryContainer: AppColors.greenDark,
      onPrimaryContainer: Colors.white,
      secondary: AppColors.primary,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF162E22),
      onSecondaryContainer: Colors.white70,
      tertiary: AppColors.info,
      onTertiary: Colors.white,
      surface: AppColors.cardDark,
      onSurface: Colors.white,
      surfaceContainerHighest: Color(0xFF16221C),
      onSurfaceVariant: Color(0xFFA0B5AA),
      error: AppColors.danger,
      onError: Colors.white,
      outline: Color(0xFF334A3E),
      outlineVariant: Color(0xFF1E2E25),
      shadow: Color(0x66000000),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.agroBgDark,
      canvasColor: AppColors.agroBgDark,
      fontFamily: 'Roboto',
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: Color(0x66000000),
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          fontFeatures: AppTypography.tabularFigures,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFF1E2E25)),
        ),
        shadowColor: Color(0x33000000),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: Color(0x4D16A34A)),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: Color(0xFFA0B5AA),
          height: 1.45,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF16221C),
        hintStyle: const TextStyle(
          color: Color(0xFF6B8074),
          fontSize: 14,
          fontFeatures: AppTypography.tabularFigures,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFFA0B5AA),
          fontSize: 14,
          fontFeatures: AppTypography.tabularFigures,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.accent,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _inputBorder(const Color(0xFF1E2E25)),
        enabledBorder: _inputBorder(const Color(0xFF1E2E25)),
        focusedBorder: _inputBorder(AppColors.accent, width: 1.6),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.6),
        errorStyle: const TextStyle(
          fontSize: 11.5,
          color: AppColors.danger,
          height: 1.3,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.30),
          disabledForegroundColor: Colors.white54,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: Color(0x66000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        dragHandleColor: Color(0xFF334A3E),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  // ── Clean card decorations ───────────────────────────────────────────────

  /// Standard clean card with a subtle green-tinted border + soft shadow.
  static BoxDecoration glassCard({
    Color? borderColor,
    double radius = 16,
    Color? background,
    bool isDark = false,
  }) {
    final Color effectiveBg =
        background ?? (isDark ? AppColors.cardDark : AppColors.surface);
    final Color effectiveBorder =
        borderColor ?? (isDark ? const Color(0xFF1E2E25) : AppColors.cardBorder);

    return BoxDecoration(
      color: effectiveBg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: effectiveBorder, width: 1),
      boxShadow: [
        BoxShadow(
          color: isDark ? const Color(0x33000000) : const Color(0x0A2D6A4F),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: isDark ? const Color(0x22000000) : const Color(0x06000000),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }

  /// Accent card — green border + mint glow, used for primary CTAs and hero cards.
  static BoxDecoration glassCardLime({
    double radius = 16,
    Color? background,
    Color? borderColor,
    bool isDark = false,
  }) {
    final Color effectiveBg =
        background ?? (isDark ? AppColors.cardDark : AppColors.surface);
    final Color effectiveBorder = borderColor ??
        (isDark ? const Color(0x6616A34A) : AppColors.cardBorderGreen);

    return BoxDecoration(
      color: effectiveBg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: effectiveBorder, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: isDark ? const Color(0x3316A34A) : AppColors.glowGreen,
          blurRadius: 24,
          spreadRadius: -2,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: isDark ? const Color(0x44000000) : const Color(0x0A000000),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  /// Forest-green gradient container (hero banners, KPI highlights).
  static BoxDecoration oliveGradient({double radius = 16}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.greenDark, AppColors.greenLight],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x292D6A4F),
          blurRadius: 20,
          offset: Offset(0, 6),
        ),
      ],
    );
  }

  /// Soft semantic tinted background (status pills, alert banners).
  static BoxDecoration softTint(Color color, {double alpha = 0.10, double radius = 12}) {
    return BoxDecoration(
      color: color.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: color.withValues(alpha: 0.30)),
    );
  }

  /// Thin horizontal progress track used across KPI / career cards.
  static BoxDecoration progressTrack({double radius = 999}) {
    return BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(radius),
    );
  }
}
