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
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';

class CareerRepository {
  const CareerRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser? get _currentAgent => ref.read(authNotifierProvider).valueOrNull;

  Future<CareerEvaluationModel> fetchEvaluation({String? period}) async {
    final String p = period ?? DatePeriodUtils.currentPeriod();

    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.careerEvaluation(
        agent: agent,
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

  Future<PromotionHistory> fetchHistory() async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.careerHistory(agent);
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

    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.requestPromotion(
        agent: agent,
        period: p,
        remarks: remarks,
      );
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.careerPromotionRequests,
        data: <String, dynamic>{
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
