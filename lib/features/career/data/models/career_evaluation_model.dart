import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/config/constants.dart';
import '../../../lookups/data/models/agent_rank_model.dart';

part 'career_evaluation_model.freezed.dart';
part 'career_evaluation_model.g.dart';

/// Semantic eligibility badge shown on the Career screen.
enum CareerEligibilityBadge {
  @JsonValue('IN PROGRESS') inProgress,
  @JsonValue('ELIGIBLE FOR PROMOTION') eligibleForPromotion,
  @JsonValue('UNDER REVIEW') underReview,
}

extension CareerEligibilityBadgeX on CareerEligibilityBadge {
  String get apiValue => switch (this) {
        CareerEligibilityBadge.inProgress => 'IN PROGRESS',
        CareerEligibilityBadge.eligibleForPromotion => 'ELIGIBLE FOR PROMOTION',
        CareerEligibilityBadge.underReview => 'UNDER REVIEW',
      };

  String get label => apiValue;

  /// One word form used in tight pills.
  String get shortLabel => switch (this) {
        CareerEligibilityBadge.inProgress => 'In Progress',
        CareerEligibilityBadge.eligibleForPromotion => 'Eligible',
        CareerEligibilityBadge.underReview => 'Under Review',
      };
}

/// Exact target composition rule:
///
/// * RD minimum 10%:  `rawRdAmount >= 0.10 * targetAmount`
/// * FD maximum 90%:  `eligibleFd = min(rawFdAmount, 0.90 * targetAmount)`
/// * `eligibleDeposits = rawRdAmount + eligibleFd`
/// * `remainingAmount  = max(0, targetAmount - eligibleDeposits)`
@freezed
class TargetAchievementBreakdown with _$TargetAchievementBreakdown {
  const TargetAchievementBreakdown._();

  const factory TargetAchievementBreakdown({
    @Default(0.0) double targetAmount,
    @Default(0.0) double grossDeposits,
    /// Sum of all Recurring Deposit amounts.
    @Default(0.0) double rawRdAmount,
    /// Sum of all Fixed Deposit amounts (before the 90% cap).
    @Default(0.0) double rawFdAmount,
  }) = _TargetAchievementBreakdown;

  factory TargetAchievementBreakdown.fromJson(Map<String, dynamic> json) =>
      _$TargetAchievementBreakdownFromJson(json);

  /// `0.10 * targetAmount`
  double get minRequiredRdAmount => targetAmount * AppConstants.rdMinRatio;

  /// `0.90 * targetAmount`
  double get maxAllowedFdAmount => targetAmount * AppConstants.fdMaxCapRatio;

  /// `min(rawFdAmount, 0.90 * targetAmount)`
  double get cappedFdEligibleAmount =>
      math.min(rawFdAmount, maxAllowedFdAmount);

  /// `rawRdAmount + cappedFdEligibleAmount`
  double get eligibleDeposits => rawRdAmount + cappedFdEligibleAmount;

  /// `max(0, targetAmount - eligibleDeposits)`
  double get remainingAmount =>
      math.max(0.0, targetAmount - eligibleDeposits);

  /// `0 – 100`
  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    final double raw = (eligibleDeposits / targetAmount) * 100;
    return raw.clamp(0.0, 100.0);
  }

  /// `rawRdAmount >= 0.10 * targetAmount` (0.01 tolerance for float noise).
  bool get isRdMinMet => rawRdAmount + 0.01 >= minRequiredRdAmount;

  /// `rawFdAmount > 0.90 * targetAmount`
  bool get isFdCapped => rawFdAmount > maxAllowedFdAmount + 0.01;

  /// Amount of FD excluded from the target calculation by the 90% cap.
  double get fdExcessAmount => math.max(0.0, rawFdAmount - maxAllowedFdAmount);

  /// How much more RD is needed to satisfy the 10% floor.
  double get rdShortfallAmount =>
      math.max(0.0, minRequiredRdAmount - rawRdAmount);

  /// Conditions that are still incomplete (rendered as a bullet list).
  List<String> get unmetConditions {
    final List<String> conditions = <String>[];
    if (!isRdMinMet) {
      conditions.add(
        'RD minimum 10% not met - add '
        '${_rupees(rdShortfallAmount)} more in Recurring Deposits.',
      );
    }
    if (remainingAmount > 0.01) {
      conditions.add(
        '${_rupees(remainingAmount)} still remaining to reach the target.',
      );
    }
    return conditions;
  }

  static String _rupees(double value) =>
      '₹${value.toStringAsFixed(0)}';
}

