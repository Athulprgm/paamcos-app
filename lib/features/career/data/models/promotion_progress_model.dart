import 'package:flutter/foundation.dart';

/// Helper parsers that accept numeric JSON values serialized as num or String.
double _asDouble(dynamic value, [double fallback = 0.0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim()) ?? fallback;
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim()) ?? fallback;
}

bool _asBool(dynamic value, [bool fallback = false]) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final String raw = value.toString().trim().toLowerCase();
  if (raw == 'true' || raw == '1' || raw == 'yes') return true;
  if (raw == 'false' || raw == '0' || raw == 'no') return false;
  return fallback;
}

@immutable
class PromotionRankInfo {
  const PromotionRankInfo({
    required this.id,
    required this.name,
    required this.code,
    required this.level,
  });

  final int id;
  final String name;
  final String code;
  final int level;

  factory PromotionRankInfo.fromJson(Map<String, dynamic> json) {
    return PromotionRankInfo(
      id: _asInt(json['id']),
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      level: _asInt(json['level']),
    );
  }
}

@immutable
class PromotionCompositionModel {
  const PromotionCompositionModel({
    this.enabled = true,
    this.basis = 'weighted',
    this.mode = 'minimum',
    this.mandatoryFdPercentage = 90.0,
    this.mandatoryRdPercentage = 10.0,
    this.fdActualAmount = 0.0,
    this.fdWeightedAmount = 0.0,
    this.fdRequiredAmount = 0.0,
    this.fdRemainingAmount = 0.0,
    this.fdSharePercentage = 0.0,
    this.fdMet = false,
    this.rdActualAmount = 0.0,
    this.rdWeightedAmount = 0.0,
    this.rdRequiredAmount = 0.0,
    this.rdRemainingAmount = 0.0,
    this.rdSharePercentage = 0.0,
    this.rdMet = false,
    this.ddActualAmount = 0.0,
    this.ddWeightedAmount = 0.0,
    this.compositionMet = false,
  });

  final bool enabled;
  final String basis;
  final String mode;
  final double mandatoryFdPercentage;
  final double mandatoryRdPercentage;
  final double fdActualAmount;
  final double fdWeightedAmount;
  final double fdRequiredAmount;
  final double fdRemainingAmount;
  final double fdSharePercentage;
  final bool fdMet;
  final double rdActualAmount;
  final double rdWeightedAmount;
  final double rdRequiredAmount;
  final double rdRemainingAmount;
  final double rdSharePercentage;
  final bool rdMet;
  final double ddActualAmount;
  final double ddWeightedAmount;
  final bool compositionMet;

  /// Server-selected FD value matching configured basis ('weighted' or 'actual').
  double get displayFdValue =>
      basis == 'actual' ? fdActualAmount : fdWeightedAmount;

  /// Server-selected RD value matching configured basis ('weighted' or 'actual').
  double get displayRdValue =>
      basis == 'actual' ? rdActualAmount : rdWeightedAmount;

  factory PromotionCompositionModel.fromJson(Map<String, dynamic> json) {
    return PromotionCompositionModel(
      enabled: _asBool(json['enabled'], true),
      basis: (json['basis'] ?? 'weighted').toString(),
      mode: (json['mode'] ?? 'minimum').toString(),
      mandatoryFdPercentage: _asDouble(json['mandatory_fd_percentage'], 90.0),
      mandatoryRdPercentage: _asDouble(json['mandatory_rd_percentage'], 10.0),
      fdActualAmount: _asDouble(json['fd_actual_amount']),
      fdWeightedAmount: _asDouble(json['fd_weighted_amount']),
      fdRequiredAmount: _asDouble(json['fd_required_amount']),
      fdRemainingAmount: _asDouble(json['fd_remaining_amount']),
      fdSharePercentage: _asDouble(json['fd_share_percentage']),
      fdMet: _asBool(json['fd_met']),
      rdActualAmount: _asDouble(json['rd_actual_amount']),
      rdWeightedAmount: _asDouble(json['rd_weighted_amount']),
      rdRequiredAmount: _asDouble(json['rd_required_amount']),
      rdRemainingAmount: _asDouble(json['rd_remaining_amount']),
      rdSharePercentage: _asDouble(json['rd_share_percentage']),
      rdMet: _asBool(json['rd_met']),
      ddActualAmount: _asDouble(json['dd_actual_amount']),
      ddWeightedAmount: _asDouble(json['dd_weighted_amount']),
      compositionMet: _asBool(json['composition_met']),
    );
  }
}

@immutable
class SchemeContributionBreakdownModel {
  const SchemeContributionBreakdownModel({
    this.schemeId,
    required this.schemeName,
    this.schemeCode = '',
    required this.schemeType,
    this.tenureYears = 0,
    this.weightagePercentage = 0.0,
    this.count = 0,
    this.actualAmount = 0.0,
    this.creditedAmount = 0.0,
  });

