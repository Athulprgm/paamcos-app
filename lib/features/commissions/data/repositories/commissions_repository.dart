import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_filter_params.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_overview_model.dart';

class CommissionsRepository {
  const CommissionsRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser? get _currentAgent => ref.read(authNotifierProvider).valueOrNull;

  Future<CommissionOverview> fetchOverview(String period) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.commissionOverview(
        agent: agent,
        period: period,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.commissionsOverview,
        queryParameters: <String, dynamic>{'period': period},
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return CommissionOverview.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<CommissionPageResult> fetchCommissions(
      CommissionFilterParams params) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.commissionsPage(
        agent: agent,
        period: params.period,
        schemeId: params.schemeId,
        status: params.status,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.commissions,
        queryParameters: params.toQuery(),
      );
      return CommissionPageResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<CommissionModel> fetchCommission(int id) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final CommissionModel? item =
          MockAgentDatabase.instance.commission(id);
      if (item == null) throw Exception('Commission #$id not found');
      return item;
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.commissionById(id));
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return CommissionModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final commissionsRepositoryProvider = Provider<CommissionsRepository>((ref) {
  return CommissionsRepository(dio: ref.watch(dioProvider), ref: ref);
});