/// Performance numbers snapshot used by the composite score.
@freezed
class PerformanceMetricsSnapshot with _$PerformanceMetricsSnapshot {
  const PerformanceMetricsSnapshot._();

  const factory PerformanceMetricsSnapshot({
    @Default(0) int tenureMonths,
    @Default(0) int activeCustomers,
    @Default(0) int totalCustomers,
    @Default(0) int totalDepositsCount,
    @Default(0.0) double totalDepositsAmount,
    @Default(0.0) double paidCollectionsAmount,
    @Default(0.0) double totalCommissionsEarned,
  }) = _PerformanceMetricsSnapshot;

  factory PerformanceMetricsSnapshot.fromJson(Map<String, dynamic> json) =>
      _$PerformanceMetricsSnapshotFromJson(json);

  double get activeCustomerRatio =>
      totalCustomers == 0 ? 0 : activeCustomers / totalCustomers;
}

/// Promotion eligibility checklist (team / individual / facilitators / leads).
@freezed
class EligibilityCriteriaSnapshot with _$EligibilityCriteriaSnapshot {
  const EligibilityCriteriaSnapshot._();

  const factory EligibilityCriteriaSnapshot({
    @Default(0.0) double requiredTeamDeposit,
    @Default(0.0) double actualTeamDeposit,
    @Default(false) bool isTeamDepositMet,
    @Default(0.0) double requiredIndividualDeposit,
    @Default(0.0) double actualIndividualDeposit,
    @Default(false) bool isIndividualDepositMet,
    @Default(0) int requiredQualifyingFacilitators,
    @Default(0) int actualQualifyingFacilitators,
    @Default(false) bool isFacilitatorsMet,
    @JsonKey(name: 'required_converted_leads')
    @Default(10) int requiredConvertedLeads,
    @JsonKey(name: 'actual_converted_leads')
    @Default(0) int actualConvertedLeads,
    @JsonKey(name: 'is_converted_leads_met')
    @Default(false) bool isConvertedLeadsMet,
  }) = _EligibilityCriteriaSnapshot;

  factory EligibilityCriteriaSnapshot.fromJson(Map<String, dynamic> json) =>
      _$EligibilityCriteriaSnapshotFromJson(json);

  bool get allMet =>
      isTeamDepositMet &&
      isIndividualDepositMet &&
      isFacilitatorsMet &&
      (requiredConvertedLeads == 0 || isConvertedLeadsMet);

  int get metCount =>
      (isTeamDepositMet ? 1 : 0) +
      (isIndividualDepositMet ? 1 : 0) +
      (isFacilitatorsMet ? 1 : 0) +
      (isConvertedLeadsMet ? 1 : 0);
}

/// `GET /api/v1/agent/career/evaluation` response.
@freezed
class CareerEvaluationModel with _$CareerEvaluationModel {
  const CareerEvaluationModel._();

  const factory CareerEvaluationModel({
    /// `YYYY-MM`
    @Default('') String period,
    required AgentRankSummary currentRank,
    AgentRankSummary? nextRank,
    /// `0 – 100`
    @Default(0.0) double compositeScore,
    @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
    @Default(CareerEligibilityBadge.inProgress)
    CareerEligibilityBadge eligibilityBadge,
    @Default(false) bool hasPendingPromotionRequest,
    required TargetAchievementBreakdown targetAchievement,
    required PerformanceMetricsSnapshot performanceMetrics,
    required EligibilityCriteriaSnapshot eligibilityCriteria,
    DateTime? requestedAt,
    DateTime? updatedAt,
  }) = _CareerEvaluationModel;

  factory CareerEvaluationModel.fromJson(Map<String, dynamic> json) =>
      _$CareerEvaluationModelFromJson(json);

  /// Evaluation half of the "Request Promotion" CTA rule (the other half is
  /// `currentAgent.isActive`, checked against `authNotifierProvider`).
  bool get canRequestPromotion =>
      eligibilityBadge == CareerEligibilityBadge.eligibleForPromotion &&
      !hasPendingPromotionRequest;
}
