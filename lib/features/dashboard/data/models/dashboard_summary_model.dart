import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../auth/data/models/agent_user_model.dart';
import '../../../career/data/models/career_evaluation_model.dart';
import '../../../commissions/data/models/commission_model.dart';
import '../../../leads/data/models/lead_model.dart';

part 'dashboard_summary_model.freezed.dart';
part 'dashboard_summary_model.g.dart';

/// 2x2 KPI grid numbers.
@freezed
class DashboardKpis with _$DashboardKpis {
  const factory DashboardKpis({
    /// My Business Leads (total count).
    @Default(0) int totalLeads,
    /// `+X new` pill.
    @Default(0) int newLeadsCount,
    /// Converted Leads count.
    @Default(0) int convertedLeads,
    /// `converted / total * 100`.
    @Default(0.0) double conversionRate,
    /// `₹` sum of `PENDING` commissions.
    @Default(0.0) double pendingCommissionAmount,
    /// `₹` sum of `APPROVED + PAYABLE + PAID` commissions.
    @Default(0.0) double earnedCommissionAmount,
    @Default(0) int dueTodayFollowUps,
    @Default(0) int overdueFollowUps,
    @Default(0) int totalDownlines,
  }) = _DashboardKpis;

  factory DashboardKpis.fromJson(Map<String, dynamic> json) =>
      _$DashboardKpisFromJson(json);
}

/// Career strip rendered on the dashboard.
@freezed
class CareerSnapshot with _$CareerSnapshot {
  const factory CareerSnapshot({
    @Default('') String currentRankName,
    @Default(0) int currentRankLevel,
    String? nextRankName,
    int? nextRankLevel,
    /// `0 – 100`
    @Default(0.0) double compositeScore,
    /// `0 – 100`
    @Default(0.0) double progressPercentage,
    @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
    @Default(CareerEligibilityBadge.inProgress)
    CareerEligibilityBadge eligibilityBadge,
  }) = _CareerSnapshot;

  factory CareerSnapshot.fromJson(Map<String, dynamic> json) =>
      _$CareerSnapshotFromJson(json);
}

/// `GET /api/v1/agent/dashboard` response.
@freezed
class DashboardSummary with _$DashboardSummary {
  const factory DashboardSummary({
    required AgentUser agentCard,
    required DashboardKpis kpis,
    required CareerSnapshot careerSnapshot,
    @Default(<LeadModel>[]) List<LeadModel> pendingFollowUps,
    @Default(<LeadModel>[]) List<LeadModel> recentLeads,
    @Default(<CommissionModel>[]) List<CommissionModel> recentCommissions,
  }) = _DashboardSummary;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      _$DashboardSummaryFromJson(json);
}
