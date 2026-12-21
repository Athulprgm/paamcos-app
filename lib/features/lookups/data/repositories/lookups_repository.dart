import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/lookups/data/models/lookups_bundle_model.dart';

/// `GET /api/v1/agent/lookups/bootstrap` -> branches + schemes + ranks.
class LookupsRepository {
  const LookupsRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  Future<LookupsBundle> fetchBootstrap() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
      return MockAgentDatabase.instance.lookups();
    }
    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.lookupsBootstrap);
      final dynamic data = response.data;
      final dynamic payload =
          data is Map ? (data['data'] ?? data) : data;
      return LookupsBundle.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

/// Lookups repository singleton.
final lookupsRepositoryProvider = Provider<LookupsRepository>((ref) {
  return LookupsRepository(dio: ref.watch(dioProvider), ref: ref);
});
