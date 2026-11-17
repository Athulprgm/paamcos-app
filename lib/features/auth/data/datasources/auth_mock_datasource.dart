import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';

import '../../../../core/errors/app_exception.dart';

/// Offline implementation of [AuthRemoteDataSource] backed by the in-memory
/// [MockAgentDatabase]. Selected automatically when `kUseMockApi == true`.
class AuthMockDataSource implements AuthRemoteDataSource {
  const AuthMockDataSource(this._db);

  final MockAgentDatabase _db;

  static const Duration _latency = Duration(milliseconds: 420);

  @override
  Future<LoginResult> login(LoginRequest request) async {
    await Future<void>.delayed(_latency);
    final LoginResult? result = _db.login(
      identifier: request.identifier.trim(),
      password: request.password,
    );
    if (result == null) {
      throw const AppException.unauthorized(
        message:
            'These credentials do not match any agent account. '
            'Check your Agent ID / Member Code and password.',
      );
    }
    return result;
  }

  @override
  Future<AgentUser> fetchMe() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    // The repository resolves the authenticated agent from the token store;
    // the mock resolves it from the last successful login.
    final AgentUser? agent = _db.sessionAgent;
    if (agent == null) {
      throw const AppException.unauthorized();
    }
    return agent;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _db.sessionAgent = null;
  }
}
