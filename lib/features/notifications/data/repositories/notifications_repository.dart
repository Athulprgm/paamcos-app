import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';

/// Notifications repository (mock + remote via [ApiEndpoints.notifications]).
class NotificationsRepository {
  const NotificationsRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  Future<NotificationPageResult> fetchNotifications({
    NotificationCategory category = NotificationCategory.all,
    int page = 1,
    int perPage = 20,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      return MockAgentDatabase.instance.notificationsPage(
        category: category,
        page: page,
        perPage: perPage,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.notifications,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': perPage,
          if (category != NotificationCategory.all) ...<String, dynamic>{
            'category': category.apiValue,
            'type': category.apiValue,
          },
        },
      );
      final dynamic data = response.data;
      final Map<String, dynamic> map = data is Map<String, dynamic>
          ? data
          : Map<String, dynamic>.from(data as Map);
      return NotificationPageResult.fromJson(map);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<void> markAsRead(int id) async {
    if (AppEnv.isMockMode(ref)) {
      MockAgentDatabase.instance.markNotificationRead(id);
      return;
    }
    try {
      await dio.patch<dynamic>(ApiEndpoints.notificationRead(id));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<void> markAllAsRead() async {
    if (AppEnv.isMockMode(ref)) {
      MockAgentDatabase.instance.markAllNotificationsRead();
      return;
    }
    try {
      await dio.patch<dynamic>(ApiEndpoints.notificationsMarkAllRead);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<Map<String, dynamic>> sendTestPush() async {
    if (AppEnv.isMockMode(ref)) {
      return <String, dynamic>{
        'success': true,
        'message': 'Mock test push triggered.',
      };
    }
    try {
      final Response<dynamic> response =
          await dio.post<dynamic>(ApiEndpoints.notificationsTestPush);
      final dynamic data = response.data;
      return data is Map<String, dynamic>
          ? data
          : Map<String, dynamic>.from(data as Map);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(
    dio: ref.watch(dioProvider),
    ref: ref,
  );
});