  final int? schemeId;
  final String schemeName;
  final String schemeCode;
  final String schemeType;
  final int tenureYears;
  final double weightagePercentage;
  final int count;
  final double actualAmount;
  final double creditedAmount;

  factory SchemeContributionBreakdownModel.fromJson(Map<String, dynamic> json) {
    return SchemeContributionBreakdownModel(
      schemeId: json['scheme_id'] == null ? null : _asInt(json['scheme_id']),
      schemeName: (json['scheme_name'] ?? '').toString(),
      schemeCode: (json['scheme_code'] ?? '').toString(),
      schemeType: (json['scheme_type'] ?? '').toString(),
      tenureYears: _asInt(json['tenure_years']),
      weightagePercentage: _asDouble(json['weightage_percentage']),
      count: _asInt(json['count']),
      actualAmount: _asDouble(json['actual_amount']),
      creditedAmount: _asDouble(json['credited_amount']),
    );
  }
}

/// Authoritative server-calculated promotion target progress model.
/// Flutter MUST display these server-calculated values without recalculating eligibility.
@immutable
class PromotionProgressModel {
  const PromotionProgressModel({
    required this.agentId,
    required this.periodKey,
    this.ruleVersion = 1,
    this.calculatedAt,
    this.currentRank,
    this.nextRank,
    this.requiredTargetAmount = 0.0,
    this.totalActualDepositAmount = 0.0,
    this.totalAchievedAmount = 0.0,
    this.remainingTargetAmount = 0.0,
    this.progressPercentage = 0.0,
    this.personalContribution = 0.0,
    this.downlineContribution = 0.0,
    this.manualAdjustmentAmount = 0.0,
    this.carryForwardAmount = 0.0,
    this.eligibleLeadCount = 0,
    this.eligibleDepositCount = 0,
    this.composition = const PromotionCompositionModel(),
    this.contributionScope = 'both',
    this.rdCalculationBasis = 'contracted_amount',
    this.carryForwardMode = 'full',
    this.downlineCriteriaMet = true,
    this.isEligible = false,
    this.eligibilityStatus = 'in_progress',
    this.pendingReviewCount = 0,
    this.pendingRequirements = const <String>[],
    this.schemeBreakdown = const <SchemeContributionBreakdownModel>[],
    this.hasPendingPromotionRequest = false,
    this.canRequestPromotion = false,
  });

  final int agentId;
  final String periodKey;
  final int ruleVersion;
  final DateTime? calculatedAt;
  final PromotionRankInfo? currentRank;
  final PromotionRankInfo? nextRank;
  final double requiredTargetAmount;
  final double totalActualDepositAmount;
  final double totalAchievedAmount;
  final double remainingTargetAmount;
  final double progressPercentage;
  final double personalContribution;
  final double downlineContribution;
  final double manualAdjustmentAmount;
  final double carryForwardAmount;
  final int eligibleLeadCount;
  final int eligibleDepositCount;
  final PromotionCompositionModel composition;
  final String contributionScope;
  final String rdCalculationBasis;
  final String carryForwardMode;
  final bool downlineCriteriaMet;
  final bool isEligible;
  final String eligibilityStatus;
  final int pendingReviewCount;
  final List<String> pendingRequirements;
  final List<SchemeContributionBreakdownModel> schemeBreakdown;
  final bool hasPendingPromotionRequest;
  final bool canRequestPromotion;

  String get statusLabel => switch (eligibilityStatus) {
        'eligible' => 'ELIGIBLE FOR PROMOTION',
        'pending_review' => 'UNDER REVIEW',
        'review_required' => 'REVIEW REQUIRED',
        'promoted' => 'PROMOTED',
        'max_rank' => 'HIGHEST RANK',
        _ => 'IN PROGRESS',
      };

  factory PromotionProgressModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> compMap = json['composition'] is Map
        ? Map<String, dynamic>.from(json['composition'] as Map)
        : const <String, dynamic>{};

    final List<dynamic> reqRaw =
        json['pending_requirements'] is List ? json['pending_requirements'] as List : const <dynamic>[];
    final List<dynamic> schemeRaw =
        json['scheme_breakdown'] is List ? json['scheme_breakdown'] as List : const <dynamic>[];

