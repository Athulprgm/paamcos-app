import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/leads/data/models/lead_filter_params.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';

class LeadsRepository {
  const LeadsRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser get _currentAgent =>
      ref.read(authNotifierProvider).valueOrNull ??
      MockAgentDatabase.instance.sessionAgent ??
      MockAgentDatabase.instance.primaryDemoAgent;

  Future<LeadPageResult> fetchLeads(LeadFilterParams params) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.leadsPage(
        agent: _currentAgent,
        status: params.status,
        search: params.search,
        followUp: params.followUp,
        branchId: params.branchId,
        schemeId: params.schemeId,
        sort: params.sort,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.leads,
        queryParameters: params.toQuery(),
      );
      return LeadPageResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<LeadModel> fetchLead(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final LeadModel? lead = MockAgentDatabase.instance.lead(id);
      if (lead == null) throw Exception('Lead #$id not found');
      return lead;
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.leadById(id));
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return LeadModel.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<LeadModel> createLead(LeadFormInput input) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MockAgentDatabase.instance.createLead(_currentAgent, input);
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.leads,
        data: input.toJson(),
      );
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return LeadModel.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<LeadModel> updateLead(int id, LeadFormInput input) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MockAgentDatabase.instance.updateLead(id, input);
    }

    try {
      final Response<dynamic> response = await dio.put<dynamic>(
        ApiEndpoints.leadById(id),
        data: input.toJson(),
      );
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return LeadModel.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<LeadModel> quickStatus(int id, LeadStatus status, {DateTime? followUpDate, String? note}) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.quickStatus(
        id,
        status: status,
        followUpDate: followUpDate,
        noteEntry: note,
      );
    }

    try {
      final Response<dynamic> response = await dio.patch<dynamic>(
        ApiEndpoints.leadQuickStatus(id),
        data: <String, dynamic>{
          'status': status.apiValue,
          if (followUpDate != null) 'follow_up_date': followUpDate.toIso8601String(),
          if (note != null && note.isNotEmpty) ...<String, dynamic>{
            'notes': note,
            'note': note,
          },
        },
      );
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return LeadModel.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<void> deleteLead(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      MockAgentDatabase.instance.deleteLead(id);
      return;
    }

    try {
      await dio.delete<dynamic>(ApiEndpoints.leadById(id));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final leadsRepositoryProvider = Provider<LeadsRepository>((ref) {
  return LeadsRepository(dio: ref.watch(dioProvider), ref: ref);
});
