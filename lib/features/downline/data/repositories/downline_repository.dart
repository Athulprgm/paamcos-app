import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/downline/data/models/recruit_agent_request.dart';

class DownlineRepository {
  const DownlineRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser? get _currentAgent => ref.read(authNotifierProvider).valueOrNull;

  Future<DownlinePageResult> fetchDownlines({
    int page = 1,
    int perPage = 20,
    String? search,
  }) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.downlinesPage(
        agent: agent,
        page: page,
        perPage: perPage,
        search: search ?? '',
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.downlines,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': perPage,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        },
      );
      return DownlinePageResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<DownlineAgentModel> fetchDownline(int id) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final DownlineAgentModel? agent = MockAgentDatabase.instance.downline(id);
      if (agent == null) throw Exception('Downline agent #$id not found');
      return agent;
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.downlineById(id));
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return DownlineAgentModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<String> suggestAgentId({
    required String name,
    required DateTime joiningDate,
  }) async {
    if (kUseMockApi) {
      return MockAgentDatabase.instance.suggestAgentId(
        name: name,
        joiningDate: joiningDate,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.downlineNextId,
        queryParameters: <String, dynamic>{
          'name': name,
          'joining_date': joiningDate.toIso8601String().split('T').first,
        },
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return (payload as Map)['agent_id'] as String;
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<DownlineAgentModel> recruit(RecruitAgentRequest request) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final AgentUser? agent = _currentAgent;
      if (agent == null) throw Exception('Agent session not available');
      return MockAgentDatabase.instance.recruit(
        request,
        parentAgentId: agent.id,
      );
    }

    try {
      final Map<String, dynamic> map = request.toJson();
      if (request.profileImagePath != null) {
        map['profile_image'] = await MultipartFile.fromFile(
          request.profileImagePath!,
          filename: request.profileImagePath!.split(RegExp(r'[\\/]')).last,
        );
      }
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.downlines,
        data: FormData.fromMap(map),
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return DownlineAgentModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final downlineRepositoryProvider = Provider<DownlineRepository>((ref) {
  return DownlineRepository(dio: ref.watch(dioProvider), ref: ref);
});
