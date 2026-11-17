import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';
import 'package:multicred_agent/features/auth/data/repositories/auth_repository.dart';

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
    await ref.read(authTokenStoreProvider).load();

    if (!ref.read(authTokenStoreProvider).hasToken) {
      await repo.clearCachedUser();
      return null;
    }

    final AgentUser? cached = await repo.readCachedUser();
    if (cached != null) {
      // Validate the restored session in the background; failures surface
      // through the 401/403 interceptors.
      unawaited(refreshProfile());
      return cached;
    }

    try {
      return await repo.fetchMe();
    } catch (e) {
      // No usable cache and the session could not be restored.
      await repo.clearCachedUser();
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
      state = AsyncData<AgentUser?>(result.agent);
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
      await ref.read(authRepositoryProvider).logout();
    } finally {
      state = const AsyncData<AgentUser?>(null);
    }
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
    final AuthRepository repo = ref.read(authRepositoryProvider);
    unawaited(repo.tokenStore.setToken(null));
    unawaited(repo.clearCachedUser());
    state = const AsyncData<AgentUser?>(null);
  }
}

/// Global session provider (`keepAlive` by default).
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AgentUser?>(AuthNotifier.new);
