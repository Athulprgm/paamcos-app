import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';

class CareerRepository {
  const CareerRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser get _currentAgent =>
      ref.read(authNotifierProvider).valueOrNull ??
      MockAgentDatabase.instance.sessionAgent ??
      MockAgentDatabase.instance.primaryDemoAgent;

  Future<CareerEvaluationModel> fetchEvaluation({String? period}) async {
    final String p = period ?? DatePeriodUtils.currentPeriod();

    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.careerEvaluation(
        agent: _currentAgent,
        period: p,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.careerEvaluation,
        queryParameters: <String, dynamic>{'period': p},
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return CareerEvaluationModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PromotionProgressModel> fetchPromotionProgress({
    String? periodKey,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final CareerEvaluationModel eval =
          MockAgentDatabase.instance.careerEvaluation(
        agent: _currentAgent,
        period: DatePeriodUtils.currentPeriod(),
      );
      return PromotionProgressModel(
        agentId: _currentAgent.id,
        periodKey: periodKey ?? 'ALL',
        ruleVersion: 1,
        currentRank: PromotionRankInfo(
          id: eval.currentRank.id,
          name: eval.currentRank.name,
          code: eval.currentRank.code,
          level: eval.currentRank.level,
        ),
        nextRank: eval.nextRank != null
            ? PromotionRankInfo(
                id: eval.nextRank!.id,
                name: eval.nextRank!.name,
                code: eval.nextRank!.code,
                level: eval.nextRank!.level,
              )
            : null,
        requiredTargetAmount: eval.targetAchievement.targetAmount,
        totalActualDepositAmount: eval.targetAchievement.grossDeposits,
        totalAchievedAmount: eval.targetAchievement.eligibleDeposits,
        remainingTargetAmount: eval.targetAchievement.remainingAmount,
        progressPercentage: eval.targetAchievement.progressPercentage,
        personalContribution: eval.targetAchievement.eligibleDeposits,
        downlineContribution: 0.0,
        eligibleLeadCount: eval.eligibilityCriteria.actualConvertedLeads,
        eligibleDepositCount: eval.performanceMetrics.totalDepositsCount,
        composition: PromotionCompositionModel(
          enabled: true,
          basis: 'weighted',
          mode: 'minimum',
          mandatoryFdPercentage: 90.0,
          mandatoryRdPercentage: 10.0,
          fdActualAmount: eval.targetAchievement.rawFdAmount,
          fdWeightedAmount: eval.targetAchievement.cappedFdEligibleAmount,
          fdRequiredAmount: eval.targetAchievement.maxAllowedFdAmount,
          fdMet: !eval.targetAchievement.isFdCapped ||
              eval.targetAchievement.rawFdAmount >=
                  eval.targetAchievement.maxAllowedFdAmount,
          rdActualAmount: eval.targetAchievement.rawRdAmount,
          rdWeightedAmount: eval.targetAchievement.rawRdAmount,
          rdRequiredAmount: eval.targetAchievement.minRequiredRdAmount,
          rdRemainingAmount: eval.targetAchievement.rdShortfallAmount,
          rdMet: eval.targetAchievement.isRdMinMet,
          compositionMet: eval.targetAchievement.isRdMinMet,
        ),
        isEligible: eval.canRequestPromotion,
        eligibilityStatus: eval.hasPendingPromotionRequest
            ? 'pending_review'
            : (eval.canRequestPromotion ? 'eligible' : 'in_progress'),
        pendingRequirements: eval.targetAchievement.unmetConditions,
        hasPendingPromotionRequest: eval.hasPendingPromotionRequest,
        canRequestPromotion: eval.canRequestPromotion,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.careerPromotionProgress,
        queryParameters: periodKey != null && periodKey.isNotEmpty
            ? <String, dynamic>{'period_key': periodKey}
            : null,
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return PromotionProgressModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PromotionContributionsPageModel> fetchPromotionContributions({
    PromotionStatementFilter filter = const PromotionStatementFilter(),
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return const PromotionContributionsPageModel();
    }

    try {
      final Map<String, dynamic> query = <String, dynamic>{
        'page': filter.page,
        'per_page': 20,
      };
      if (filter.contributionType != null &&
          filter.contributionType!.isNotEmpty) {
        query['contribution_type'] = filter.contributionType;
      }
      if (filter.schemeType != null && filter.schemeType!.isNotEmpty) {
        query['scheme_type'] = filter.schemeType;
      }
      if (filter.status != null && filter.status!.isNotEmpty) {
        query['status'] = filter.status;
      }

      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.careerPromotionContributions,
        queryParameters: query,
      );
      final dynamic data = response.data;
      return PromotionContributionsPageModel.fromJson(
        Map<String, dynamic>.from(data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PromotionHistory> fetchHistory() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.careerHistory(_currentAgent);
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.careerHistory);
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return PromotionHistory.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PromotionRequestResult> requestPromotion({
    required int targetRankId,
    required String remarks,
    String? period,
  }) async {
    final String p = period ?? DatePeriodUtils.currentPeriod();

    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return MockAgentDatabase.instance.requestPromotion(
        agent: _currentAgent,
        period: p,
        remarks: remarks,
      );
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.careerPromotionRequests,
        data: <String, dynamic>{
          'proposed_level_id': targetRankId,
          'target_rank_id': targetRankId,
          'period': p,
          'remarks': remarks,
        },
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return PromotionRequestResult.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final careerRepositoryProvider = Provider<CareerRepository>((ref) {
  return CareerRepository(dio: ref.watch(dioProvider), ref: ref);
});
