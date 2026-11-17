import 'package:dio/dio.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';

/// Live implementation of the auth endpoints (`/auth/login`, `/auth/me`,
/// `/auth/logout`).
abstract class AuthRemoteDataSource {
  Future<LoginResult> login(LoginRequest request);
  Future<AgentUser> fetchMe();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<LoginResult> login(LoginRequest request) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      ApiEndpoints.login,
      data: request.toJson(),
    );
    return LoginResult.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<AgentUser> fetchMe() async {
    final Response<dynamic> response = await _dio.get<dynamic>(ApiEndpoints.me);
    final dynamic data = response.data;
    final dynamic payload = data is Map
        ? (data['data'] ?? data['agent'] ?? data)
        : data;
    return AgentUser.fromJson(Map<String, dynamic>.from(payload as Map));
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.logout);
    } catch (_) {
      // Token may already be invalid - local cleanup still happens.
    }
  }
}
