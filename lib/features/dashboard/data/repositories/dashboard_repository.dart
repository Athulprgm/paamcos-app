import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';

class DashboardRepository {
  const DashboardRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  Future<DashboardSummary> fetchSummary() async {
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (agent == null) {
        throw Exception('Agent session not available');
      }
      return MockAgentDatabase.instance.dashboard(agent);
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.dashboard);
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return DashboardSummary.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(dio: ref.watch(dioProvider), ref: ref);
});
