import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/config/constants.dart';
import 'package:multicred_agent/core/localization/app_language.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/localization/locale_provider.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/profile/presentation/widgets/agent_share_card_section.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';

/// Profile & Security screen matching Design System and Profile Tests.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _addressController;
  final GlobalKey<FormState> _addressFormKey = GlobalKey<FormState>();

  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  bool _initialised = false;

  @override
  void dispose() {
    if (_initialised) {
      _addressController.dispose();
      _currentPasswordController.dispose();
      _newPasswordController.dispose();
      _confirmPasswordController.dispose();
    }
    super.dispose();
  }

  void _ensureControllers(AgentUser agent) {
    if (_initialised) return;
    _addressController = TextEditingController(text: agent.address ?? '');
    _initialised = true;
  }

  Future<void> _saveAddress() async {
    if (!(_addressFormKey.currentState?.validate() ?? false)) return;
    try {
      final bool ok = await ref
          .read(profileMutationNotifierProvider.notifier)
          .updateAddress(_addressController.text.trim());
      if (!ok || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Residential address saved successfully.'),
          backgroundColor: AppColors.ink,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.danger),
      );
    }
  }

  Future<void> _updatePassword() async {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    try {
      final bool ok = await ref
          .read(profileMutationNotifierProvider.notifier)
          .changePassword(
            currentPassword: _currentPasswordController.text,
            password: _newPasswordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          );
      if (!ok || !mounted) return;
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully.'),
          backgroundColor: AppColors.ink,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.danger),
      );
    }
  }

  void _openRequestEditSheet(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF101815) : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext ctx) => _RequestEditModalSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool isDark = themeMode == ThemeMode.dark;
    final AppLanguage activeLanguage = ref.watch(appLanguageProvider);

    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder = isDark ? const Color(0xFF1C2722) : AppColors.border;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg = isDark ? const Color(0xFF0B1310) : AppColors.bg;

    if (agent == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator(color: AppColors.accentLime)),
      );
    }

    _ensureControllers(agent);
    final List<AgentProfileChangeRequest> requests =
        ref.watch(profileChangeRequestsProvider).valueOrNull ??
            <AgentProfileChangeRequest>[];

    final DateFormat dateFmt = DateFormat('dd MMM yyyy');

    final String name = agent.fullName.isNotEmpty ? agent.fullName : 'aamirr';
    final String code =
        agent.agentCode.isNotEmpty ? agent.agentCode : 'PAG11262';
    final String branch = agent.branchName?.isNotEmpty == true
        ? agent.branchName!
        : 'Pristine Head Office';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: primaryText),
              onPressed: () => context.safePop(RouteNames.dashboard),
            ),
          ),
        ),
        title: Text(
          context.bi('Profile Settings', 'പ്രൊഫൈൽ ക്രമീകരണങ്ങൾ'),
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: primaryText,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accentLime,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context.bi('Active Account', 'സജീവ അക്കൗണ്ട്'),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: RefreshIndicator(
            color: AppColors.accentLime,
            onRefresh: () async {
              if (!agent.isPigmiOnly) {
                ref.invalidate(profileShareCardProvider);
              }
              ref.invalidate(profileChangeRequestsProvider);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
            // 1. Official ID Bento Hero Card (Midnight Dark)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(28),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: <Widget>[
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: _ProfileRingsPainter(),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Expanded(
                            child: Row(
                              children: <Widget>[
                                Text(
                                  'PAAMCOS',
                                  style: TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentLime,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Co-operative Banking',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: AppColors.border,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'OFFICIAL ID',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          GestureDetector(
                            onTap: () => _openRequestEditSheet(context),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                AgentAvatar(
                                  imageUrl: agent.formattedProfileImageUrl,
                                  initials: agent.initials,
                                  size: 54,
                                  isCircle: true,
                                  backgroundColor: AppColors.accentLime,
                                  textColor: AppColors.ink,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: AppColors.ink,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.accentLime,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 11,
                                      color: AppColors.accentLime,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentLime,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        '✓ Verified',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '${agent.rank.name} (L${agent.rank.level})',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          color: AppColors.border,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text(
                                  'ID NUMBER',
                                  style: TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.border,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  code,
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                const Text(
                                  'BRANCH / TERRITORY',
                                  style: TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.border,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  branch,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                              child: _SubGridItem(
                                  label: 'MOBILE', value: agent.phone)),
                          const Expanded(
                              child: _SubGridItem(
                                  label: 'STATUS', value: 'Active')),
                          Expanded(
                              child: _SubGridItem(
                                  label: 'JOINED',
                                  value: dateFmt.format(agent.joiningDate))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Account Protection & Credentials
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.verified_user_outlined,
                          color: primaryText, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Account Protection',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Agent KYC Protection Active',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: mutedText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: cardBorder),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Protected Account Credentials',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.accentLime : AppColors.ink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Locked',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.ink : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Institutional Audit Trail Protection',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: mutedText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LockedRow(label: 'Fixed System ID', value: agent.agentId, isDark: isDark),
                  const SizedBox(height: 6),
                  _LockedRow(label: 'Super Admin Managed', value: agent.name, isDark: isDark),
                  const SizedBox(height: 6),
                  _LockedRow(label: 'Primary Phone', value: agent.phone, isDark: isDark),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => _openRequestEditSheet(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cardBg,
                        foregroundColor: isDark ? AppColors.accentLime : AppColors.ink,
                        side: BorderSide(color: isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Request Changes',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.accentLime : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2b. Equity Share Card & Approved Share Invoices
            if (!agent.isPigmiOnly) ...<Widget>[
              AgentShareCardSection(isDark: isDark),
              const SizedBox(height: 12),
            ],

            // 3. Residential Address Edit
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Form(
                key: _addressFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Residential Address',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentLime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Direct Edit',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: primaryText,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.all(10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Address required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _saveAddress,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentLime,
                          foregroundColor: AppColors.ink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Save Residential Address',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 4. Change Requests History
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Change Requests History',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (requests.isEmpty)
                    Text(
                      'No pending requests',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: mutedText,
                      ),
                    )
                  else
                    ...requests.map((r) => Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: inputBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      r.requestNumber,
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: primaryText,
                                      ),
                                    ),
                                    if (r.isUrgent)
                                      const Text(
                                        'Urgent',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Pending Review',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 5. Update Password Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Update Account Password',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.accentLime : AppColors.ink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Secured',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.ink : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildPasswordField(
                      controller: _currentPasswordController,
                      label: 'Current Password *',
                      obscure: _obscureCurrent,
                      isDark: isDark,
                      onToggle: () =>
                          setState(() => _obscureCurrent = !_obscureCurrent),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Current password required'
                          : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          final String email = agent.email;
                          showForgotPasswordDialog(
                            context,
                            initialEmail: (email.contains('@') &&
                                    !email.endsWith('@pigmi.local'))
                                ? email
                                : '',
                            closeButtonLabel: context.bi('Done', 'ശരി'),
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
                            color: isDark ? AppColors.accentLime : AppColors.ink,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildPasswordField(
                      controller: _newPasswordController,
                      label: 'New Password *',
                      obscure: _obscureNew,
                      isDark: isDark,
                      onToggle: () => setState(() => _obscureNew = !_obscureNew),
                      validator: (v) => (v == null ||
                              v.length < AppConstants.minPasswordLength)
                          ? 'Minimum ${AppConstants.minPasswordLength} chars'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    _buildPasswordField(
                      controller: _confirmPasswordController,
                      label: 'Confirm New Password *',
                      obscure: _obscureConfirm,
                      isDark: isDark,
                      onToggle: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      validator: (v) => (v != _newPasswordController.text)
                          ? 'Passwords do not match'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _updatePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentLime,
                          foregroundColor: AppColors.ink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Update Password',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 6. ACCOUNT Section
            Text(
              'ACCOUNT',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: mutedText,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                children: <Widget>[
                  _ProfileOptionRow(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change password',
                    isDark: isDark,
                    onTap: () => context.push(RouteNames.changePassword),
                  ),
                  Divider(height: 1, color: cardBorder),
                  _ProfileOptionRow(
                    icon: Icons.notifications_none_rounded,
                    title: context.l10n.notifications,
                    isDark: isDark,
                    onTap: () => context.push(RouteNames.notifications),
                  ),
                  Divider(height: 1, color: cardBorder),
                  _ProfileOptionRow(
                    icon: Icons.help_outline_rounded,
                    title: context.l10n.helpSupport,
                    isDark: isDark,
                    onTap: () => context.go(RouteNames.support),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 7. PREFERENCES Section
            Text(
              context.bi('PREFERENCES', 'ക്രമീകരണങ്ങൾ'),
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: mutedText,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1C2722) : const Color(0xFFEBE6D9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                            size: 18,
                            color: isDark ? AppColors.accentLime : AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.l10n.darkMode,
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                        ),
                        Switch(
                          value: isDark,
                          activeTrackColor: AppColors.accentLime,
                          onChanged: (bool v) {
                            ref.read(themeModeProvider.notifier).setMode(
                              v ? ThemeMode.dark : ThemeMode.light,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: cardBorder),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1C2722)
                                    : const Color(0xFFEBE6D9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.translate_rounded,
                                size: 18,
                                color: isDark
                                    ? AppColors.accentLime
                                    : AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    context.l10n.languageTitle,
                                    style: TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: primaryText,
                                    ),
                                  ),
                                  Text(
                                    activeLanguage.displayName,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      color: mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppLanguage.values.map((AppLanguage lang) {
                            final bool selected = lang == activeLanguage;
                            return ChoiceChip(
                              label: Text(
                                switch (lang) {
                                  AppLanguage.english => 'English',
                                  AppLanguage.malayalam => 'മലയാളം',
                                  AppLanguage.dual => 'Dual',
                                },
                              ),
                              selected: selected,
                              selectedColor: AppColors.accentLime,
                              labelStyle: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected ? AppColors.ink : primaryText,
                              ),
                              onSelected: (_) {
                                ref
                                    .read(appLanguageProvider.notifier)
                                    .setLanguage(lang);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 8. Log out button
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B1616) : const Color(0xFFFCE4E4),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    ref.read(authNotifierProvider.notifier).logout();
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF3C1B1B) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          context.bi('Log out', 'സൈൻ ഔട്ട്'),
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Footer
            Center(
              child: Text(
                context.bi('Pristine Agro Agent Portal', 'പ്രിസ്റ്റൈൻ അഗ്രോ ഏജന്റ് പോർട്ടൽ'),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: mutedText,
                ),
              ),
            ),
            const SizedBox(height: 30),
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
    required bool isDark,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg = isDark ? const Color(0xFF0B1310) : AppColors.bg;
    final Color cardBorder = isDark ? const Color(0xFF1C2722) : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: mutedText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: primaryText,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: TextStyle(fontFamily: 'Inter', color: mutedText),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: mutedText,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: inputBg,
            contentPadding: const EdgeInsets.all(10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubGridItem extends StatelessWidget {
  const _SubGridItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.border,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _LockedRow extends StatelessWidget {
  const _LockedRow({
    required this.label,
    required this.value,
    this.isDark = false,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;

    return Row(
      children: <Widget>[
        Icon(Icons.lock_outline_rounded, size: 16, color: mutedText),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: mutedText,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileOptionRow extends StatelessWidget {
  const _ProfileOptionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDark = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color primaryText = isDark ? Colors.white : AppColors.ink;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1C2722) : const Color(0xFFEBE6D9),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 18,
                  color: isDark ? AppColors.accentLime : AppColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: primaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRingsPainter extends CustomPainter {
  const _ProfileRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width - 20, size.height / 2);
    final Paint ringPaint = Paint()
      ..color = AppColors.accentLime.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, 90, ringPaint);
    canvas.drawCircle(center, 65, ringPaint);
    canvas.drawCircle(center, 40, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RequestEditModalSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_RequestEditModalSheet> createState() =>
      __RequestEditModalSheetState();
}

class __RequestEditModalSheetState
    extends ConsumerState<_RequestEditModalSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();
  bool _isUrgent = false;
  XFile? _pickedPhoto;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final XFile? file = await ImageUploadHelper.pickValidatedSquareImage();
    if (file != null) {
      setState(() => _pickedPhoto = file);
    }
  }

  Future<void> _submit() async {
    try {
      await ref
          .read(profileMutationNotifierProvider.notifier)
          .submitChangeRequest(
            name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
            reason:
                _reasonCtrl.text.trim().isEmpty ? null : _reasonCtrl.text.trim(),
            isUrgent: _isUrgent,
            profileImage: _pickedPhoto,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Change request submitted.'),
          backgroundColor: AppColors.ink,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AgentUser? agent = ref.watch(authNotifierProvider).valueOrNull;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Request Profile Edit',
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Fill only the fields you wish to update',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: mutedText,
            ),
          ),
          const SizedBox(height: 16),

          // Profile Photo Picker Section
          Center(
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  AgentAvatar(
                    imageUrl: _pickedPhoto != null
                        ? _pickedPhoto!.path
                        : agent?.formattedProfileImageUrl,
                    initials: agent?.initials ?? 'A',
                    size: 72,
                    isCircle: true,
                    backgroundColor: AppColors.accentLime,
                    textColor: AppColors.ink,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        size: 14,
                        color: AppColors.accentLime,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Tap to update profile photo',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: mutedText,
              ),
            ),
          ),
          const SizedBox(height: 14),

          _buildSheetField(
              controller: _nameCtrl, label: 'New Full Name', hint: 'Full Name', isDark: isDark),
          const SizedBox(height: 10),
          _buildSheetField(
              controller: _emailCtrl, label: 'New Email Address', hint: 'Email', isDark: isDark),
          const SizedBox(height: 10),
          _buildSheetField(
              controller: _phoneCtrl,
              label: 'New Mobile Number',
              hint: '10-digit mobile',
              isDark: isDark),
          const SizedBox(height: 10),
          _buildSheetField(
              controller: _reasonCtrl,
              label: 'Reason for Change',
              hint: 'Reason',
              maxLines: 2,
              isDark: isDark),
          const SizedBox(height: 10),

          Row(
            children: <Widget>[
              Checkbox(
                value: _isUrgent,
                activeColor: isDark ? AppColors.accentLime : AppColors.ink,
                checkColor: isDark ? AppColors.ink : Colors.white,
                onChanged: (v) => setState(() => _isUrgent = v ?? false),
              ),
              Text(
                'Mark as Urgent Request',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'Submit Request',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    bool isDark = false,
  }) {
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg = isDark ? const Color(0xFF0B1310) : AppColors.bg;
    final Color cardBorder = isDark ? const Color(0xFF1C2722) : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: mutedText,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: primaryText,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontFamily: 'Inter', color: mutedText),
            filled: true,
            fillColor: inputBg,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
