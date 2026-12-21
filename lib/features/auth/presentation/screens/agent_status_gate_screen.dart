import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// Full screen gate for agents whose account is `pending`, `inactive` or `rejected`.
class AgentStatusGateScreen extends ConsumerWidget {
  const AgentStatusGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    if (agent == null) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.ink),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: switch (agent.status) {
                AgentAccountStatus.pending => _PendingCard(agent: agent),
                AgentAccountStatus.inactive => _InactiveCard(agent: agent),
                AgentAccountStatus.rejected => _RejectedCard(agent: agent),
                AgentAccountStatus.active => _PendingCard(agent: agent),
              },
            ),
          ),
        ),
      ),
    );
  }
}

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
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Text(
                'PA',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentLime,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22), // 22 cards
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                eyebrow,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
        const SizedBox(height: 16),
        _LogoutButton(checking: checking),
        const SizedBox(height: 10),
        Text(
          '${context.bi('Signed in as', 'ലോഗിൻ ചെയ്തത്')} ${agent.agentId} • ${agent.rank.name}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.muted,
            fontSize: 12,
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
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: AppColors.ink),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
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
          : const Icon(Icons.logout_rounded, size: 18, color: AppColors.ink),
      label: Text(
        checking
            ? context.bi('Checking…', 'പരിശോധിക്കുന്നു…')
            : context.l10n.signOut,
        style: const TextStyle(
          fontFamily: 'Inter',
          color: AppColors.ink,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.ink, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}

class _PendingCard extends ConsumerWidget {
  const _PendingCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool refreshing = ref.watch(authNotifierProvider
        .select((AsyncValue<AgentUser?> a) => a.isLoading && a.hasValue));

    Future<void> checkStatus() async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      try {
        await ref.read(authNotifierProvider.notifier).refreshProfile();
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Verification status refreshed.'),
            backgroundColor: AppColors.ink,
          ),
        );
      } catch (e) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              e is AppException ? e.userFriendlyMessage : 'Could not refresh right now.',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }

    return _GateShell(
      agent: agent,
      icon: Icons.hourglass_top_rounded,
      iconColor: AppColors.warning,
      eyebrow: context.bi('ACCOUNT PENDING', 'അക്കൗണ്ട് പെൻഡിംഗ്'),
      title: context.bi(
        'Awaiting Super Admin Verification',
        'സൂപ്പർ അഡ്മിൻ പരിശോധന കാത്തിരിക്കുന്നു',
      ),
      subtitle: context.bi(
        'Your application has been received. Access to the portal is enabled once the Super Admin verifies your account.',
        'നിങ്ങളുടെ അപേക്ഷ ലഭിച്ചിട്ടുണ്ട്. സൂപ്പർ അഡ്മിൻ അക്കൗണ്ട് പരിശോധിച്ചുറപ്പിച്ച ശേഷം പോർട്ടൽ ഉപയോഗിക്കാം.',
      ),
      children: <Widget>[
        _InfoRow(
          label: context.l10n.agentCode,
          value: agent.agentId,
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: context.l10n.branch,
          value: agent.branch?.name ??
              context.bi('Free Field (Cross-branch)', 'ഫ്രീ ഫീൽഡ് (ക്രോസ്-ബ്രാഞ്ച്)'),
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: context.bi('Joining Date', 'ചേർന്ന തീയതി'),
          value: DatePeriodUtils.formatDate(agent.joiningDate),
          icon: Icons.calendar_month_outlined,
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: refreshing ? null : checkStatus,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentLime,
              foregroundColor: AppColors.ink,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.ink,
                    ),
                  )
                : const Icon(Icons.refresh_rounded, size: 18, color: AppColors.ink),
            label: Text(
              refreshing
                  ? context.bi('Checking…', 'പരിശോധിക്കുന്നു…')
                  : context.bi('Check Verification Status', 'പരിശോധന സ്റ്റാറ്റസ് കാണുക'),
              style: const TextStyle(
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InactiveCard extends ConsumerWidget {
  const _InactiveCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ReportingStaffSummary? staff = agent.reportingStaff;
    final String contactName =
        staff?.name ?? agent.branch?.name ?? 'Pristine Support';
    final String? phone = staff?.phone ?? agent.branch?.phone;

    return _GateShell(
      agent: agent,
      icon: Icons.pause_circle_outline_rounded,
      iconColor: AppColors.danger,
      eyebrow: context.bi('ACCOUNT INACTIVE', 'അക്കൗണ്ട് നിഷ്ക്രിയം'),
      title: context.bi('Account Inactive', 'അക്കൗണ്ട് നിഷ്ക്രിയമാണ്'),
      subtitle: context.bi(
        'Your Field Agent account has been deactivated. Contact your reporting staff or branch office to reactivate access.',
        'നിങ്ങളുടെ ഫീൽഡ് ഏജന്റ് അക്കൗണ്ട് നിഷ്ക്രിയമാക്കിയിരിക്കുന്നു. വീണ്ടും സജീവമാക്കാൻ റിപ്പോർട്ടിംഗ് സ്റ്റാഫിനെയോ ബ്രാഞ്ച് ഓഫീസിനെയോ ബന്ധപ്പെടുക.',
      ),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'CONTACT FOR REACTIVATION',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.accentLime,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      contactName,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              if (phone != null && phone.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => UrlLauncherHelper.call(phone),
                    icon: const Icon(Icons.call_rounded, size: 16, color: AppColors.ink),
                    label: Text(phone),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.ink),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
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
      ],
    );
  }
}

class _RejectedCard extends ConsumerWidget {
  const _RejectedCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GateShell(
      agent: agent,
      icon: Icons.cancel_outlined,
      iconColor: AppColors.danger,
      eyebrow: context.bi('APPLICATION REJECTED', 'അപേക്ഷ നിരസിച്ചു'),
      title: context.bi('Application Rejected', 'അപേക്ഷ നിരസിക്കപ്പെട്ടു'),
      subtitle: context.bi(
        'Unfortunately your Field Agent application was not approved. The reason is shared below for your reference.',
        'ക്ഷമിക്കണം, നിങ്ങളുടെ ഫീൽഡ് ഏജന്റ് അപേക്ഷ അംഗീകരിക്കപ്പെട്ടില്ല. കാരണം താഴെ നൽകിയിരിക്കുന്നു.',
      ),
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'REASON',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                (agent.rejectionReason == null ||
                        agent.rejectionReason!.trim().isEmpty)
                    ? 'No reason was provided. Please contact your branch office.'
                    : agent.rejectionReason!,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppColors.ink,
                  height: 1.4,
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
      ],
    );
  }
}
