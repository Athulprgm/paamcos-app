import 'package:flutter/material.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

/// Semantic pill badge used across Leads, Commissions, Career and Agent
/// status surfaces.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool dense;

  // ── Named constructors ──────────────────────────────────────────────────

  factory StatusBadge.lead(LeadStatus status, {bool dense = false}) =>
      StatusBadge(
        label: status.label,
        color: status.color,
        dense: dense,
        icon: status.icon,
      );

  factory StatusBadge.commission(CommissionStatus status, {bool dense = false}) =>
      StatusBadge(
        label: status.label,
        color: status.color,
        dense: dense,
        icon: status.icon,
      );

  factory StatusBadge.agentStatus(AgentAccountStatus status, {bool dense = false}) =>
      StatusBadge(
        label: status.label,
        color: status.color,
        dense: dense,
        icon: status.icon,
      );

  factory StatusBadge.career(CareerEligibilityBadge badge, {bool dense = false}) =>
      StatusBadge(
        label: badge.label,
        color: badge.color,
        dense: dense,
        icon: badge.icon,
      );

  factory StatusBadge.promotion(PromotionRequestStatus status,
          {bool dense = false}) =>
      StatusBadge(
        label: status.label,
        color: status.color,
        dense: dense,
        icon: status.icon,
      );

  factory StatusBadge.shareTransaction(ShareTransactionStatus status,
          {bool dense = false}) =>
      StatusBadge(
        label: status.label,
        color: status.color,
        dense: dense,
        icon: status.icon,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 9 : 12,
        vertical: dense ? 3.5 : 5.5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: dense ? 11 : 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            context.l10n.localizeStatus(label),
            style: AppTypography.numericPill(
              size: dense ? 10.5 : 11.5,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Enum -> colour / label / icon extensions ──────────────────────────────

extension LeadStatusUi on LeadStatus {
  Color get color => switch (this) {
        LeadStatus.newLead => AppColors.info,
        LeadStatus.contacted => AppColors.info,
        LeadStatus.interested => AppColors.warning,
        LeadStatus.converted => AppColors.success,
        LeadStatus.notInterested => AppColors.danger,
      };

  IconData get icon => switch (this) {
        LeadStatus.newLead => Icons.fiber_new_rounded,
        LeadStatus.contacted => Icons.call_rounded,
        LeadStatus.interested => Icons.favorite_outline_rounded,
        LeadStatus.converted => Icons.verified_rounded,
        LeadStatus.notInterested => Icons.thumb_down_off_alt_rounded,
      };

  StatusBadge badge({bool dense = false}) =>
      StatusBadge.lead(this, dense: dense);
}

extension CommissionStatusUi on CommissionStatus {
  Color get color => switch (this) {
        CommissionStatus.pending => AppColors.warning,
        CommissionStatus.approved => AppColors.info,
        CommissionStatus.payable => AppColors.info,
        CommissionStatus.paid => AppColors.success,
        CommissionStatus.rejected => AppColors.danger,
      };

  IconData get icon => switch (this) {
        CommissionStatus.pending => Icons.hourglass_empty_rounded,
        CommissionStatus.approved => Icons.check_circle_outline_rounded,
        CommissionStatus.payable => Icons.account_balance_wallet_outlined,
        CommissionStatus.paid => Icons.payments_rounded,
        CommissionStatus.rejected => Icons.cancel_outlined,
      };

  StatusBadge badge({bool dense = false}) =>
      StatusBadge.commission(this, dense: dense);
}

extension AgentAccountStatusUi on AgentAccountStatus {
  Color get color => switch (this) {
        AgentAccountStatus.active => AppColors.success,
        AgentAccountStatus.pending => AppColors.warning,
        AgentAccountStatus.inactive => AppColors.danger,
        AgentAccountStatus.rejected => AppColors.danger,
      };

  IconData get icon => switch (this) {
        AgentAccountStatus.active => Icons.verified_user_outlined,
        AgentAccountStatus.pending => Icons.hourglass_top_rounded,
        AgentAccountStatus.inactive => Icons.pause_circle_outline_rounded,
        AgentAccountStatus.rejected => Icons.cancel_outlined,
      };

  String get label => switch (this) {
        AgentAccountStatus.active => 'Active',
        AgentAccountStatus.pending => 'Pending',
        AgentAccountStatus.inactive => 'Inactive',
        AgentAccountStatus.rejected => 'Rejected',
      };

  StatusBadge badge({bool dense = false}) =>
      StatusBadge.agentStatus(this, dense: dense);
}

extension CareerEligibilityUi on CareerEligibilityBadge {
  Color get color => switch (this) {
        CareerEligibilityBadge.inProgress => AppColors.warning,
        CareerEligibilityBadge.eligibleForPromotion => AppColors.success,
        CareerEligibilityBadge.underReview => AppColors.info,
      };

  IconData get icon => switch (this) {
        CareerEligibilityBadge.inProgress => Icons.trending_up_rounded,
        CareerEligibilityBadge.eligibleForPromotion =>
          Icons.emoji_events_rounded,
        CareerEligibilityBadge.underReview => Icons.rule_rounded,
      };

  StatusBadge badge({bool dense = false}) =>
      StatusBadge.career(this, dense: dense);
}

extension PromotionRequestStatusUi on PromotionRequestStatus {
  Color get color => switch (this) {
        PromotionRequestStatus.pendingReview => AppColors.warning,
        PromotionRequestStatus.approved => AppColors.info,
        PromotionRequestStatus.rejected => AppColors.danger,
        PromotionRequestStatus.promoted => AppColors.success,
      };

  IconData get icon => switch (this) {
        PromotionRequestStatus.pendingReview => Icons.hourglass_top_rounded,
        PromotionRequestStatus.approved => Icons.check_circle_outline_rounded,
        PromotionRequestStatus.rejected => Icons.cancel_outlined,
        PromotionRequestStatus.promoted => Icons.workspace_premium_rounded,
      };

  StatusBadge badge({bool dense = false}) =>
      StatusBadge.promotion(this, dense: dense);
}
