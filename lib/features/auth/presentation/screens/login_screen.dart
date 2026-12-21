import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// Pixel-perfect modern fintech login screen for Pristine Agro matching official spec.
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
      final AppException mapped = ApiErrorMapper.fromObject(e);
      setState(() {
        _errorBanner = mapped.userFriendlyMessage;
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onForgotPassword() {
    final String currentText = _identifierController.text.trim();
    final String initialEmail =
        (currentText.contains('@') && currentText.contains('.'))
            ? currentText
            : '';

    showForgotPasswordDialog(
      context,
      initialEmail: initialEmail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool isDark = themeMode == ThemeMode.dark;
    final Color sheetBg =
        isDark ? AppColors.agroBgDark : AppColors.bg;
    final Color textColor =
        isDark ? Colors.white : AppColors.ink;
    final Color subColor =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg =
        isDark ? AppColors.cardDark : Colors.white;
    final Color borderColor =
        isDark ? const Color(0xFF1C2722) : AppColors.border;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: sheetBg,
        body: FadeTransition(
          opacity: _fadeAnim,
          child: ResponsiveLayout.constrainWidth(
            context,
            maxWidth: 540,
            child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double screenH = constraints.maxHeight;
              // Rule of Thirds: Top 1/3 for brand hero, 2/3 for interactive form
              final double bannerH = (screenH * 0.33).clamp(210.0, 320.0);

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: screenH),
                  child: IntrinsicHeight(
                    child: Column(
                      children: <Widget>[
                        // 1. Top Section: Nature Landscape + Pristine Brand Header
                        SizedBox(
                          height: bannerH,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              Image.asset(
                                'assets/images/pristine_banner.jpg',
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (_, __, ___) => Container(
                                  color: const Color(0xFF0F361E),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      Colors.black.withValues(alpha: 0.15),
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.15),
                                    ],
                                  ),
                                ),
                              ),

                              // Dual-State Theme Mode Toggle Switch
                              Positioned(
                                top: MediaQuery.paddingOf(context).top + 12,
                                right: 16,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    ref.read(themeModeProvider.notifier).toggle();
                                  },
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.25),
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        // Light Mode option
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
                                        // Dark Mode option
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFFD4AF37)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.dark_mode_rounded,
                                                size: 15,
                                                color: isDark
                                                    ? const Color(0xFF0D1912)
                                                    : Colors.white70,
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
                            ],
                          ),
                        ),

                        // 2. Bottom Sheet: Light Cream Card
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
                                    color:
                                        Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 24,
                                    offset: const Offset(0, -8),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.fromLTRB(
                                28,
                                24,
                                28,
                                MediaQuery.paddingOf(context).bottom + 24,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    // Title & Subtitle
                                    Text(
                                      context.l10n.login,
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: textColor,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      context.bi(
                                        'Welcome back! Please enter your agent credentials.',
                                        'തിരികെ സ്വാഗതം! നിങ്ങളുടെ ഏജന്റ് വിവരങ്ങൾ നൽകുക.',
                                      ),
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
                                          color: Colors.red.shade50,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: Colors.red.shade200,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const Icon(
                                              Icons.error_outline_rounded,
                                              color: Colors.red,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _errorBanner!,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: Colors.red,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],

                                    // Field 1: Email / Agent ID
                                    Text(
                                      context.bi(
                                        'Email / Agent ID',
                                        'ഇമെയിൽ / ഏജന്റ് ഐഡി',
                                      ),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: subColor,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _identifierController,
                                      focusNode: _identifierFocus,
                                      textInputAction: TextInputAction.next,
                                      keyboardType: TextInputType.emailAddress,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 14.5,
                                      ),
                                      onFieldSubmitted: (_) =>
                                          _passwordFocus.requestFocus(),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: 'e.g. AG-2026-004 or email',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: 13.5,
                                        ),
                                        prefixIcon: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Icon(
                                            Icons.person_outline_rounded,
                                            size: 20,
                                            color: Color(0xFF374151),
                                          ),
                                        ),
                                        prefixIconConstraints:
                                            const BoxConstraints(minWidth: 48),
                                        filled: true,
                                        fillColor: inputBg,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 14,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: borderColor,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: borderColor,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: isDark
                                                ? AppColors.accentLime
                                                : AppColors.ink,
                                            width: 1.8,
                                          ),
                                        ),
                                      ),
                                      validator: (String? v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? context.bi(
                                                  'Please enter your ID',
                                                  'ദയവായി നിങ്ങളുടെ ഐഡി നൽകുക',
                                                )
                                              : null,
                                    ),
                                    const SizedBox(height: 16),

                                    // Field 2: Password
                                    Text(
                                      context.l10n.password,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: subColor,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 14.5,
                                      ),
                                      onFieldSubmitted: (_) => _submit(),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: '••••••••',
                                        hintStyle: TextStyle(
                                          color: isDark
                                              ? const Color(0xFF6B8074)
                                              : const Color(0xFF9CA3AF),
                                          fontSize: 14,
                                        ),
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Icon(
                                            Icons.lock_outline_rounded,
                                            size: 20,
                                            color: subColor,
                                          ),
                                        ),
                                        prefixIconConstraints:
                                            const BoxConstraints(minWidth: 48),
                                        suffixIcon: IconButton(
                                          onPressed: () => setState(() =>
                                              _obscurePassword =
                                                  !_obscurePassword),
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            size: 20,
                                            color: subColor,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: inputBg,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 14,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: borderColor,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: borderColor,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          borderSide: BorderSide(
                                            color: isDark
                                                ? AppColors.accentLime
                                                : AppColors.ink,
                                            width: 1.8,
                                          ),
                                        ),
                                      ),
                                      validator: (String? v) =>
                                          (v == null || v.isEmpty)
                                              ? context.bi(
                                                  'Please enter your password',
                                                  'ദയവായി നിങ്ങളുടെ പാസ്‌വേഡ് നൽകുക',
                                                )
                                              : null,
                                    ),
                                    const SizedBox(height: 14),

                                    // Checkbox & Forgot Password Row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Flexible(
                                          child: InkWell(
                                            onTap: () => setState(() =>
                                                _rememberMe = !_rememberMe),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 180,
                                                  ),
                                                  width: 20,
                                                  height: 20,
                                                  decoration: BoxDecoration(
                                                    color: _rememberMe
                                                        ? textColor
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: textColor,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: _rememberMe
                                                      ? const Icon(
                                                          Icons.check_rounded,
                                                          size: 14,
                                                          color: Colors.white,
                                                        )
                                                      : null,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    context.bi(
                                                      'Remember me',
                                                      'എന്നെ ഓർക്കുക',
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: textColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        InkWell(
                                          onTap: _onForgotPassword,
                                          child: Text(
                                            context.bi(
                                              'Forgot password?',
                                              'പാസ്‌വേഡ് മറന്നോ?',
                                            ),
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: textColor,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),

                                    // Full-Width Lime Green Pill Button ("Login now →")
                                    SizedBox(
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed:
                                            _submitting ? null : _submit,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFD4AF37),
                                          foregroundColor:
                                              const Color(0xFF0D1912),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(26),
                                          ),
                                        ),
                                        child: _submitting
                                            ? const SizedBox(
                                                width: 22,
                                                height: 22,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.2,
                                                  color: Color(0xFF0D1912),
                                                ),
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: <Widget>[
                                                  Text(
                                                    context.bi(
                                                      'Login now',
                                                      'ഇപ്പോൾ ലോഗിൻ ചെയ്യുക',
                                                    ),
                                                    style: const TextStyle(
                                                      fontSize: 16.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Color(0xFF0D1912),
                                                      letterSpacing: 0.2,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 20,
                                                    color: Color(0xFF0D1912),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                    const Spacer(),

                                    // Legal Footer
                                    Center(
                                      child: Column(
                                        children: <Widget>[
                                          Text(
                                            '© 2026 Pristine Agro & Allied MSCS · MSCS/CR/1725/2026',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: subColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            context.bi(
                                              'Terms of Service & Privacy Policy',
                                              'സേവന നിബന്ധനകളും സ്വകാര്യതാ നയവും',
                                            ),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: subColor,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
      ),
    );
  }
}
