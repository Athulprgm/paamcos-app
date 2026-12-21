import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/core/services/push_notification_service.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';
import 'package:multicred_agent/features/auth/data/repositories/auth_repository.dart';
import 'package:multicred_agent/features/auth/providers/get_started_provider.dart';

/// Global, `keepAlive` session state for the single `AgentUser` principal.
///
/// Responsibilities:
/// * bootstrap the session from the cached user + token
/// * `login()` / `logout()`
/// * `refreshProfile()` (re-fetch `GET /auth/me`)
/// * `updateLocalUser()` (optimistic local write, e.g. profile updates)
/// * `handleForcedStatusTrap()` (HTTP 403 status change -> `/status-gate`)
/// * `forceLogout()` (HTTP 401 interceptor)
class AuthNotifier extends AsyncNotifier<AgentUser?> {
  /// Guards against a stale `build()` / `refreshProfile()` overwriting a
  /// forced logout that happened while the request was in flight.
  int _epoch = 0;

  @override
  Future<AgentUser?> build() async {
    final AuthRepository repo = ref.read(authRepositoryProvider);
    try {
      await ref.read(authTokenStoreProvider).load();
    } catch (_) {
      // Storage issue: fall back gracefully
    }

    if (!ref.read(authTokenStoreProvider).hasToken) {
      if (AppEnv.isMockMode(ref)) {
        return MockAgentDatabase.instance.sessionAgent;
      }
      unawaited(repo.clearCachedUser());
      return null;
    }

    try {
      final AgentUser? cached = await repo.readCachedUser();
      if (cached != null) {
        unawaited(refreshProfile());
        _syncPushToken();
        return cached;
      }

      final AgentUser user = await repo.fetchMe();
      _syncPushToken();
      return user;
    } catch (e) {
      unawaited(repo.clearCachedUser());
      return null;
    }
  }

  /// `POST /auth/login`. Throws [AppException] on failure so the login screen
  /// can render the error banner.
  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    _epoch++;
    final int epoch = _epoch;
    state = const AsyncLoading<AgentUser?>();
    try {
      final LoginResult result = await ref
          .read(authRepositoryProvider)
          .login(LoginRequest(identifier: identifier, password: password));
      if (epoch != _epoch) return;
      await ref.read(getStartedNotifierProvider.notifier).markCompleted();
      state = AsyncData<AgentUser?>(result.agent);
      _syncPushToken();
    } catch (e) {
      if (epoch == _epoch) {
        state = const AsyncData<AgentUser?>(null);
      }
      rethrow;
    }
  }

  /// `POST /auth/logout` -> session cleared, router redirects to `/login`.
  Future<void> logout() async {
    _epoch++;
    try {
      await PushNotificationService.instance.unregisterTokenFromBackend(
        dio: ref.read(dioProvider),
        isMock: AppEnv.isMockMode(ref),
      );
      await ref.read(authRepositoryProvider).logout();
    } finally {
      state = const AsyncData<AgentUser?>(null);
    }
  }

  /// Sends a password reset link to the given [email].
  Future<String> sendForgotPasswordEmail(String email) async {
    return ref.read(authRepositoryProvider).sendForgotPasswordEmail(email);
  }

  /// Re-fetches the agent profile (`GET /auth/me`).
  ///
  /// Non-auth failures keep the previous value (offline resilience).
  Future<void> refreshProfile() async {
    final int epoch = _epoch;
    try {
      final AgentUser user = await ref.read(authRepositoryProvider).fetchMe();
      if (epoch != _epoch) return;
      await ref.read(authRepositoryProvider).cacheUser(user);
      state = AsyncData<AgentUser?>(user);
    } catch (e) {
      // Auth failures are trapped by the Dio interceptor (forceLogout /
      // handleForcedStatusTrap) - keep whatever state we already hold.
    }
  }

  /// Optimistic local update (profile edits, promotion rank refresh).
  void updateLocalUser(AgentUser user) {
    state = AsyncData<AgentUser?>(user);
    unawaited(ref.read(authRepositoryProvider).cacheUser(user));
  }

  /// HTTP 403 account-status trap: move the agent onto `/status-gate` without
  /// destroying the session.
  void handleForcedStatusTrap({
    required AgentAccountStatus status,
    String? rejectionReason,
  }) {
    final AgentUser? current = state.valueOrNull;
    if (current == null) return;
    if (current.status == status &&
        (rejectionReason == null ||
            current.rejectionReason == rejectionReason)) {
      return;
    }
    updateLocalUser(
      current.copyWith(
        status: status,
        rejectionReason: rejectionReason ?? current.rejectionReason,
      ),
    );
  }

  /// HTTP 401: wipe token + cached user and reset to `null`.
  void forceLogout() {
    _epoch++;
    PushNotificationService.instance.clearActiveSession();
    final AuthRepository repo = ref.read(authRepositoryProvider);
    unawaited(repo.tokenStore.setToken(null));
    unawaited(repo.clearCachedUser());
    state = const AsyncData<AgentUser?>(null);
  }

  void _syncPushToken() {
    unawaited(
      PushNotificationService.instance.syncTokenWithBackend(
        dio: ref.read(dioProvider),
        isMock: AppEnv.isMockMode(ref),
      ),
    );
  }
}

/// Global session provider (`keepAlive` by default).
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AgentUser?>(AuthNotifier.new);
