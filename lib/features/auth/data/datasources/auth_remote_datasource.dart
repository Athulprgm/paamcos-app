import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';

/// Live implementation of the auth endpoints (`/auth/login`, `/auth/me`,
/// `/auth/logout`, `/auth/forgot-password`).
abstract class AuthRemoteDataSource {
  Future<LoginResult> login(LoginRequest request);
  Future<AgentUser> fetchMe();
  Future<void> logout();
  Future<String> sendForgotPasswordEmail(String email);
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
    dynamic data = response.data;
    if (data is String && data.isNotEmpty) {
      data = jsonDecode(data);
    }
    return LoginResult.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  @override
  Future<AgentUser> fetchMe() async {
    final Response<dynamic> response = await _dio.get<dynamic>(ApiEndpoints.me);
    dynamic data = response.data;
    if (data is String && data.isNotEmpty) {
      data = jsonDecode(data);
    }
    Map<String, dynamic>? agentMap;
    if (data is Map) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(data);
      if (map['agent'] is Map) {
        agentMap = Map<String, dynamic>.from(map['agent'] as Map);
      } else if (map['user'] is Map) {
        agentMap = Map<String, dynamic>.from(map['user'] as Map);
      } else if (map['data'] is Map) {
        final Map<String, dynamic> dataMap =
            Map<String, dynamic>.from(map['data'] as Map);
        if (dataMap['agent'] is Map) {
          agentMap = Map<String, dynamic>.from(dataMap['agent'] as Map);
        } else if (dataMap['user'] is Map) {
          agentMap = Map<String, dynamic>.from(dataMap['user'] as Map);
        } else {
          agentMap = dataMap;
        }
      } else {
        agentMap = map;
      }
    }
    if (agentMap == null) {
      throw const FormatException('Unable to parse agent user profile response');
    }
    return AgentUser.fromJson(agentMap);
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.logout);
    } catch (_) {
      // Token may already be invalid - local cleanup still happens.
    }
  }

  @override
  Future<String> sendForgotPasswordEmail(String email) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      ApiEndpoints.forgotPassword,
      data: <String, String>{'email': email.trim()},
    );
    dynamic data = response.data;
    if (data is String && data.isNotEmpty) {
      try {
        data = jsonDecode(data);
      } catch (_) {
        throw const AppException.server(
          message: 'Unexpected response from server. Please try again.',
        );
      }
    }
    if (data is Map) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(data);
      if (map['success'] == false) {
        throw AppException.businessRule(
          message: map['message']?.toString() ??
              'Unable to send password reset email right now.',
        );
      }
      final String? msg = map['message']?.toString().trim();
      if (msg != null && msg.isNotEmpty) {
        return msg;
      }
    }
    return 'If an agent account matches that email, we have sent a password reset link to your inbox.';
  }
}
