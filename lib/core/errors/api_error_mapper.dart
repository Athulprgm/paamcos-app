import 'package:dio/dio.dart';

import '../../features/auth/data/models/agent_user_model.dart';
import 'app_exception.dart';
import 'laravel_validation_parser.dart';

/// Converts any thrown object into a typed [AppException].
///
/// Repositories wrap their Dio calls with [ApiErrorMapper.fromObject] so the
/// presentation layer only ever deals with [AppException].
class ApiErrorMapper {
  ApiErrorMapper._();

  static AppException fromObject(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return fromDio(error);
    return AppException.server(message: error.toString());
  }

  static AppException fromDio(DioException error) {
    // The AuthInterceptor already attached a typed error for known statuses.
    final Object? mapped = error.error;
    if (mapped is AppException) return mapped;

    final int? code = error.response?.statusCode;
    final dynamic data = error.response?.data;
    final String? serverMessage = LaravelValidationParser.firstMessage(data);

    switch (code) {
      case 401:
        return AppException.unauthorized(message: serverMessage);
      case 403:
        final StatusTrap? trap = extractStatusTrap(data);
        return AppException.forbidden(
          message: serverMessage,
          forcedStatus: trap?.status,
          rejectionReason: trap?.rejectionReason,
        );
      case 404:
        return const AppException.businessRule(
          message: 'The requested record could not be found.',
        );
      case 422:
        return AppException.validation(
          fieldErrors: LaravelValidationParser.parse(data),
          message: serverMessage,
        );
      default:
        break;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException.network(
          message:
              'Request timed out — please check collection history before retrying.',
        );
      case DioExceptionType.connectionError:
        return const AppException.network();
      default:
        break;
    }

    if (code != null && code >= 500) {
      return AppException.server(message: serverMessage, statusCode: code);
    }
    return AppException.server(
      message: serverMessage ?? error.message,
      statusCode: code,
    );
  }
}

/// A `403` payload that carries an account status change.
class StatusTrap {
  const StatusTrap({required this.status, this.rejectionReason});

  final AgentAccountStatus status;
  final String? rejectionReason;
}

/// Best effort extraction of `{ status: inactive|rejected, ... }` from any
/// Laravel 403 shape:
/// ```json
/// { "status": "inactive" }
/// { "message": "...", "errors": { "status": ["rejected"] } }
/// { "data": { "agent": { "status": "rejected", "rejection_reason": "..." } } }
/// ```
StatusTrap? extractStatusTrap(dynamic data) {
  if (data is! Map) return null;

  final Map<String, dynamic> root = Map<String, dynamic>.from(data);

  final List<Map<String, dynamic>> scopes = <Map<String, dynamic>>[
    root,
    if (root['data'] is Map) Map<String, dynamic>.from(root['data'] as Map),
    if (root['agent'] is Map) Map<String, dynamic>.from(root['agent'] as Map),
    if (root['errors'] is Map) Map<String, dynamic>.from(root['errors'] as Map),
    if (root['data'] is Map && (root['data'] as Map)['agent'] is Map)
      Map<String, dynamic>.from(
        ((root['data'] as Map)['agent'] as Map),
      ),
  ];

  for (final Map<String, dynamic> scope in scopes) {
    final String? raw = _firstScalar(scope, const <String>[
      'status',
      'account_status',
      'agent_status',
    ]);
    if (raw == null) continue;
    final AgentAccountStatus status = parseAgentAccountStatus(raw);
    if (status == AgentAccountStatus.active) continue;

    final String? reason = _firstScalar(scope, const <String>[
      'rejection_reason',
      'reason',
      'remarks',
    ]);
    return StatusTrap(status: status, rejectionReason: reason);
  }
  return null;
}

String? _firstScalar(Map<String, dynamic> scope, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = scope[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List && value.isNotEmpty && value.first is String) {
      return (value.first as String).trim();
    }
  }
  return null;
}