    return PromotionProgressModel(
      agentId: _asInt(json['agent_id']),
      periodKey: (json['period_key'] ?? 'ALL').toString(),
      ruleVersion: _asInt(json['rule_version'], 1),
      calculatedAt: json['calculated_at'] != null
          ? DateTime.tryParse(json['calculated_at'].toString())
          : null,
      currentRank: json['current_rank'] is Map
          ? PromotionRankInfo.fromJson(
              Map<String, dynamic>.from(json['current_rank'] as Map),
            )
          : null,
      nextRank: json['next_rank'] is Map
          ? PromotionRankInfo.fromJson(
              Map<String, dynamic>.from(json['next_rank'] as Map),
            )
          : null,
      requiredTargetAmount: _asDouble(json['required_target_amount']),
      totalActualDepositAmount: _asDouble(json['total_actual_deposit_amount']),
      totalAchievedAmount: _asDouble(json['total_achieved_amount']),
      remainingTargetAmount: _asDouble(json['remaining_target_amount']),
      progressPercentage: _asDouble(json['progress_percentage']),
      personalContribution: _asDouble(json['personal_contribution']),
      downlineContribution: _asDouble(json['downline_contribution']),
      manualAdjustmentAmount: _asDouble(json['manual_adjustment_amount']),
      carryForwardAmount: _asDouble(json['carry_forward_amount']),
      eligibleLeadCount: _asInt(json['eligible_lead_count']),
      eligibleDepositCount: _asInt(json['eligible_deposit_count']),
      composition: PromotionCompositionModel.fromJson(compMap),
      contributionScope: (json['contribution_scope'] ?? 'both').toString(),
      rdCalculationBasis:
          (json['rd_calculation_basis'] ?? 'contracted_amount').toString(),
      carryForwardMode: (json['carry_forward_mode'] ?? 'full').toString(),
      downlineCriteriaMet: _asBool(json['downline_criteria_met'], true),
      isEligible: _asBool(json['is_eligible']),
      eligibilityStatus: (json['eligibility_status'] ?? 'in_progress').toString(),
      pendingReviewCount: _asInt(json['pending_review_count']),
      pendingRequirements: reqRaw.map((dynamic e) => e.toString()).toList(),
      schemeBreakdown: schemeRaw
          .whereType<Map<dynamic, dynamic>>()
          .map((Map<dynamic, dynamic> e) => SchemeContributionBreakdownModel.fromJson(
                Map<String, dynamic>.from(e),
              ))
          .toList(),
      hasPendingPromotionRequest: _asBool(json['has_pending_promotion_request']),
      canRequestPromotion: _asBool(json['can_request_promotion']),
    );
  }
}

/// Lead-wise promotion contribution statement entry returned by backend API.
@immutable
class PromotionContributionItemModel {
  const PromotionContributionItemModel({
    required this.id,
    required this.contributionNumber,
    required this.customerName,
    this.customerNumber = '',
    this.leadId,
    this.leadReference,
    this.depositId,
    this.depositNumber = '',
    required this.schemeName,
    this.schemeCode = '',
    required this.schemeType,
    this.tenureYears = 0,
    this.tenureMonths = 0,
    this.originalDepositAmount = 0.0,
    this.eligibleDepositAmount = 0.0,
    this.appliedWeightagePercentage = 0.0,
    this.creditedAmount = 0.0,
    this.contributionType = 'personal',
    this.downlineDepth = 0,
    this.sourceAgentName = '',
    this.sourceAgentCode = '',
    this.calculationBasis = 'deposit_principal',
    this.ruleVersion = 1,
    this.isRankOverride = false,
    this.verificationStatus = 'verified',
    this.status = 'credited',
    this.isFinalized = false,
    this.requiresPostPromotionReview = false,
    this.postPromotionReviewStatus,
    this.reversalReason,
    this.transactionDate,
    this.periodKey = 'ALL',
  });

  final int id;
  final String contributionNumber;
  final String customerName;
  final String customerNumber;
  final int? leadId;
  final String? leadReference;
  final int? depositId;
  final String depositNumber;
  final String schemeName;
  final String schemeCode;
  final String schemeType;
  final int tenureYears;
  final int tenureMonths;
  final double originalDepositAmount;
  final double eligibleDepositAmount;
  final double appliedWeightagePercentage;
  final double creditedAmount;
  final String contributionType;
  final int downlineDepth;
  final String sourceAgentName;
  final String sourceAgentCode;
  final String calculationBasis;
  final int ruleVersion;
  final bool isRankOverride;
  final String verificationStatus;
  final String status;
  final bool isFinalized;
  final bool requiresPostPromotionReview;
  final String? postPromotionReviewStatus;
  final String? reversalReason;
  final DateTime? transactionDate;
  final String periodKey;

  String get tenureDisplay =>
      tenureYears >= 1 ? '$tenureYears Yr${tenureYears == 1 ? '' : 's'}' : '$tenureMonths Mo';

  bool get isCredited => status.toLowerCase() == 'credited';
  bool get isReversed => status.toLowerCase() == 'reversed';
  bool get isPersonal => contributionType.toLowerCase() == 'personal';

