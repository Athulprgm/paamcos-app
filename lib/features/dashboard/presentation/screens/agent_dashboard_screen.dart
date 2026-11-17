import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';

class AgentDashboardScreen extends ConsumerWidget {
  const AgentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DashboardSummary> summaryAsync =
        ref.watch(dashboardSummaryProvider);
    final AgentUser? currentAgent =
        ref.watch(authNotifierProvider).valueOrNull;

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      body: summaryAsync.when(
        loading: () => const DashboardSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Failed to load dashboard',
          error: err,
          onRetry: () => ref.refresh(dashboardSummaryProvider),
        ),
        data: (DashboardSummary summary) {
          final AgentUser agent = currentAgent ?? summary.agentCard;

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: context.cardBg,
            onRefresh: () async => ref.refresh(dashboardSummaryProvider),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: <Widget>[
                // Agent Welcome Card
                _AgentWelcomeCard(agent: agent),
                const SizedBox(height: 16),

                // Quick Action Bar
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.person_add_alt_1_rounded,
                        label: 'New Lead',
                        color: AppColors.primary,
                        textColor: AppColors.onPrimary,
                        onTap: () => context.push(RouteNames.leadsNew),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.group_add_rounded,
                        label: 'Recruit Agent',
                        color: context.surfaceElevatedColor,
                        textColor: context.textPrimary,
                        borderColor: context.cardBorderColor,
                        onTap: () => context.push(RouteNames.downlineRecruit),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Career Progress Banner
                _CareerProgressBanner(snapshot: summary.careerSnapshot),
                const SizedBox(height: 16),

                // KPI Grid
                _DashboardKpiGrid(kpis: summary.kpis),
                const SizedBox(height: 20),

                // Follow Ups Due / Overdue
                if (summary.pendingFollowUps.isNotEmpty) ...<Widget>[
                  _SectionHeader(
                    title: 'Upcoming & Overdue Follow-ups',
                    badgeText: '${summary.pendingFollowUps.length}',
                    onViewAll: () => context.go(RouteNames.leads),
                  ),
                  const SizedBox(height: 8),
                  ...summary.pendingFollowUps.take(3).map(
                        (LeadModel lead) => _FollowUpCard(lead: lead),
                      ),
                  const SizedBox(height: 20),
                ],

                // Recent Leads
                if (summary.recentLeads.isNotEmpty) ...<Widget>[
                  _SectionHeader(
                    title: 'Recent Leads',
                    onViewAll: () => context.go(RouteNames.leads),
                  ),
                  const SizedBox(height: 8),
                  ...summary.recentLeads.take(3).map(
                        (LeadModel lead) => _RecentLeadCard(lead: lead),
                      ),
                  const SizedBox(height: 20),
                ],

                // Recent Commissions
                if (summary.recentCommissions.isNotEmpty) ...<Widget>[
                  _SectionHeader(
                    title: 'Recent Commissions',
                    onViewAll: () => context.go(RouteNames.commissions),
                  ),
                  const SizedBox(height: 8),
                  ...summary.recentCommissions.take(3).map(
                        (CommissionModel commission) =>
                            _RecentCommissionCard(commission: commission),
                      ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AgentWelcomeCard extends StatelessWidget {
  const _AgentWelcomeCard({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1E2E25) : AppColors.cardBorderLime,
          width: 1.2,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : const Color(0x0A2D6A4F),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            foregroundImage: agent.profileImageUrl != null
                ? NetworkImage(agent.profileImageUrl!)
                : null,
            child: Text(
              agent.initials,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  agent.name,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Text(
                      agent.agentId,
                      style: AppTypography.caption.copyWith(
                        color: context.textSecondary,
                        fontSize: 12,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        agent.rank.name,
                        style: TextStyle(
                          color: context.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  agent.branch != null
                      ? 'Branch: ${agent.branch!.name}'
                      : 'Free Field Agent',
                  style: AppTypography.caption.copyWith(
                    color: context.textMuted,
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

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
            border: borderColor != null ? Border.all(color: borderColor!) : null,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 20, color: textColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CareerProgressBanner extends StatelessWidget {
  const _CareerProgressBanner({required this.snapshot});

  final CareerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final double pct = (snapshot.progressPercentage / 100).clamp(0.0, 1.0);

    return InkWell(
      onTap: () => context.go(RouteNames.career),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.emoji_events_rounded,
                  color: context.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Career Progression',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const Spacer(),
                StatusBadge.career(snapshot.eligibilityBadge, dense: true),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Text(
                  'Rank: ${snapshot.currentRankName}',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                if (snapshot.nextRankName != null) ...<Widget>[
                  Icon(
                    Icons.arrow_right_alt_rounded,
                    color: context.textMuted,
                    size: 18,
                  ),
                  Text(
                    snapshot.nextRankName!,
                    style: AppTypography.bodySmall.copyWith(
                      color: context.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  '${snapshot.progressPercentage.toStringAsFixed(0)}%',
                  style: AppTypography.titleSmall.copyWith(
                    color: context.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: context.surfaceElevatedColor,
                color: context.primaryColor,
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardKpiGrid extends StatelessWidget {
  const _DashboardKpiGrid({required this.kpis});

  final DashboardKpis kpis;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _KpiMetricCard(
                title: 'Earned Commissions',
                amount: kpis.earnedCommissionAmount,
                icon: Icons.account_balance_wallet_rounded,
                iconColor: AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiMetricCard(
                title: 'Pending Payout',
                amount: kpis.pendingCommissionAmount,
                icon: Icons.hourglass_top_rounded,
                iconColor: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _KpiCountCard(
                title: 'My Leads',
                count: '${kpis.totalLeads}',
                subtext: '${kpis.convertedLeads} converted (${kpis.conversionRate.toStringAsFixed(0)}%)',
                icon: Icons.leaderboard_rounded,
                iconColor: AppColors.info,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCountCard(
                title: 'Team Size',
                count: '${kpis.totalDownlines}',
                subtext: 'Direct agents',
                icon: Icons.groups_rounded,
                iconColor: context.primaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final double amount;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 8),
          InrText(
            amount,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
            compact: true,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppTypography.caption.copyWith(
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCountCard extends StatelessWidget {
  const _KpiCountCard({
    required this.title,
    required this.count,
    required this.subtext,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final String count;
  final String subtext;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppTypography.caption.copyWith(
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtext,
            style: AppTypography.caption.copyWith(
              color: context.textMuted,
              fontSize: 10.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.badgeText,
    required this.onViewAll,
  });

  final String title;
  final String? badgeText;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: context.textPrimary,
          ),
        ),
        if (badgeText != null) ...<Widget>[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badgeText!,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        const Spacer(),
        GestureDetector(
          onTap: onViewAll,
          child: Text(
            'View All',
            style: TextStyle(
              color: context.primaryColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({required this.lead});

  final LeadModel lead;

  @override
  Widget build(BuildContext context) {
    final bool overdue = lead.isOverdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: overdue
              ? AppColors.danger.withValues(alpha: 0.5)
              : AppColors.warning.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            overdue ? Icons.warning_amber_rounded : Icons.schedule_rounded,
            color: overdue ? AppColors.danger : AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  lead.name,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  '${lead.mobile} • ${lead.interestedScheme?.name ?? "General"}',
                  style: AppTypography.caption.copyWith(
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge.lead(lead.status, dense: true),
        ],
      ),
    );
  }
}

class _RecentLeadCard extends StatelessWidget {
  const _RecentLeadCard({required this.lead});

  final LeadModel lead;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(RouteNames.lead(lead.id)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 18,
              backgroundColor: context.primaryColor.withValues(alpha: 0.12),
              child: Text(
                lead.initials,
                style: TextStyle(
                  color: context.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    lead.name,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    lead.mobile,
                    style: AppTypography.caption.copyWith(
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                if (lead.expectedAmount > 0)
                  InrText(
                    lead.expectedAmount,
                    style: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                    compact: true,
                  ),
                const SizedBox(height: 2),
                StatusBadge.lead(lead.status, dense: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentCommissionCard extends StatelessWidget {
  const _RecentCommissionCard({required this.commission});

  final CommissionModel commission;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(RouteNames.commission(commission.id)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.currency_rupee_rounded,
                color: AppColors.success,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    commission.customerOrLeadName,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    '${commission.scheme.name} • ${commission.depositNumber}',
                    style: AppTypography.caption.copyWith(
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                InrText(
                  commission.commissionAmount,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                StatusBadge.commission(commission.status, dense: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
