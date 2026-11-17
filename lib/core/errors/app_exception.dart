import 'package:freezed_annotation/freezed_annotation.dart';

import '../../features/auth/data/models/agent_user_model.dart';

part 'app_exception.freezed.dart';

/// Unified failure type for the Field Agent portal.
///
/// Every repository / datasource throws an [AppException] so the UI layer can
/// render a single, consistent error language.
@freezed
class AppException with _$AppException implements Exception {
  const AppException._();

  /// Connectivity / timeout failures.
  const factory AppException.network({String? message}) = NetworkException;

  /// HTTP 401 - session expired or token rejected.
  const factory AppException.unauthorized({String? message}) = UnauthorizedException;

  /// HTTP 403 - server refused because of the agent account status.
  ///
  /// [forcedStatus] carries the new status (`inactive` / `rejected`) so the
  /// auth notifier can trap the user onto the status gate screen.
  const factory AppException.forbidden({
    String? message,
    AgentAccountStatus? forcedStatus,
    String? rejectionReason,
  }) = ForbiddenException;

  /// HTTP 422 - Laravel validation payload mapped to field errors.
  const factory AppException.validation({
    @Default(<String, String>{}) Map<String, String> fieldErrors,
    String? message,
  }) = ValidationException;

  /// Domain level refusal (e.g. deleting a CONVERTED lead).
  const factory AppException.businessRule({String? message}) = BusinessException;

  /// HTTP 5xx / unparseable response.
  const factory AppException.server({String? message, int? statusCode}) = ServerException;

  /// Human readable, user facing message.
  String get userFriendlyMessage => maybeWhen(
        network: (m) => m ?? 'No internet connection. Please check your network and try again.',
        unauthorized: (m) => m ?? 'Your session has expired. Please sign in again.',
        forbidden: (m, status, reason) =>
            m ?? reason ?? 'You do not have permission to perform this action.',
        validation: (errors, m) =>
            m ?? (errors.values.isNotEmpty ? errors.values.first : 'Please correct the highlighted fields.'),
        businessRule: (m) => m ?? 'This action is not allowed right now.',
        server: (m, code) =>
            m ?? (code != null ? 'Server error ($code). Please try again.' : 'Something went wrong on our servers. Please try again.'),
        orElse: () => 'Something went wrong. Please try again.',
      );

  /// Field level errors (only populated for HTTP 422).
  Map<String, String> get fieldErrors => maybeWhen(
        validation: (errors, _) => errors,
        orElse: () => const <String, String>{},
      );
}
