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
    final dynamic agentJson =
        json['agent'] ?? json['data'] ?? json['user'];
    return LoginResult(
      token: (json['token'] ?? json['access_token'] ?? '') as String,
      agent: AgentUser.fromJson(
        Map<String, dynamic>.from(agentJson as Map),
      ),
    );
  }

  final String token;
  final AgentUser agent;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'agent': agent.toJson(),
      };
}
