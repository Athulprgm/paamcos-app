import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/features/auth/providers/get_started_provider.dart';

/// Welcome / Get Started screen matching the Pristine Agro brand mockup.
///
/// Uses a fluid `SingleChildScrollView` + `IntrinsicHeight` layout so the
/// screen never overflows at compact viewport heights or large text scales,
/// while keeping the top photo, S-wave transition, floating squircle emblem,
/// and "Get Started" CTA cleanly proportioned.
class GetStartedScreen extends ConsumerStatefulWidget {
  const GetStartedScreen({super.key});

  @override
  ConsumerState<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends ConsumerState<GetStartedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _onGetStartedPressed() {
    HapticFeedback.selectionClick();
    unawaited(ref.read(getStartedNotifierProvider.notifier).markCompleted());
    context.go(RouteNames.login);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color sheetBg = isDark ? AppColors.agroBgDark : AppColors.bg;
    final Color titleColor = isDark ? Colors.white : AppColors.ink;
    final Color subColor =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color pillBg =
        isDark ? const Color(0xFF1C2722) : AppColors.softLimeTint;
    final Color pillText =
        isDark ? AppColors.accentLime : AppColors.ink;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: sheetBg,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: sheetBg,
        body: FadeTransition(
          opacity: _fadeAnim,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double screenH = constraints.maxHeight;
              final double topInset = MediaQuery.paddingOf(context).top;
              final double bottomInset = MediaQuery.paddingOf(context).bottom;
              final double bottomReserve = 48.0 + bottomInset;
              // Rule of Thirds: Top 1/3 backdrop, 2/3 bottom content sheet
              final double waveTop =
                  (screenH * 0.33).clamp(180.0, 360.0);
              final double topPhotoH = waveTop + 86;

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: screenH),
                  child: IntrinsicHeight(
                    child: Stack(
                      children: <Widget>[
                        // 1. Edge-to-edge Top Landscape Backdrop (no side borders)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: topPhotoH,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              Image.asset(
                                'assets/images/welcome_fields.jpg',
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) => Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: <Color>[
                                        Color(0xFF0F361E),
                                        Color(0xFF15803D),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      Colors.black.withValues(alpha: 0.18),
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.16),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 2. Top-right Theme Switcher
                        Positioned(
                          top: topInset + 12,
                          right: 16,
                          child: _ThemePillToggle(
                            isDark: isDark,
                            onToggle: () {
                              HapticFeedback.selectionClick();
                              ref.read(themeModeProvider.notifier).toggle();
                            },
                          ),
                        ),

                        // 3. Flow-driven S-Wave Sheet + Content (zero overflow)
                        Column(
                          children: <Widget>[
                            SizedBox(height: waveTop),
                            Expanded(
                              child: SlideTransition(
                                position: _slideAnim,
                                child: Stack(
                                  children: <Widget>[
                                    // S-wave sheet background
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: _SWaveSheetPainter(
                                          sheetColor: sheetBg,
                                          isDark: isDark,
                                        ),
                                      ),
                                    ),

                                    // Subtle bottom organic green waves
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      height: 52,
                                      child: CustomPaint(
                                        painter: _BottomWavesPainter(
                                          isDark: isDark,
                                        ),
                                      ),
                                    ),

                                    // Foreground Content (compact centered width)
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        38,
                                        6,
                                        38,
                                        bottomReserve,
                                      ),
                                      child: Center(
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 290,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: <Widget>[
                                              // Borderless Logo Medallion
                                              const Center(
                                                child: _LogoMedallion(),
                                              ),
                                              const SizedBox(height: 14),

                                              // Brand Title
                                              Semantics(
                                                header: true,
                                                child: Text(
                                                  'Pristine Agro & Allied',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily: 'Space Grotesk',
                                                    fontSize: 23,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: -0.6,
                                                    height: 1.15,
                                                    color: titleColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),

                                              // Soft Lime Pill Subtitle
                                              Center(
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 14,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: pillBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            999),
                                                  ),
                                                  child: Text(
                                                    context.l10n.fieldAgentPortal,
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: pillText,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 10),

                                              // Centered Description
                                              Text(
                                                context.l10n.welcomeMessage,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 13,
                                                  height: 1.45,
                                                  color: subColor,
                                                ),
                                              ),
                                              const Spacer(),
                                              const SizedBox(height: 14),

                                              // Gradient Green Pill CTA
                                              _GradientGetStartedButton(
                                                onPressed:
                                                    _onGetStartedPressed,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LogoMedallion extends StatelessWidget {
  const _LogoMedallion();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2),
      child: const ExcludeSemantics(
        child: PristineEmblemLogo(size: 68),
      ),
    );
  }
}

class _GradientGetStartedButton extends StatelessWidget {
  const _GradientGetStartedButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: <Color>[
            AppColors.accentLime,
            Color(0xFFB48E22),
            Color(0xFF0A4D24),
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.accentLime.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(25),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          splashColor: Colors.white.withValues(alpha: 0.18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 5, 7, 5),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 26),
                      child: Text(
                        context.l10n.getStarted,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Color(0xFF1A7A26),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SWaveSheetPainter extends CustomPainter {
  const _SWaveSheetPainter({
    required this.sheetColor,
    required this.isDark,
  });

  final Color sheetColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Outer translucent mint / lime ribbon wave behind the main sheet
    final Path backWave = Path()
      ..moveTo(0, 50)
      ..cubicTo(w * 0.14, 14, w * 0.28, 12, w * 0.44, 32)
      ..cubicTo(w * 0.62, 50, w * 0.78, 0, w, 10)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final Paint backPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: isDark
            ? <Color>[
                const Color(0xFF1F4229).withValues(alpha: 0.85),
                const Color(0xFF66B926).withValues(alpha: 0.78),
              ]
            : <Color>[
                const Color(0xFFE5F6CC).withValues(alpha: 0.94),
                const Color(0xFFA3E838).withValues(alpha: 0.95),
                const Color(0xFF6CC41E).withValues(alpha: 0.95),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, 68));
    canvas.drawPath(backWave, backPaint);

    // Main foreground S-wave sheet (cradles the center logo medallion)
    final Path mainWave = Path()
      ..moveTo(0, 62)
      ..cubicTo(w * 0.15, 24, w * 0.29, 24, w * 0.45, 44)
      ..cubicTo(w * 0.63, 62, w * 0.79, 12, w, 22)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(
      mainWave,
      Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
      14,
      false,
    );

    final Paint mainPaint = Paint()..color = sheetColor;
    canvas.drawPath(mainWave, mainPaint);
  }

  @override
  bool shouldRepaint(covariant _SWaveSheetPainter oldDelegate) =>
      oldDelegate.sheetColor != sheetColor || oldDelegate.isDark != isDark;
}

class _BottomWavesPainter extends CustomPainter {
  const _BottomWavesPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Soft back wave rising slightly on the left
    final Path softWave = Path()
      ..moveTo(0, h * 0.24)
      ..cubicTo(w * 0.25, h * 0.04, w * 0.48, h * 0.56, w * 0.78, h * 0.48)
      ..cubicTo(w * 0.90, h * 0.45, w * 0.96, h * 0.34, w, h * 0.26)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final Paint softPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: isDark
            ? <Color>[
                const Color(0xFF193822).withValues(alpha: 0.70),
                const Color(0xFF285933).withValues(alpha: 0.60),
              ]
            : <Color>[
                const Color(0xFFD9F3AC).withValues(alpha: 0.72),
                const Color(0xFFBCEB68).withValues(alpha: 0.65),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(softWave, softPaint);

    // Front vibrant lime-to-green wave rising on the right
    final Path frontWave = Path()
      ..moveTo(0, h * 0.88)
      ..cubicTo(w * 0.26, h * 0.96, w * 0.54, h * 0.52, w * 0.82, h * 0.34)
      ..cubicTo(w * 0.91, h * 0.28, w * 0.96, h * 0.24, w, h * 0.22)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final Paint frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: isDark
            ? <Color>[
                const Color(0xFF3E8C1F).withValues(alpha: 0.75),
                const Color(0xFF226925).withValues(alpha: 0.90),
              ]
            : const <Color>[
                Color(0xFFD4AF37),
                Color(0xFF66C923),
                Color(0xFF288926),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(frontWave, frontPaint);
  }

  @override
  bool shouldRepaint(covariant _BottomWavesPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _ThemePillToggle extends StatelessWidget {
  const _ThemePillToggle({
    required this.isDark,
    required this.onToggle,
  });

  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: GestureDetector(
        onTap: onToggle,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 36,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.36),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: !isDark
                          ? const Color(0xFFD4AF37)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.light_mode_rounded,
                          size: 15,
                          color: !isDark
                              ? const Color(0xFF0D1912)
                              : Colors.white70,
                        ),
                        if (!isDark) ...<Widget>[
                          const SizedBox(width: 4),
                          const Text(
                            'Light',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0D1912),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isDark ? const Color(0xFFD4AF37) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.dark_mode_rounded,
                          size: 15,
                          color:
                              isDark ? const Color(0xFF0D1912) : Colors.white70,
                        ),
                        if (isDark) ...<Widget>[
                          const SizedBox(width: 4),
                          const Text(
                            'Dark',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0D1912),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
