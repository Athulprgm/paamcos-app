import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// Clean, fully responsive modern fintech login screen for Pristine Agro.
///
/// Responsive Breakpoints:
/// - Mobile: < 640px (natural full-height scrolling with overlapping bottom sheet)
/// - Tablet: 640px - 1023px (centered restrained mobile app shell on agro background)
/// - Desktop: >= 1024px (balanced 2-column corporate split screen)
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _identifierFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _submitting = false;
  String? _errorBanner;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorBanner = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      await ref.read(authNotifierProvider.notifier).login(
            identifier: _identifierController.text.trim(),
            password: _passwordController.text,
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorBanner = e is AppException
            ? e.userFriendlyMessage
            : 'Unable to sign in right now. Please verify your credentials and try again.';
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _fillDemo(String identifier, String password) {
    setState(() {
      _identifierController.text = identifier;
      _passwordController.text = password;
      _errorBanner = null;
    });
  }

  void _onForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_reset_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Reset Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          content: Text(
            'For security, agent credentials are reset directly by your Pristine Branch Manager or District Supervisor. Please contact your branch administrator.',
            style: TextStyle(
              fontSize: 13.5,
              color: isDark ? const Color(0xFFA0B5AA) : AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Got It'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: isDark ? AppColors.agroBgDark : AppColors.agroBgLight,
        body: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth >= 1024) {
              return _buildDesktopLayout(context, isDark, constraints);
            } else if (constraints.maxWidth >= 640) {
              return _buildTabletLayout(context, isDark, constraints);
            } else {
              return _buildMobileLayout(context, isDark, constraints);
            }
          },
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. MOBILE LAYOUT (< 640px)
  // Normal, fluid, scrollable single-column layout with 45vh banner & overlap
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildMobileLayout(
    BuildContext context,
    bool isDark,
    BoxConstraints constraints,
  ) {
    final double screenH = constraints.maxHeight;
    // Exactly 45% of screen height, clamped to sane range for landscape/keyboard
    final double headerH = (screenH * 0.45).clamp(240.0, 420.0);
    final Color sheetBg = isDark ? AppColors.cardDark : AppColors.cardLight;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: screenH),
          child: IntrinsicHeight(
            child: Column(
              children: <Widget>[
                // Top Header (45% of screen height) with nature photo banner
                SizedBox(
                  height: headerH,
                  width: double.infinity,
                  child: _BannerHeader(
                    height: headerH,
                    isDark: isDark,
                    onToggleTheme: () =>
                        ref.read(themeModeProvider.notifier).toggle(),
                  ),
                ),

                // Bottom Sheet: Overlaps cover image by 32px (-mt-8)
                // Has border-radius-top: 32px, border-radius-bottom: 0, border-bottom: none
                Expanded(
                  child: Transform.translate(
                    offset: const Offset(0, -32),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: sheetBg,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.45 : 0.12,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, -8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.fromLTRB(
                        24,
                        14,
                        24,
                        MediaQuery.paddingOf(context).bottom + 24,
                      ),
                      child: _buildFormContent(isDark: isDark, isDesktop: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. TABLET LAYOUT (640px - 1023px)
  // Restrained to centered mobile app shell (max-w-md), sharing exact banner width
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTabletLayout(
    BuildContext context,
    bool isDark,
    BoxConstraints constraints,
  ) {
    final double screenH = constraints.maxHeight;
    final double headerH = (screenH * 0.42).clamp(260.0, 380.0);
    final Color sheetBg = isDark ? AppColors.cardDark : AppColors.cardLight;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark ? const Color(0xFF1E2E25) : const Color(0x2615803D),
              width: 1.2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.10),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Banner Header sharing exact same container width
              SizedBox(
                height: headerH,
                width: double.infinity,
                child: _BannerHeader(
                  height: headerH,
                  isDark: isDark,
                  onToggleTheme: () =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
              ),

              // Bottom Sheet overlapping by 32px
              Transform.translate(
                offset: const Offset(0, -32),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: sheetBg,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.40 : 0.10,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(28, 14, 28, 28),
                  child: _buildFormContent(isDark: isDark, isDesktop: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. DESKTOP LAYOUT (>= 1024px)
  // Balanced 2-column corporate split screen
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildDesktopLayout(
    BuildContext context,
    bool isDark,
    BoxConstraints constraints,
  ) {
    return Row(
      children: <Widget>[
        // Left Column: Forest green gradient + concentric line artwork + showcase
        Expanded(
          flex: 6,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFF0F361E),
                  Color(0xFF14532D),
                  Color(0xFF15803D),
                ],
              ),
            ),
            child: Stack(
              children: <Widget>[
                // Subtle concentric line artwork
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ConcentricArtworkPainter(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),

                // Left Column Content
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 52,
                      vertical: 40,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          // Company Status Pill Badge
                          _FrostedPillChip(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Flexible(
                                  child: Text(
                                    'Govt. Registered Multi-State Co-op • MSCS/CR/1725/2026',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Framed Showcase Card of Banner Photo
                          Container(
                            constraints: const BoxConstraints(
                              maxWidth: 380,
                              maxHeight: 240,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 32,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                                width: 2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                Image.asset(
                                  'assets/images/pristine_banner.jpg',
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  errorBuilder: (_, __, ___) =>
                                      _buildFallbackBanner(),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.40),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Bold Headline
                          const Text(
                            'Log in to stay on top of your deposits and commissions',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.25,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Empowering Pristine field agents with real-time deposit tracking, instant tiered commissions, and digital member onboarding.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 2 Frosted Glass Feature Cards
                          const Row(
                            children: <Widget>[
                              Expanded(
                                child: _FeatureCard(
                                  icon: Icons.auto_graph_rounded,
                                  title: 'Real-Time Commissions',
                                  description:
                                      'Instant tiered calculations for recurring & fixed deposits.',
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: _FeatureCard(
                                  icon: Icons.verified_user_rounded,
                                  title: 'Digital Onboarding',
                                  description:
                                      'Aadhaar KYC validation and instant passbook updates.',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),

                          // Copyright Footer
                          Text(
                            '© 2026 Pristine Agro and Allied Multistate Cooperative Society Ltd.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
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

        // Right Column: Centered Standalone Login Card with Desktop Nav
        Expanded(
          flex: 5,
          child: Container(
            color: isDark ? AppColors.agroBgDark : AppColors.agroBgLight,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
            child: Column(
              children: <Widget>[
                // Top Desktop Nav (Logo & Theme Switcher)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: <Color>[
                                AppColors.primary,
                                AppColors.accent,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.eco_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'PRISTINE AGRO',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : AppColors.greenDark,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'Agent Portal',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? const Color(0xFFA0B5AA)
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Theme Switcher Button
                    _ThemeToggleButton(
                      isDark: isDark,
                      onToggle: () =>
                          ref.read(themeModeProvider.notifier).toggle(),
                    ),
                  ],
                ),
                const Spacer(),

                // Standalone Login Card: all 4 corners rounded (border-radius: 28px)
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 440),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.cardLight,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF1E2E25)
                            : const Color(0x2615803D),
                        width: 1.4,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.40 : 0.08,
                          ),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
                    child: _buildFormContent(isDark: isDark, isDesktop: true),
                  ),
                ),
                const Spacer(),

                // Security Note
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.lock_rounded,
                      size: 13,
                      color: isDark
                          ? const Color(0xFF6B8074)
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Protected by 256-bit bank-grade encryption',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? const Color(0xFF6B8074)
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // COMMON FORM CONTENT (Mobile, Tablet, Desktop)
  // Clean, standard, high-readability form
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildFormContent({required bool isDark, required bool isDesktop}) {
    final Color textColor = isDark ? Colors.white : AppColors.textPrimary;
    final Color subColor =
        isDark ? const Color(0xFFA0B5AA) : AppColors.textSecondary;
    final Color inputFill =
        isDark ? const Color(0xFF16221C) : const Color(0xFFF9FAFB);
    final Color inputBorder =
        isDark ? const Color(0xFF1E2E25) : const Color(0x2615803D);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Centered grey drag handle pill for sheet
          if (!isDesktop) ...<Widget>[
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF374151)
                      : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Title & Subtitle
          Text(
            'Login',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Welcome Back! Please enter your agent credentials.',
            style: TextStyle(
              fontSize: 13.5,
              color: subColor,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),

          // Error Banner
          if (_errorBanner != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorBanner!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.danger,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Input 1: 50px Pill Email / Agent ID Field
          Text(
            'Email / Agent ID',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: subColor,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _identifierController,
            focusNode: _identifierFocus,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: textColor, fontSize: 14.5),
            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'e.g. AG-2026-004 or email',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF52665B) : AppColors.textMuted,
                fontSize: 13.5,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 48),
              filled: true,
              fillColor: inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: inputBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.8,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(
                  color: AppColors.danger,
                  width: 1.8,
                ),
              ),
            ),
            validator: (String? v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter your ID' : null,
          ),
          const SizedBox(height: 16),

          // Input 2: 50px Pill Password Field with Eye Toggle
          Text(
            'Password',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: subColor,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            style: TextStyle(color: textColor, fontSize: 14.5),
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              isDense: true,
              hintText: '••••••••',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF52665B) : AppColors.textMuted,
                fontSize: 14,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 48),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: subColor,
                ),
                splashRadius: 20,
              ),
              filled: true,
              fillColor: inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: inputBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide(color: inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.8,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(
                  color: AppColors.danger,
                  width: 1.8,
                ),
              ),
            ),
            validator: (String? v) =>
                (v == null || v.isEmpty) ? 'Please enter your password' : null,
          ),
          const SizedBox(height: 12),

          // Row with Rounded Green Checkbox "Remember Me" and "Forgot password?"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: InkWell(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: _rememberMe
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: _rememberMe
                                  ? AppColors.primary
                                  : (isDark
                                      ? const Color(0xFF334A3E)
                                      : const Color(0xFFD1D5DB)),
                              width: 1.6,
                            ),
                          ),
                          child: _rememberMe
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Remember Me',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _onForgotPassword,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Full-Width Emerald Green Gradient Pill Button ("Login Now")
          SizedBox(
            height: 50,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: <Color>[
                    AppColors.greenDark,
                    AppColors.primary,
                    AppColors.accent,
                  ],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            'Login Now',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Demo Credentials (Mock mode quick-fill)
          if (kUseMockApi) ...<Widget>[
            _DemoCredentialsRow(onFill: _fillDemo, isDark: isDark),
            const SizedBox(height: 18),
          ],

          // Legal Footer
          Center(
            child: Text(
              '© 2026 Pristine Agro & Allied MSCS • MSCS/CR/1725/2026\nTerms of Service & Privacy Policy',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? const Color(0xFF6B8074) : AppColors.textMuted,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF0F361E),
            Color(0xFF14532D),
            Color(0xFF15803D),
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.eco_rounded, color: Colors.white54, size: 64),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BANNER HEADER FOR MOBILE & TABLET (Exact 45% Height + Frosted Chips)
// ─────────────────────────────────────────────────────────────────────────────
class _BannerHeader extends StatelessWidget {
  const _BannerHeader({
    required this.height,
    required this.isDark,
    required this.onToggleTheme,
  });

  final double height;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Nature landscape banner image
          Image.asset(
            'assets/images/pristine_banner.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, __, ___) => Container(
              color: AppColors.greenDark,
              child: const Center(
                child: Icon(Icons.eco_rounded, color: Colors.white, size: 64),
              ),
            ),
          ),

          // Subtle gradient scrim for text contrast
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.35),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.25),
                ],
              ),
            ),
          ),

          // Top Safe Area Navigation with Frosted Glass Chips
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Company Badge Frosted Pill
                  _FrostedPillChip(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.eco_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Pristine Agro',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Dark/Light Theme Toggle Pill Chip
                  _FrostedPillChip(
                    onTap: onToggleTheme,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          size: 14,
                          color: isDark ? const Color(0xFFFBBF24) : Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isDark ? 'Light' : 'Dark',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FROSTED GLASS PILL CHIP (backdrop-blur-md bg-black/40 text-white)
// ─────────────────────────────────────────────────────────────────────────────
class _FrostedPillChip extends StatelessWidget {
  const _FrostedPillChip({
    required this.child,
    this.onTap,
  });

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.40),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME TOGGLE BUTTON (DESKTOP)
// ─────────────────────────────────────────────────────────────────────────────
class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({
    required this.isDark,
    required this.onToggle,
  });

  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2E25) : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF334A3E) : const Color(0x3315803D),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 15,
              color: isDark ? const Color(0xFFFBBF24) : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              isDark ? 'Light Mode' : 'Dark Mode',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DESKTOP FEATURE HIGHLIGHT CARD
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.80),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CONCENTRIC LINE ARTWORK PAINTER (Subtle background linework on Desktop)
// ─────────────────────────────────────────────────────────────────────────────
class _ConcentricArtworkPainter extends CustomPainter {
  const _ConcentricArtworkPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final Offset center1 = Offset(size.width * 0.88, size.height * 0.20);
    for (double r = 60; r < size.width * 1.5; r += 75) {
      canvas.drawCircle(center1, r, paint);
    }

    final Offset center2 = Offset(size.width * 0.10, size.height * 0.88);
    for (double r = 80; r < size.width; r += 90) {
      canvas.drawCircle(center2, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricArtworkPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
// DEMO CREDENTIALS QUICK FILL ROW (Mock Mode)
// ─────────────────────────────────────────────────────────────────────────────
class _DemoCredentialsRow extends StatelessWidget {
  const _DemoCredentialsRow({
    required this.onFill,
    required this.isDark,
  });

  final void Function(String identifier, String password) onFill;
  final bool isDark;

  static const List<(String, String, String, Color)> _credentials =
      <(String, String, String, Color)>[
    ('Active', 'AG-2026-004', 'active123', AppColors.success),
    ('Pending', 'AG-2026-009', 'pending123', AppColors.warning),
    ('Inactive', 'AG-2026-012', 'inactive123', AppColors.danger),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Divider(
                color: isDark ? const Color(0xFF1E2E25) : AppColors.divider,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'QUICK DEMO ACCOUNTS',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF6B8074) : AppColors.textMuted,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: isDark ? const Color(0xFF1E2E25) : AppColors.divider,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (final (String label, String id, String pw, Color color)
                in _credentials)
              InkWell(
                onTap: () => onFill(id, pw),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.15 : 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: color.withValues(alpha: isDark ? 0.40 : 0.30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$label ($id)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
