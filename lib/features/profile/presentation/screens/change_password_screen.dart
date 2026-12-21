import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/constants.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _formError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      final bool ok = await ref
          .read(profileMutationNotifierProvider.notifier)
          .changePassword(
            currentPassword: _currentController.text,
            password: _newController.text,
            passwordConfirmation: _confirmController.text,
          );
      if (!ok || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully.'),
          backgroundColor: AppColors.ink,
        ),
      );
      context.safePop(RouteNames.profile);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (e is AppException) {
          final Map<String, String> fieldErrors = e.fieldErrors;
          if (fieldErrors.containsKey('current_password')) {
            _formError = fieldErrors['current_password'];
          } else if (fieldErrors.containsKey('password') ||
              fieldErrors.containsKey('new_password')) {
            _formError =
                fieldErrors['password'] ?? fieldErrors['new_password'];
          } else {
            _formError = e.userFriendlyMessage;
          }
        } else {
          _formError = 'Could not change the password right now.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileMutationState mutation =
        ref.watch(profileMutationNotifierProvider).valueOrNull ??
            const ProfileMutationState();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.profile),
        ),
        title: Text(
          context.l10n.changePassword,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        maxWidth: 540,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(22), // 22 cards
            border: Border.all(color: context.cardBorderColor, width: 1),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Update Password',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Choose a strong password of at least '
                  '${AppConstants.minPasswordLength} characters.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 20),

                if (_formError != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _formError!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: AppColors.danger,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Current password
                _buildPasswordField(
                  controller: _currentController,
                  label: 'Current Password *',
                  obscure: _obscureCurrent,
                  onToggle: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Current password is required' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      final String email =
                          ref.read(authNotifierProvider).valueOrNull?.email ??
                              '';
                      showForgotPasswordDialog(
                        context,
                        initialEmail:
                            (email.contains('@') && !email.endsWith('@pigmi.local'))
                                ? email
                                : '',
                        closeButtonLabel:
                            context.bi('Done', 'ശരി'),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      context.bi(
                        'Forgot password? Send reset link to mail',
                        'പാസ്‌വേഡ് മറന്നോ? ഇമെയിലിലേക്ക് ലിങ്ക് അയക്കുക',
                      ),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.isDark
                            ? AppColors.accentLime
                            : AppColors.ink,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // New password
                _buildPasswordField(
                  controller: _newController,
                  label: 'New Password *',
                  obscure: _obscureNew,
                  onToggle: () => setState(() => _obscureNew = !_obscureNew),
                  validator: (v) {
                    if (v == null || v.length < AppConstants.minPasswordLength) {
                      return 'Must be at least ${AppConstants.minPasswordLength} characters';
                    }
                    if (v == _currentController.text) {
                      return 'New password must be different from current password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Confirm password
                _buildPasswordField(
                  controller: _confirmController,
                  label: 'Confirm New Password *',
                  obscure: _obscureConfirm,
                  onToggle: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  validator: (v) {
                    if (v != _newController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Action button (Lime bg)
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: mutation.isChangingPassword ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentLime,
                      foregroundColor: AppColors.ink,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18), // 18 buttons
                      ),
                    ),
                    child: mutation.isChangingPassword
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.ink,
                            ),
                          )
                        : const Text(
                            'Save New Password',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.ink,
                            ),
                          ),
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: context.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          style: TextStyle(
            fontFamily: 'Inter',
            color: context.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: TextStyle(
              fontFamily: 'Inter',
              color: context.textMuted,
              fontSize: 13,
            ),
            prefixIcon:
                Icon(Icons.lock_outline_rounded, color: context.textPrimary, size: 18),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: context.textMuted,
                size: 18,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: context.isDark ? const Color(0xFF0B1310) : AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
