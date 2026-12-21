// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'career_evaluation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TargetAchievementBreakdownImpl _$$TargetAchievementBreakdownImplFromJson(
        Map<String, dynamic> json) =>
    _$TargetAchievementBreakdownImpl(
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0.0,
      grossDeposits: (json['gross_deposits'] as num?)?.toDouble() ?? 0.0,
      rawRdAmount: (json['raw_rd_amount'] as num?)?.toDouble() ?? 0.0,
      rawFdAmount: (json['raw_fd_amount'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$TargetAchievementBreakdownImplToJson(
        _$TargetAchievementBreakdownImpl instance) =>
    <String, dynamic>{
      'target_amount': instance.targetAmount,
      'gross_deposits': instance.grossDeposits,
      'raw_rd_amount': instance.rawRdAmount,
      'raw_fd_amount': instance.rawFdAmount,
    };

_$PerformanceMetricsSnapshotImpl _$$PerformanceMetricsSnapshotImplFromJson(
        Map<String, dynamic> json) =>
    _$PerformanceMetricsSnapshotImpl(
      tenureMonths: (json['tenure_months'] as num?)?.toInt() ?? 0,
      activeCustomers: (json['active_customers'] as num?)?.toInt() ?? 0,
      totalCustomers: (json['total_customers'] as num?)?.toInt() ?? 0,
      totalDepositsCount: (json['total_deposits_count'] as num?)?.toInt() ?? 0,
      totalDepositsAmount:
          (json['total_deposits_amount'] as num?)?.toDouble() ?? 0.0,
      paidCollectionsAmount:
          (json['paid_collections_amount'] as num?)?.toDouble() ?? 0.0,
      totalCommissionsEarned:
          (json['total_commissions_earned'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$PerformanceMetricsSnapshotImplToJson(
        _$PerformanceMetricsSnapshotImpl instance) =>
    <String, dynamic>{
      'tenure_months': instance.tenureMonths,
      'active_customers': instance.activeCustomers,
      'total_customers': instance.totalCustomers,
      'total_deposits_count': instance.totalDepositsCount,
      'total_deposits_amount': instance.totalDepositsAmount,
      'paid_collections_amount': instance.paidCollectionsAmount,
      'total_commissions_earned': instance.totalCommissionsEarned,
    };

_$EligibilityCriteriaSnapshotImpl _$$EligibilityCriteriaSnapshotImplFromJson(
        Map<String, dynamic> json) =>
    _$EligibilityCriteriaSnapshotImpl(
      requiredTeamDeposit:
          (json['required_team_deposit'] as num?)?.toDouble() ?? 0.0,
      actualTeamDeposit:
          (json['actual_team_deposit'] as num?)?.toDouble() ?? 0.0,
      isTeamDepositMet: json['is_team_deposit_met'] as bool? ?? false,
      requiredIndividualDeposit:
          (json['required_individual_deposit'] as num?)?.toDouble() ?? 0.0,
      actualIndividualDeposit:
          (json['actual_individual_deposit'] as num?)?.toDouble() ?? 0.0,
      isIndividualDepositMet:
          json['is_individual_deposit_met'] as bool? ?? false,
      requiredQualifyingFacilitators:
          (json['required_qualifying_facilitators'] as num?)?.toInt() ?? 0,
      actualQualifyingFacilitators:
          (json['actual_qualifying_facilitators'] as num?)?.toInt() ?? 0,
      isFacilitatorsMet: json['is_facilitators_met'] as bool? ?? false,
      requiredConvertedLeads:
          (json['required_converted_leads'] as num?)?.toInt() ?? 10,
      actualConvertedLeads:
          (json['actual_converted_leads'] as num?)?.toInt() ?? 0,
      isConvertedLeadsMet: json['is_converted_leads_met'] as bool? ?? false,
    );

Map<String, dynamic> _$$EligibilityCriteriaSnapshotImplToJson(
        _$EligibilityCriteriaSnapshotImpl instance) =>
    <String, dynamic>{
      'required_team_deposit': instance.requiredTeamDeposit,
      'actual_team_deposit': instance.actualTeamDeposit,
      'is_team_deposit_met': instance.isTeamDepositMet,
      'required_individual_deposit': instance.requiredIndividualDeposit,
      'actual_individual_deposit': instance.actualIndividualDeposit,
      'is_individual_deposit_met': instance.isIndividualDepositMet,
      'required_qualifying_facilitators':
          instance.requiredQualifyingFacilitators,
      'actual_qualifying_facilitators': instance.actualQualifyingFacilitators,
      'is_facilitators_met': instance.isFacilitatorsMet,
      'required_converted_leads': instance.requiredConvertedLeads,
      'actual_converted_leads': instance.actualConvertedLeads,
      'is_converted_leads_met': instance.isConvertedLeadsMet,
    };

_$CareerEvaluationModelImpl _$$CareerEvaluationModelImplFromJson(
        Map<String, dynamic> json) =>
    _$CareerEvaluationModelImpl(
      period: json['period'] as String? ?? '',
      currentRank: AgentRankSummary.fromJson(
          json['current_rank'] as Map<String, dynamic>),
      nextRank: json['next_rank'] == null
          ? null
          : AgentRankSummary.fromJson(
              json['next_rank'] as Map<String, dynamic>),
      compositeScore: (json['composite_score'] as num?)?.toDouble() ?? 0.0,
      eligibilityBadge: $enumDecodeNullable(
              _$CareerEligibilityBadgeEnumMap, json['eligibility_badge'],
              unknownValue: CareerEligibilityBadge.inProgress) ??
          CareerEligibilityBadge.inProgress,
      hasPendingPromotionRequest:
          json['has_pending_promotion_request'] as bool? ?? false,
      targetAchievement: TargetAchievementBreakdown.fromJson(
          json['target_achievement'] as Map<String, dynamic>),
      performanceMetrics: PerformanceMetricsSnapshot.fromJson(
          json['performance_metrics'] as Map<String, dynamic>),
      eligibilityCriteria: EligibilityCriteriaSnapshot.fromJson(
          json['eligibility_criteria'] as Map<String, dynamic>),
      requestedAt: json['requested_at'] == null
          ? null
          : DateTime.parse(json['requested_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$CareerEvaluationModelImplToJson(
        _$CareerEvaluationModelImpl instance) =>
    <String, dynamic>{
      'period': instance.period,
      'current_rank': instance.currentRank.toJson(),
      'next_rank': instance.nextRank?.toJson(),
      'composite_score': instance.compositeScore,
      'eligibility_badge':
          _$CareerEligibilityBadgeEnumMap[instance.eligibilityBadge]!,
      'has_pending_promotion_request': instance.hasPendingPromotionRequest,
      'target_achievement': instance.targetAchievement.toJson(),
      'performance_metrics': instance.performanceMetrics.toJson(),
      'eligibility_criteria': instance.eligibilityCriteria.toJson(),
      'requested_at': instance.requestedAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$CareerEligibilityBadgeEnumMap = {
  CareerEligibilityBadge.inProgress: 'IN PROGRESS',
  CareerEligibilityBadge.eligibleForPromotion: 'ELIGIBLE FOR PROMOTION',
  CareerEligibilityBadge.underReview: 'UNDER REVIEW',
};
