// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DashboardKpisImpl _$$DashboardKpisImplFromJson(Map<String, dynamic> json) =>
    _$DashboardKpisImpl(
      totalLeads: (json['total_leads'] as num?)?.toInt() ?? 0,
      newLeadsCount: (json['new_leads_count'] as num?)?.toInt() ?? 0,
      convertedLeads: (json['converted_leads'] as num?)?.toInt() ?? 0,
      conversionRate: (json['conversion_rate'] as num?)?.toDouble() ?? 0.0,
      pendingCommissionAmount:
          (json['pending_commission_amount'] as num?)?.toDouble() ?? 0.0,
      earnedCommissionAmount:
          (json['earned_commission_amount'] as num?)?.toDouble() ?? 0.0,
      dueTodayFollowUps: (json['due_today_follow_ups'] as num?)?.toInt() ?? 0,
      overdueFollowUps: (json['overdue_follow_ups'] as num?)?.toInt() ?? 0,
      totalDownlines: (json['total_downlines'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$DashboardKpisImplToJson(_$DashboardKpisImpl instance) =>
    <String, dynamic>{
      'total_leads': instance.totalLeads,
      'new_leads_count': instance.newLeadsCount,
      'converted_leads': instance.convertedLeads,
      'conversion_rate': instance.conversionRate,
      'pending_commission_amount': instance.pendingCommissionAmount,
      'earned_commission_amount': instance.earnedCommissionAmount,
      'due_today_follow_ups': instance.dueTodayFollowUps,
      'overdue_follow_ups': instance.overdueFollowUps,
      'total_downlines': instance.totalDownlines,
    };

_$CareerSnapshotImpl _$$CareerSnapshotImplFromJson(Map<String, dynamic> json) =>
    _$CareerSnapshotImpl(
      currentRankName: json['current_rank_name'] as String? ?? '',
      currentRankLevel: (json['current_rank_level'] as num?)?.toInt() ?? 0,
      nextRankName: json['next_rank_name'] as String?,
      nextRankLevel: (json['next_rank_level'] as num?)?.toInt(),
      compositeScore: (json['composite_score'] as num?)?.toDouble() ?? 0.0,
      progressPercentage:
          (json['progress_percentage'] as num?)?.toDouble() ?? 0.0,
      eligibilityBadge: $enumDecodeNullable(
              _$CareerEligibilityBadgeEnumMap, json['eligibility_badge'],
              unknownValue: CareerEligibilityBadge.inProgress) ??
          CareerEligibilityBadge.inProgress,
    );

Map<String, dynamic> _$$CareerSnapshotImplToJson(
        _$CareerSnapshotImpl instance) =>
    <String, dynamic>{
      'current_rank_name': instance.currentRankName,
      'current_rank_level': instance.currentRankLevel,
      'next_rank_name': instance.nextRankName,
      'next_rank_level': instance.nextRankLevel,
      'composite_score': instance.compositeScore,
      'progress_percentage': instance.progressPercentage,
      'eligibility_badge':
          _$CareerEligibilityBadgeEnumMap[instance.eligibilityBadge]!,
    };

const _$CareerEligibilityBadgeEnumMap = {
  CareerEligibilityBadge.inProgress: 'IN PROGRESS',
  CareerEligibilityBadge.eligibleForPromotion: 'ELIGIBLE FOR PROMOTION',
  CareerEligibilityBadge.underReview: 'UNDER REVIEW',
};

_$DashboardShareSummaryImpl _$$DashboardShareSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$DashboardShareSummaryImpl(
      shareAccountNumber: json['share_account_number'] as String?,
      totalShares: (json['total_shares'] as num?)?.toInt() ?? 0,
      totalShareCapital:
          (json['total_share_capital'] as num?)?.toDouble() ?? 0.0,
      pendingPurchasesCount:
          (json['pending_purchases_count'] as num?)?.toInt() ?? 0,
      shareValue: (json['share_value'] as num?)?.toDouble() ?? 100.0,
    );

Map<String, dynamic> _$$DashboardShareSummaryImplToJson(
        _$DashboardShareSummaryImpl instance) =>
    <String, dynamic>{
      'share_account_number': instance.shareAccountNumber,
      'total_shares': instance.totalShares,
      'total_share_capital': instance.totalShareCapital,
      'pending_purchases_count': instance.pendingPurchasesCount,
      'share_value': instance.shareValue,
    };

_$DashboardSummaryImpl _$$DashboardSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$DashboardSummaryImpl(
      agentCard: AgentUser.fromJson(json['agent_card'] as Map<String, dynamic>),
      kpis: DashboardKpis.fromJson(json['kpis'] as Map<String, dynamic>),
      careerSnapshot: CareerSnapshot.fromJson(
          json['career_snapshot'] as Map<String, dynamic>),
      pendingFollowUps: (json['pending_follow_ups'] as List<dynamic>?)
              ?.map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <LeadModel>[],
      recentLeads: (json['recent_leads'] as List<dynamic>?)
              ?.map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <LeadModel>[],
      recentCommissions: (json['recent_commissions'] as List<dynamic>?)
              ?.map((e) => CommissionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CommissionModel>[],
      shareSummary: json['share_summary'] == null
          ? null
          : DashboardShareSummary.fromJson(
              json['share_summary'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$DashboardSummaryImplToJson(
        _$DashboardSummaryImpl instance) =>
    <String, dynamic>{
      'agent_card': instance.agentCard.toJson(),
      'kpis': instance.kpis.toJson(),
      'career_snapshot': instance.careerSnapshot.toJson(),
      'pending_follow_ups':
          instance.pendingFollowUps.map((e) => e.toJson()).toList(),
      'recent_leads': instance.recentLeads.map((e) => e.toJson()).toList(),
      'recent_commissions':
          instance.recentCommissions.map((e) => e.toJson()).toList(),
      'share_summary': instance.shareSummary?.toJson(),
    };
