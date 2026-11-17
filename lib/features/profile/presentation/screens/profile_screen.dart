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
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';
import 'package:multicred_agent/features/profile/presentation/widgets/hierarchy_info_card.dart';

/// Agent profile: read-only identity + hierarchy, editable name/email/photo,
/// change password entry point and logout.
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
    _nameController.dispose();
    _emailController.dispose();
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
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_removeImage == false)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger),
                title: const Text('Remove photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() {
                    _removeImage = true;
                    _pendingImage = null;
                  });
                },
              ),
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
      return const Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    _ensureControllers(agent);

    final ProfileMutationState mutation =
        ref.watch(profileMutationNotifierProvider).valueOrNull ??
            const ProfileMutationState();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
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
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.glassCard(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('ACCOUNT DETAILS', style: AppTypography.overline),
                    const SizedBox(height: 14),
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
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.glassCardLime(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('EDIT PROFILE', style: AppTypography.overline),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: AppTypography.bodyLarge,
                      decoration: const InputDecoration(labelText: 'Full name'),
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
                      style: AppTypography.bodyLarge,
                      decoration: const InputDecoration(labelText: 'Email'),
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
                      icon: mutation.isUpdatingProfile
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(
                        mutation.isUpdatingProfile ? 'Saving…' : 'Save Changes',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              HierarchyInfoCard(agent: agent),
              const SizedBox(height: 16),
              Container(
                decoration: AppTheme.glassCard(),
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded,
                          color: AppColors.primary),
                      title: const Text('Change Password'),
                      subtitle: Text(
                        'Update your account password',
                        style: AppTypography.caption,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(RouteNames.changePassword),
                    ),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded,
                          color: AppColors.danger),
                      title: Text(
                        'Logout',
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.danger),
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
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassCardLime(radius: 20),
      child: Column(
        children: <Widget>[
          Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.oliveDark,
                  border: Border.all(color: AppColors.primary, width: 2),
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
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      size: 16, color: AppColors.onPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(agent.name, style: AppTypography.titleLarge),
          const SizedBox(height: 6),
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: AppTheme.softTint(AppColors.primary, alpha: 0.14),
                child: Text(
                  '${agent.rank.name} • L${agent.rank.level}',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.primary),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: agent.isFreeField
                    ? AppTheme.softTint(AppColors.primary, alpha: 0.16)
                    : AppTheme.softTint(AppColors.info, alpha: 0.14),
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
          fontSize: 30,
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
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(text, style: AppTypography.caption),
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
          Text(label.toUpperCase(), style: AppTypography.overline),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
