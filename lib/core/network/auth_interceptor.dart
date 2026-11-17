import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/api_error_mapper.dart';
import '../errors/app_exception.dart';
import '../errors/laravel_validation_parser.dart';
import '../storage/secure_storage_service.dart';
import '../../features/auth/providers/auth_notifier.dart';

/// 1. Injects `Authorization: Bearer <token>` on every outgoing request.
/// 2. Traps HTTP `401` (clear token -> reset auth -> `/login`).
/// 3. Traps HTTP `403` account status payloads (update status -> `/status-gate`).
/// 4. Pre-maps `422` validation payloads into [AppException.validation].
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref);

  final Ref _ref;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final AuthTokenStore store = _ref.read(authTokenStoreProvider);
    await store.load();
    final String? token = store.token;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final int? code = err.response?.statusCode;
    final dynamic data = err.response?.data;

    switch (code) {
      case 401:
        _handleUnauthorized();
        handler.next(
          _withError(err, AppException.unauthorized(
            message: LaravelValidationParser.firstMessage(data),
          )),
        );
        return;
      case 403:
        final StatusTrap? trap = extractStatusTrap(data);
        if (trap != null) _handleStatusTrap(trap);
        handler.next(
          _withError(
            err,
            AppException.forbidden(
              message: LaravelValidationParser.firstMessage(data),
              forcedStatus: trap?.status,
              rejectionReason: trap?.rejectionReason,
            ),
          ),
        );
        return;
      case 422:
        handler.next(
          _withError(
            err,
            AppException.validation(
              fieldErrors: LaravelValidationParser.parse(data),
              message: LaravelValidationParser.firstMessage(data),
            ),
          ),
        );
        return;
      default:
        handler.next(err);
    }
  }

  DioException _withError(DioException original, Object error) {
    return DioException(
      requestOptions: original.requestOptions,
      response: original.response,
      type: original.type,
      error: error,
      stackTrace: original.stackTrace,
    );
  }

  /// HTTP 401 -> wipe token + cached user, reset the auth provider to `null`
  /// which makes the GoRouter redirect guard bounce to `/login`.
  void _handleUnauthorized() {
    final AuthTokenStore store = _ref.read(authTokenStoreProvider);
    unawaitedSafe(store.setToken(null));
    unawaitedSafe(_ref.read(secureStorageProvider).deleteCachedUser());
    try {
      _ref.read(authNotifierProvider.notifier).forceLogout();
    } catch (_) {
      // Auth provider still initialising (cold start 401) - its own build()
      // handles the failure and settles on `null`.
    }
  }

  /// HTTP 403 with an account status payload -> keep the session but move the
  /// agent onto `/status-gate`.
  void _handleStatusTrap(StatusTrap trap) {
    try {
      _ref
          .read(authNotifierProvider.notifier)
          .handleForcedStatusTrap(
            status: trap.status,
            rejectionReason: trap.rejectionReason,
          );
    } catch (_) {
      // Same cold-start guard as _handleUnauthorized.
    }
  }

  void unawaitedSafe(Future<void> future) {
    future.then<void>((_) {}, onError: (Object _, StackTrace __) {});
  }
}