  factory PromotionContributionItemModel.fromJson(Map<String, dynamic> json) {
    return PromotionContributionItemModel(
      id: _asInt(json['id']),
      contributionNumber: (json['contribution_number'] ?? '').toString(),
      customerName: (json['customer_name'] ?? 'N/A').toString(),
      customerNumber: (json['customer_number'] ?? '').toString(),
      leadId: json['lead_id'] == null ? null : _asInt(json['lead_id']),
      leadReference: json['lead_reference']?.toString(),
      depositId: json['deposit_id'] == null ? null : _asInt(json['deposit_id']),
      depositNumber: (json['deposit_number'] ?? '').toString(),
      schemeName: (json['scheme_name'] ?? '').toString(),
      schemeCode: (json['scheme_code'] ?? '').toString(),
      schemeType: (json['scheme_type'] ?? '').toString(),
      tenureYears: _asInt(json['tenure_years']),
      tenureMonths: _asInt(json['tenure_months']),
      originalDepositAmount: _asDouble(json['original_deposit_amount']),
      eligibleDepositAmount: _asDouble(json['eligible_deposit_amount']),
      appliedWeightagePercentage:
          _asDouble(json['applied_weightage_percentage']),
      creditedAmount: _asDouble(json['credited_amount']),
      contributionType: (json['contribution_type'] ?? 'personal').toString(),
      downlineDepth: _asInt(json['downline_depth']),
      sourceAgentName: (json['source_agent_name'] ?? '').toString(),
      sourceAgentCode: (json['source_agent_code'] ?? '').toString(),
      calculationBasis:
          (json['calculation_basis'] ?? 'deposit_principal').toString(),
      ruleVersion: _asInt(json['rule_version'], 1),
      isRankOverride: _asBool(json['is_rank_override']),
      verificationStatus: (json['verification_status'] ?? 'verified').toString(),
      status: (json['status'] ?? 'credited').toString(),
      isFinalized: _asBool(json['is_finalized']),
      requiresPostPromotionReview:
          _asBool(json['requires_post_promotion_review']),
      postPromotionReviewStatus: json['post_promotion_review_status']?.toString(),
      reversalReason: json['reversal_reason']?.toString(),
      transactionDate: json['transaction_date'] != null
          ? DateTime.tryParse(json['transaction_date'].toString())
          : null,
      periodKey: (json['period_key'] ?? 'ALL').toString(),
    );
  }
}

@immutable
class PromotionStatementFilter {
  const PromotionStatementFilter({
    this.contributionType,
    this.schemeType,
    this.status,
    this.page = 1,
  });

  final String? contributionType;
  final String? schemeType;
  final String? status;
  final int page;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PromotionStatementFilter &&
        other.contributionType == contributionType &&
        other.schemeType == schemeType &&
        other.status == status &&
        other.page == page;
  }

  @override
  int get hashCode => Object.hash(contributionType, schemeType, status, page);
}

@immutable
class PromotionContributionsPageModel {
  const PromotionContributionsPageModel({
    this.totalActualDepositAmount = 0.0,
    this.totalAchievedAmount = 0.0,
    this.requiredTargetAmount = 0.0,
    this.remainingTargetAmount = 0.0,
    this.progressPercentage = 0.0,
    this.personalContribution = 0.0,
    this.downlineContribution = 0.0,
    this.eligibleLeadCount = 0,
    this.items = const <PromotionContributionItemModel>[],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  final double totalActualDepositAmount;
  final double totalAchievedAmount;
  final double requiredTargetAmount;
  final double remainingTargetAmount;
  final double progressPercentage;
  final double personalContribution;
  final double downlineContribution;
  final int eligibleLeadCount;
  final List<PromotionContributionItemModel> items;
  final int currentPage;
  final int lastPage;
  final int total;

  factory PromotionContributionsPageModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> summary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : const <String, dynamic>{};
    final Map<String, dynamic> meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    final List<dynamic> dataRaw =
        json['data'] is List ? json['data'] as List : const <dynamic>[];

    return PromotionContributionsPageModel(
      totalActualDepositAmount: _asDouble(summary['total_actual_deposit_amount']),
      totalAchievedAmount: _asDouble(summary['total_achieved_amount']),
      requiredTargetAmount: _asDouble(summary['required_target_amount']),
      remainingTargetAmount: _asDouble(summary['remaining_target_amount']),
      progressPercentage: _asDouble(summary['progress_percentage']),
      personalContribution: _asDouble(summary['personal_contribution']),
      downlineContribution: _asDouble(summary['downline_contribution']),
      eligibleLeadCount: _asInt(summary['eligible_lead_count']),
      items: dataRaw
          .whereType<Map<dynamic, dynamic>>()
          .map((Map<dynamic, dynamic> e) =>
              PromotionContributionItemModel.fromJson(
                Map<String, dynamic>.from(e),
              ))
          .toList(),
      currentPage: _asInt(meta['current_page'], 1),
      lastPage: _asInt(meta['last_page'], 1),
      total: _asInt(meta['total']),
    );
  }
}
