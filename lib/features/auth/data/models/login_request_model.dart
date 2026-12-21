import 'package:freezed_annotation/freezed_annotation.dart';

import 'agent_user_model.dart';

part 'login_request_model.freezed.dart';
part 'login_request_model.g.dart';

/// `POST /api/v1/agent/auth/login` request body.
///
/// [identifier] accepts an email **or** an agent id / member code.
@freezed
class LoginRequest with _$LoginRequest {
  const factory LoginRequest({
    required String identifier,
    required String password,
  }) = _LoginRequest;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
}

/// Login response envelope `{ "token": "...", "agent": AgentUser }`.
class LoginResult {
  const LoginResult({required this.token, required this.agent});

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    // 1. Token extraction across all common Laravel API shapes
    String token = '';
    final dynamic topToken =
        json['token'] ?? json['access_token'] ?? json['bearer_token'];
    if (topToken is String && topToken.isNotEmpty) {
      token = topToken;
    } else if (json['data'] is Map) {
      final Map<String, dynamic> dataMap =
          Map<String, dynamic>.from(json['data'] as Map);
      final dynamic innerToken = dataMap['token'] ??
          dataMap['access_token'] ??
          dataMap['bearer_token'];
      if (innerToken is String && innerToken.isNotEmpty) {
        token = innerToken;
      }
    }

    // 2. Agent user map extraction across all common shapes
    Map<String, dynamic>? agentMap;
    if (json['agent'] is Map) {
      agentMap = Map<String, dynamic>.from(json['agent'] as Map);
    } else if (json['user'] is Map) {
      agentMap = Map<String, dynamic>.from(json['user'] as Map);
    } else if (json['data'] is Map) {
      final Map<String, dynamic> dataMap =
          Map<String, dynamic>.from(json['data'] as Map);
      if (dataMap['agent'] is Map) {
        agentMap = Map<String, dynamic>.from(dataMap['agent'] as Map);
      } else if (dataMap['user'] is Map) {
        agentMap = Map<String, dynamic>.from(dataMap['user'] as Map);
      } else if (dataMap.containsKey('id') || dataMap.containsKey('agent_id')) {
        agentMap = dataMap;
      }
    } else if (json.containsKey('id') || json.containsKey('agent_id')) {
      agentMap = json;
    }

    if (agentMap == null) {
      throw const FormatException(
          'Unable to parse agent user object from login response payload.');
    }

    return LoginResult(
      token: token,
      agent: AgentUser.fromJson(agentMap),
    );
  }

  final String token;
  final AgentUser agent;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'agent': agent.toJson(),
      };
}
