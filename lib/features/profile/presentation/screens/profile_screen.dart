import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/profile/presentation/widgets/hierarchy_info_card.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';

/// Agent profile: read-only identity + hierarchy, editable name/email/photo,
/// theme switcher, change password entry point and logout.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  bool _initialised = false;
  XFile? _pendingImage;
  bool _removeImage = false;

  @override
  void dispose() {
    if (_initialised) {
      _nameController.dispose();
      _emailController.dispose();
    }
    super.dispose();
  }

  void _ensureControllers(AgentUser agent) {
    if (_initialised) return;
    _nameController = TextEditingController(text: agent.name);
    _emailController = TextEditingController(text: agent.email);
    _initialised = true;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file =
          await ImageUploadHelper.pickValidatedSquareImage(source: source);
      if (file == null) return;
      setState(() {
        _pendingImage = file;
        _removeImage = false;
      });
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is AppException ? error.userFriendlyMessage : 'Something went wrong.',
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      final bool ok = await ref
          .read(profileMutationNotifierProvider.notifier)
          .updateProfile(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            profileImage: _pendingImage,
            removeProfileImage: _removeImage,
          );
      if (!ok || !mounted) return;
      setState(() {
        _pendingImage = null;
        _removeImage = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } catch (e) {
      _showError(e);
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.isDark
                    ? const Color(0xFF374151)
                    : const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
              title: Text('Take a photo', style: TextStyle(color: context.textPrimary)),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: Text('Choose from gallery', style: TextStyle(color: context.textPrimary)),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_removeImage == false)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger),
                title: const Text('Remove photo',
                    style: TextStyle(color: AppColors.danger)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() {
                    _removeImage = true;
                    _pendingImage = null;
                  });
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    if (agent == null) {
      return Scaffold(
        backgroundColor: context.scaffoldBg,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    _ensureControllers(agent);

    final ProfileMutationState mutation =
        ref.watch(profileMutationNotifierProvider).valueOrNull ??
            const ProfileMutationState();

    final ThemeMode currentThemeMode = ref.watch(themeModeProvider);
    final bool isDark = currentThemeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.dashboard),
        ),
        title: Text(
          'Profile',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _IdentityHeader(
                  agent: agent,
                  pendingImage: _pendingImage,
                  removeImage: _removeImage,
                  onEditPhoto: _showImageSourceSheet,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassCard(
                    isDark: context.isDark,
                    background: context.cardBg,
                    borderColor: context.cardBorderColor,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'ACCOUNT DETAILS',
                        style: AppTypography.overline.copyWith(
                          color: context.textMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ReadOnlyField(label: 'Agent ID', value: agent.agentId),
                      _ReadOnlyField(label: 'Member Code', value: agent.memberCode),
                      _ReadOnlyField(label: 'Phone', value: agent.phone),
                      _ReadOnlyField(
                        label: 'Rank',
                        value: '${agent.rank.name} • Level ${agent.rank.level}',
                      ),
                      _ReadOnlyField(
                        label: 'Branch',
                        value: agent.isFreeField
                            ? 'Free Field (Cross-branch)'
                            : agent.branch!.name,
                      ),
                      _ReadOnlyField(
                        label: 'Joining Date',
                        value: DatePeriodUtils.formatDate(agent.joiningDate),
                      ),
                      if (agent.place != null && agent.place!.isNotEmpty)
                        _ReadOnlyField(label: 'Place', value: agent.place!),
                      if (agent.address != null && agent.address!.isNotEmpty)
                        _ReadOnlyField(
                          label: 'Address',
                          value: agent.address!,
                          last: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassCardLime(
                    isDark: context.isDark,
                    borderColor: context.isDark
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : AppColors.cardBorderLime,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'EDIT PROFILE',
                        style: AppTypography.overline.copyWith(
                          color: context.textMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        style: AppTypography.bodyLarge.copyWith(
                          color: context.textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Full name',
                          labelStyle: TextStyle(color: context.textSecondary),
                        ),
                        validator: (String? v) =>
                            (v == null || v.trim().length < 2)
                                ? 'Enter your full name'
                                : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        style: AppTypography.bodyLarge.copyWith(
                          color: context.textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Email',
                          labelStyle: TextStyle(color: context.textSecondary),
                        ),
                        validator: (String? v) {
                          final String value = (v ?? '').trim();
                          if (value.isEmpty) return 'Email is required';
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: mutation.isBusy ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: mutation.isUpdatingProfile
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_rounded, size: 18),
                        label: Text(
                          mutation.isUpdatingProfile ? 'Saving…' : 'Save Changes',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HierarchyInfoCard(agent: agent),
                const SizedBox(height: 16),
                // App Settings & Actions
                Container(
                  decoration: AppTheme.glassCard(
                    isDark: context.isDark,
                    background: context.cardBg,
                    borderColor: context.cardBorderColor,
                  ),
                  child: Column(
                    children: <Widget>[
                      SwitchListTile(
                        secondary: Icon(
                          isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: isDark ? const Color(0xFFFACC15) : AppColors.primary,
                        ),
                        title: Text(
                          'Dark Mode',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          isDark ? 'Using dark theme' : 'Using light theme',
                          style: AppTypography.caption.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
                        value: isDark,
                        activeThumbColor: AppColors.primary,
                        activeTrackColor: AppColors.primary.withValues(alpha: 0.35),
                        onChanged: (_) =>
                            ref.read(themeModeProvider.notifier).toggle(),
                      ),
                      Divider(height: 1, color: context.dividerColor),
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded,
                            color: AppColors.primary),
                        title: Text(
                          'Change Password',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Update your account password',
                          style: AppTypography.caption.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
                        trailing: Icon(Icons.chevron_right_rounded,
                            color: context.textMuted),
                        onTap: () => context.push(RouteNames.changePassword),
                      ),
                      Divider(height: 1, color: context.dividerColor),
                      ListTile(
                        leading: const Icon(Icons.logout_rounded,
                            color: AppColors.danger),
                        title: Text(
                          'Logout',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Sign out of your agent account',
                          style: AppTypography.caption.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
                        onTap: () =>
                            ref.read(authNotifierProvider.notifier).logout(),
                      ),
                    ],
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

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader({
    required this.agent,
    required this.pendingImage,
    required this.removeImage,
    required this.onEditPhoto,
  });

  final AgentUser agent;
  final XFile? pendingImage;
  final bool removeImage;
  final VoidCallback onEditPhoto;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? networkImage = (!removeImage &&
            (pendingImage == null) &&
            (agent.profileImageUrl?.isNotEmpty ?? false))
        ? NetworkImage(agent.profileImageUrl!)
        : null;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: AppTheme.glassCardLime(
        radius: 20,
        isDark: context.isDark,
        borderColor: context.isDark
            ? AppColors.primary.withValues(alpha: 0.3)
            : AppColors.cardBorderLime,
      ),
      child: Column(
        children: <Widget>[
          Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.isDark
                      ? const Color(0xFF132A1C)
                      : AppColors.oliveDark,
                  border: Border.all(color: AppColors.primary, width: 2.5),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: networkImage != null
                    ? Image(
                        image: networkImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _initials(),
                      )
                    : (pendingImage != null
                        ? Image.file(
                            File(pendingImage!.path),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _initials(),
                          )
                        : _initials()),
              ),
              GestureDetector(
                onTap: onEditPhoto,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.cardBg,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            agent.name,
            style: AppTypography.titleLarge.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: <Widget>[
              StatusBadge.agentStatus(agent.status),
              _MiniPill(text: agent.agentId),
              _MiniPill(text: agent.memberCode),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${agent.rank.name} • L${agent.rank.level}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: agent.isFreeField
                      ? AppColors.primary.withValues(alpha: 0.16)
                      : AppColors.info.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  agent.isFreeField ? 'Free Field' : agent.branch!.name,
                  style: AppTypography.caption.copyWith(
                    color:
                        agent.isFreeField ? AppColors.primary : AppColors.info,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _initials() {
    return Center(
      child: Text(
        agent.initials,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF16221C)
            : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          color: context.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppTypography.overline.copyWith(
              color: context.textMuted,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
