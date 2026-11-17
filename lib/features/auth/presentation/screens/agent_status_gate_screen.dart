import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// Full screen gate for agents whose account is `pending`, `inactive` or
/// `rejected`. Renders a tailored card per status.
class AgentStatusGateScreen extends ConsumerWidget {
  const AgentStatusGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    if (agent == null) {
      // Mid-logout or bootstrap frame.
      return Scaffold(
        backgroundColor: context.scaffoldBg,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 34),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: switch (agent.status) {
                AgentAccountStatus.pending => _PendingCard(agent: agent),
                AgentAccountStatus.inactive => _InactiveCard(agent: agent),
                AgentAccountStatus.rejected => _RejectedCard(agent: agent),
                AgentAccountStatus.active =>
                  // Should never be reached (redirect guard), but keep a safe
                  // landing if the status flips while this screen is open.
                  _PendingCard(agent: agent),
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared chrome ──────────────────────────────────────────────────────────

class _GateShell extends ConsumerWidget {
  const _GateShell({
    required this.agent,
    required this.icon,
    required this.iconColor,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final AgentUser agent;
  final IconData icon;
  final Color iconColor;
  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool checking =
        ref.watch(authNotifierProvider.select((AsyncValue<AgentUser?> a) =>
            a.isLoading && a.hasValue));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.isDark
                      ? AppColors.primary.withValues(alpha: 0.4)
                      : AppColors.cardBorderLime,
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'M',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
          decoration: AppTheme.glassCard(
            radius: 24,
            isDark: context.isDark,
            background: context.cardBg,
            borderColor: context.cardBorderColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: iconColor.withValues(alpha: 0.55)),
                ),
                child: Icon(icon, color: iconColor, size: 36),
              ),
              const SizedBox(height: 18),
              Text(
                eyebrow,
                style: AppTypography.overline.copyWith(
                  color: context.textMuted,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: AppTypography.headline.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: context.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
        const SizedBox(height: 20),
        _LogoutButton(checking: checking),
        const SizedBox(height: 10),
        Text(
          'Signed in as ${agent.agentId} • ${agent.rank.name}',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            color: context.textMuted,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF16221C)
            : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: context.textMuted),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label.toUpperCase(),
                  style: AppTypography.overline.copyWith(
                    color: context.textMuted,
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
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  const _LogoutButton({required this.checking});

  final bool checking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: checking
          ? null
          : () => ref.read(authNotifierProvider.notifier).logout(),
      icon: checking
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout_rounded, size: 18),
      label: Text(checking ? 'Checking…' : 'Logout'),
      style: OutlinedButton.styleFrom(
        foregroundColor: context.textSecondary,
        side: BorderSide(color: context.cardBorderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }
}

// ── pending ────────────────────────────────────────────────────────────────

class _PendingCard extends ConsumerWidget {
  const _PendingCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool refreshing = ref.watch(authNotifierProvider
        .select((AsyncValue<AgentUser?> a) => a.isLoading && a.hasValue));

    Future<void> checkStatus() async {
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
      try {
        await ref.read(authNotifierProvider.notifier).refreshProfile();
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Verification status refreshed.'),
          ),
        );
      } catch (e) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              e is AppException ? e.userFriendlyMessage : 'Could not refresh right now.',
            ),
          ),
        );
      }
    }

    return _GateShell(
      agent: agent,
      icon: Icons.hourglass_top_rounded,
      iconColor: AppColors.warning,
      eyebrow: 'ACCOUNT PENDING',
      title: 'Awaiting Super Admin Verification',
      subtitle:
          'Your application has been received. Access to the portal is '
          'enabled once the Super Admin verifies your account.',
      children: <Widget>[
        _InfoRow(
          label: 'Agent ID',
          value: agent.agentId,
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Branch',
          value: agent.branch?.name ?? 'Free Field (Cross-branch)',
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Joining Date',
          value: DatePeriodUtils.formatDate(agent.joiningDate),
          icon: Icons.calendar_month_outlined,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: refreshing ? null : checkStatus,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: refreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.refresh_rounded, size: 18),
          label: Text(
            refreshing ? 'Checking…' : 'Check Verification Status',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

// ── inactive ───────────────────────────────────────────────────────────────

class _InactiveCard extends ConsumerWidget {
  const _InactiveCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ReportingStaffSummary? staff = agent.reportingStaff;
    final String contactName =
        staff?.name ?? agent.branch?.name ?? 'Multicred Support';
    final String? phone = staff?.phone ?? agent.branch?.phone;
    final String designation = <String>[
      if (staff?.designation != null) staff!.designation!,
      if (staff?.branchName != null) staff!.branchName!,
    ].join(' • ');

    return _GateShell(
      agent: agent,
      icon: Icons.pause_circle_outline_rounded,
      iconColor: AppColors.danger,
      eyebrow: 'ACCOUNT INACTIVE',
      title: 'Account Inactive',
      subtitle:
          'Your Field Agent account has been deactivated. Contact your '
          'reporting staff or branch office to reactivate access.',
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'CONTACT FOR REACTIVATION',
                style: AppTypography.overline.copyWith(
                  color: AppColors.info,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.info,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          contactName,
                          style: AppTypography.titleSmall.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (designation.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            designation,
                            style: AppTypography.caption.copyWith(
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (phone != null && phone.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final bool ok = await UrlLauncherHelper.call(phone);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open the dialer.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.call_rounded, size: 17),
                    label: Text(phone),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.info,
                      side: const BorderSide(color: AppColors.info),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: 'Branch',
          value: agent.branch?.name ?? 'Free Field (Cross-branch)',
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Member Code',
          value: agent.memberCode,
          icon: Icons.pin_outlined,
        ),
      ],
    );
  }
}

// ── rejected ───────────────────────────────────────────────────────────────

class _RejectedCard extends ConsumerWidget {
  const _RejectedCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GateShell(
      agent: agent,
      icon: Icons.cancel_outlined,
      iconColor: AppColors.danger,
      eyebrow: 'APPLICATION REJECTED',
      title: 'Application Rejected',
      subtitle:
          'Unfortunately your Field Agent application was not approved. '
          'The reason is shared below for your reference.',
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'REASON',
                    style: AppTypography.overline.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                (agent.rejectionReason == null ||
                        agent.rejectionReason!.trim().isEmpty)
                    ? 'No reason was provided. Please contact your branch office.'
                    : agent.rejectionReason!,
                style: AppTypography.bodyMedium.copyWith(
                  color: context.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: 'Agent ID',
          value: agent.agentId,
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Branch',
          value: agent.branch?.name ?? 'Free Field (Cross-branch)',
          icon: Icons.storefront_outlined,
        ),
      ],
    );
  }
}
