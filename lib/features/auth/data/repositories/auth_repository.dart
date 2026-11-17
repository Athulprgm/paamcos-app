import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:multicred_agent/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';

import 'package:multicred_agent/core/mock/mock_agent_database.dart';

/// Session orchestration: bearer token persistence + cached `AgentUser` +
/// the live/mock datasource switch (`kUseMockApi`).
class AuthRepository {
  const AuthRepository({
    required this.remote,
    required this.mock,
    required this.tokenStore,
    required this.storage,
  });

  final AuthRemoteDataSource remote;
  final AuthRemoteDataSource mock;
  final AuthTokenStore tokenStore;
  final SecureStorageService storage;

  AuthRemoteDataSource get _source => kUseMockApi ? mock : remote;

  /// `POST /auth/login` - persists the bearer token and caches the agent.
  Future<LoginResult> login(LoginRequest request) async {
    final LoginResult result = await _source.login(request);
    await tokenStore.setToken(result.token);
    await cacheUser(result.agent);
    return result;
  }

  /// `GET /auth/me` - resolves the agent behind the current token.
  Future<AgentUser> fetchMe() async {
    if (kUseMockApi) {
      final AgentUser? session = MockAgentDatabase.instance.sessionAgent;
      if (session != null) return session;
    }
    return _source.fetchMe();
  }

  /// `POST /auth/logout` - clears the token and the cached agent.
  Future<void> logout() async {
    try {
      if (!kUseMockApi) await remote.logout();
    } catch (_) {
      // Best effort - local state is cleared regardless.
    }
    await tokenStore.setToken(null);
    await clearCachedUser();
  }

  // ── Cached agent (instant cold start) ───────────────────────────────────

  Future<AgentUser?> readCachedUser() async {
    final String? json = await storage.readCachedUser();
    if (json == null || json.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(json);
      if (decoded is! Map) return null;
      return AgentUser.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheUser(AgentUser user) async {
    await storage.writeCachedUser(jsonEncode(user.toJson()));
  }

  Future<void> clearCachedUser() async {
    await storage.deleteCachedUser();
  }
}

/// Auth repository singleton.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remote: AuthRemoteDataSourceImpl(ref.watch(dioProvider)),
    mock: AuthMockDataSource(MockAgentDatabase.instance),
    tokenStore: ref.watch(authTokenStoreProvider),
    storage: ref.watch(secureStorageProvider),
  );
});
