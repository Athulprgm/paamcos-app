import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';

/// Read-only hierarchy block: sponsor (parent agent) + reporting staff with
/// tap-to-call actions.
class HierarchyInfoCard extends StatelessWidget {
  const HierarchyInfoCard({super.key, required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context) {
    final ParentAgentSummary? parent = agent.parentAgent;
    final ReportingStaffSummary? staff = agent.reportingStaff;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.glassCard(
        isDark: context.isDark,
        background: context.cardBg,
        borderColor: context.cardBorderColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'REPORTING HIERARCHY',
            style: AppTypography.overline.copyWith(
              color: context.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          if (parent != null)
            _HierarchyRow(
              icon: Icons.person_search_outlined,
              iconColor: AppColors.primary,
              title: parent.name,
              subtitle: <String>[
                if (parent.rankName != null && parent.rankName!.isNotEmpty)
                  parent.rankName!,
                parent.agentId,
              ].join(' • '),
              phone: parent.phone,
            )
          else
            Text(
              'No sponsor agent linked to this account.',
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
              ),
            ),
          const SizedBox(height: 14),
          Divider(color: context.dividerColor),
          const SizedBox(height: 14),
          if (staff != null)
            _HierarchyRow(
              icon: Icons.support_agent_outlined,
              iconColor: AppColors.info,
              title: staff.name,
              subtitle: <String>[
                if (staff.designation != null && staff.designation!.isNotEmpty)
                  staff.designation!,
                if (staff.branchName != null && staff.branchName!.isNotEmpty)
                  staff.branchName!,
                staff.staffCode,
              ].join(' • '),
              phone: staff.phone,
            )
          else
            Text(
              'No reporting staff assigned yet.',
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _HierarchyRow extends StatelessWidget {
  const _HierarchyRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.phone,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: iconColor.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: AppTypography.caption.copyWith(
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (phone != null && phone!.isNotEmpty)
          IconButton(
            onPressed: () => UrlLauncherHelper.call(phone),
            tooltip: 'Call $title',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.call_rounded,
                size: 20, color: AppColors.success),
          ),
      ],
    );
  }
}
