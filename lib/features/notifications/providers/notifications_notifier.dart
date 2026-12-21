import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';
import 'package:multicred_agent/features/notifications/data/repositories/notifications_repository.dart';

/// Active category filter provider for the notifications screen.
final notificationCategoryFilterProvider =
    StateProvider<NotificationCategory>((ref) => NotificationCategory.all);

/// Notifications notifier providing pagination and read-state mutations.
class NotificationsNotifier extends AsyncNotifier<NotificationPageResult> {
  bool _isLoadingMore = false;

  @override
  Future<NotificationPageResult> build() async {
    final NotificationCategory category =
        ref.watch(notificationCategoryFilterProvider);
    return ref
        .read(notificationsRepositoryProvider)
        .fetchNotifications(category: category);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<NotificationPageResult>();
    state = await AsyncValue.guard(() async {
      final NotificationCategory category =
          ref.read(notificationCategoryFilterProvider);
      return ref
          .read(notificationsRepositoryProvider)
          .fetchNotifications(category: category);
    });
  }

  Future<void> loadMore() async {
    final NotificationPageResult? current = state.valueOrNull;
    if (_isLoadingMore || current == null || !current.meta.hasNextPage) return;

    _isLoadingMore = true;
    try {
      final NotificationCategory category =
          ref.read(notificationCategoryFilterProvider);
      final NotificationPageResult next = await ref
          .read(notificationsRepositoryProvider)
          .fetchNotifications(
            category: category,
            page: current.meta.currentPage + 1,
          );
      state = AsyncData<NotificationPageResult>(
        NotificationPageResult(
          unreadCount: next.unreadCount,
          notifications: <AgentNotificationModel>[
            ...current.notifications,
            ...next.notifications,
          ],
          meta: next.meta,
        ),
      );
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> markAsRead(int id) async {
    final NotificationPageResult? current = state.valueOrNull;
    if (current == null) return;

    final bool wasUnread =
        current.notifications.any((n) => n.id == id && n.isUnread);
    if (!wasUnread) return;

    final List<AgentNotificationModel> updated = current.notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    final int newUnread =
        (current.unreadCount - 1).clamp(0, current.unreadCount);

    state = AsyncData<NotificationPageResult>(
      NotificationPageResult(
        unreadCount: newUnread,
        notifications: updated,
        meta: current.meta,
      ),
    );

    try {
      await ref.read(notificationsRepositoryProvider).markAsRead(id);
    } catch (_) {
      state = AsyncData<NotificationPageResult>(current);
      rethrow;
    }
  }

  Future<void> markAllAsRead() async {
    final NotificationPageResult? current = state.valueOrNull;
    if (current == null) return;

    final List<AgentNotificationModel> updated =
        current.notifications.map((n) => n.copyWith(isRead: true)).toList();

    state = AsyncData<NotificationPageResult>(
      NotificationPageResult(
        unreadCount: 0,
        notifications: updated,
        meta: current.meta,
      ),
    );

    try {
      await ref.read(notificationsRepositoryProvider).markAllAsRead();
    } catch (_) {
      state = AsyncData<NotificationPageResult>(current);
      rethrow;
    }
  }
}

final notificationsNotifierProvider =
    AsyncNotifierProvider<NotificationsNotifier, NotificationPageResult>(
  NotificationsNotifier.new,
);
