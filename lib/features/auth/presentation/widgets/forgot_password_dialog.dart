import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// Opens the Forgot Password dialog prefilled with [initialEmail] if valid.
Future<void> showForgotPasswordDialog(
  BuildContext context, {
  String initialEmail = '',
  String? closeButtonLabel,
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext ctx) {
      return ForgotPasswordDialog(
        initialEmail: initialEmail,
        closeButtonLabel: closeButtonLabel,
      );
    },
  );
}

/// Dialog that validates the user's email and dispatches a password reset link
/// via `POST /api/v1/agent/auth/forgot-password`.
class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({
    super.key,
    this.initialEmail = '',
    this.closeButtonLabel,
  });

  final String initialEmail;
  final String? closeButtonLabel;

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _sending = false;
  bool _sentSuccess = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    if (_sending) return;
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _sending = true);
    try {
      final String email = _emailController.text.trim();
      final String message = await ref
          .read(authNotifierProvider.notifier)
          .sendForgotPasswordEmail(email);
      if (mounted) {
        setState(() {
          _sending = false;
          _sentSuccess = true;
          _successMessage = message.trim().isNotEmpty ? message.trim() : null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final AppException mapped = ApiErrorMapper.fromObject(e);
      setState(() {
        _sending = false;
        _errorMessage = mapped.userFriendlyMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool isDark = themeMode == ThemeMode.dark;
    final Color bgColor =
        isDark ? const Color(0xFF14211A) : const Color(0xFFF5F3EC);
    final Color textColor = isDark ? Colors.white : const Color(0xFF0D1912);
    final Color subColor =
        isDark ? const Color(0xFF9AA8A2) : const Color(0xFF52665B);
    final Color inputBg = isDark ? const Color(0xFF1C2722) : Colors.white;
    final Color borderColor =
        isDark ? const Color(0xFF2C3E35) : AppColors.border;

    return AlertDialog(
      backgroundColor: bgColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SizedBox(
            width: double.maxFinite,
            child: _sentSuccess
                ? _buildSuccessView(context, textColor, subColor)
                : _buildFormView(
                    context,
                    textColor,
                    subColor,
                    inputBg,
                    borderColor,
                    isDark,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(
    BuildContext context,
    Color textColor,
    Color subColor,
    Color inputBg,
    Color borderColor,
    bool isDark,
  ) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: Color(0xFFD4AF37),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi('Reset Password', 'പാസ്‌വേഡ് റീസെറ്റ് ചെയ്യുക'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.bi(
                        'Send password reset link to mail',
                        'ഇമെയിലിലേക്ക് പാസ്‌വേഡ് റീസെറ്റ് ലിങ്ക് അയക്കുക',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            context.bi(
              'Enter your registered email address below and we will send you a password reset link.',
              'നിങ്ങളുടെ രജിസ്റ്റർ ചെയ്ത ഇമെയിൽ അഡ്രസ്സ് നൽകുക. ഞങ്ങൾ റീസെറ്റ് ലിങ്ക് അയച്ചുതരുന്നതാണ്.',
            ),
            style: TextStyle(
              fontSize: 13,
              color: subColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          if (_errorMessage != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
            onFieldSubmitted: (_) => _sendLink(),
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'e.g. agent@pristineagro.com',
              hintStyle:
                  const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
              prefixIcon: Icon(Icons.email_outlined, size: 20, color: subColor),
              filled: true,
              fillColor: inputBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: isDark ? AppColors.accentLime : AppColors.ink,
                  width: 1.8,
                ),
              ),
            ),
            validator: (String? v) {
              final String val = v?.trim() ?? '';
              if (val.isEmpty) {
                return context.bi(
                  'Please enter your email address',
                  'ദയവായി നിങ്ങളുടെ ഇമെയിൽ അഡ്രസ്സ് നൽകുക',
                );
              }
              if (!_emailPattern.hasMatch(val)) {
                return context.bi(
                  'Please enter a valid email address',
                  'സാധുവായ ഇമെയിൽ അഡ്രസ്സ് നൽകുക',
                );
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Flexible(
                child: TextButton(
                  onPressed: _sending ? null : () => Navigator.of(context).pop(),
                  child: Text(
                    context.bi('Cancel', 'റദ്ദാക്കുക'),
                    style: TextStyle(
                      color: subColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: ElevatedButton(
                  onPressed: _sending ? null : _sendLink,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: const Color(0xFF0D1912),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0D1912),
                          ),
                        )
                      : Text(
                          context.bi('Send Reset Link', 'ലിങ്ക് അയക്കുക'),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(
    BuildContext context,
    Color textColor,
    Color subColor,
  ) {
    final String email = _emailController.text.trim();
    final String description = _successMessage ??
        context.bi(
          'We have sent a new password reset link to $email. Please check your email inbox to reset your password.',
          'ഞങ്ങൾ $email എന്ന ഇമെയിലിലേക്ക് പുതിയ പാസ്‌വേഡ് റീസെറ്റ് ലിങ്ക് അയച്ചിട്ടുണ്ട്. ഇൻബോക്സ് പരിശോധിക്കുക.',
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            color: Color(0xFFD4AF37),
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.bi('Reset Link Sent!', 'റീസെറ്റ് ലിങ്ക് അയച്ചു!'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: subColor,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D1912),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              widget.closeButtonLabel ??
                  context.bi('Back to Login', 'ലോഗിനിലേക്ക് മടങ്ങുക'),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
