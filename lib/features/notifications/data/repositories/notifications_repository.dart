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
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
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
          if (category != NotificationCategory.all) 'type': category.apiValue,
        },
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return NotificationPageResult.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<void> markAsRead(int id) async {
    if (kUseMockApi) {
      MockAgentDatabase.instance.markNotificationRead(id);
      return;
    }
    try {
      await dio.put<dynamic>(ApiEndpoints.notificationRead(id));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<void> markAllAsRead() async {
    if (kUseMockApi) {
      MockAgentDatabase.instance.markAllNotificationsRead();
      return;
    }
    try {
      await dio.put<dynamic>('${ApiEndpoints.notifications}/mark-all-read');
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
