import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';
import 'package:multicred_agent/features/notifications/data/repositories/notifications_repository.dart';
import 'package:multicred_agent/features/notifications/presentation/screens/notifications_screen.dart';

class _FakeNotificationsRepository implements NotificationsRepository {
  _FakeNotificationsRepository(this._items);

  final List<AgentNotificationModel> _items;
  final List<int> markedReadIds = <int>[];
  bool markedAllRead = false;

  @override
  get dio => throw UnimplementedError();

  @override
  get ref => throw UnimplementedError();

  @override
  Future<NotificationPageResult> fetchNotifications({
    NotificationCategory category = NotificationCategory.all,
    int page = 1,
    int perPage = 20,
  }) async {
    final List<AgentNotificationModel> filtered =
        category == NotificationCategory.all
            ? List<AgentNotificationModel>.of(_items)
            : _items.where((n) => n.category == category).toList();
    final int unread = _items.where((n) => n.isUnread).length;
    return NotificationPageResult(
      unreadCount: unread,
      notifications: filtered,
      meta: PaginationMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: perPage,
        total: filtered.length,
      ),
    );
  }

  @override
  Future<void> markAsRead(int id) async {
    markedReadIds.add(id);
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].id == id) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<void> markAllAsRead() async {
    markedAllRead = true;
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }

  @override
  Future<Map<String, dynamic>> sendTestPush() async {
    return <String, dynamic>{'success': true, 'message': 'OK'};
  }
}

void main() {
  testWidgets(
    'NotificationsScreen renders live notifications, filters by category, and marks read',
    (WidgetTester tester) async {
      final DateTime now = DateTime.now();
      final _FakeNotificationsRepository fakeRepo =
          _FakeNotificationsRepository(<AgentNotificationModel>[
        AgentNotificationModel(
          id: 101,
          title: 'Commission Paid! (₹2,500.00)',
          body: 'Commission #COM-2026-009 has been paid via BANK TRANSFER.',
          category: NotificationCategory.commissions,
          isRead: false,
          createdAt: now.subtract(const Duration(minutes: 15)),
          linkRoute: '/commissions/9',
          entityType: 'commission',
          entityId: 9,
          meta: 'PAID',
        ),
        AgentNotificationModel(
          id: 102,
          title: 'Lead Converted to Business: Kavya Krishnan',
          body: 'Kavya Krishnan converted to business! Deposit #DEP-FD-1001.',
          category: NotificationCategory.leads,
          isRead: true,
          createdAt: now.subtract(const Duration(days: 2)),
          linkRoute: '/leads/44',
          entityType: 'lead',
          entityId: 44,
          meta: 'CONVERTED',
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            notificationsRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NotificationsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verifies debug FCM token & test push buttons are removed
      expect(find.byIcon(Icons.key_rounded), findsNothing);
      expect(find.byTooltip('Get FCM Token'), findsNothing);
      expect(find.byIcon(Icons.notifications_active_outlined), findsNothing);
      expect(find.byTooltip('Send Test Push Notification'), findsNothing);

      // Verifies real dynamic notifications appear and dummy text is gone
      expect(find.text('Commission Paid! (₹2,500.00)'), findsOneWidget);
      expect(
        find.text('Lead Converted to Business: Kavya Krishnan'),
        findsOneWidget,
      );
      expect(find.text('Mahesh Jadhav'), findsNothing);

      // Verifies exact unread pill & day section headers
      expect(find.text('1 unread'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('EARLIER'), findsOneWidget);

      // Filter by Leads chip
      await tester.tap(find.widgetWithText(FilterChip, 'Leads'));
      await tester.pumpAndSettle();

      expect(find.text('Commission Paid! (₹2,500.00)'), findsNothing);
      expect(
        find.text('Lead Converted to Business: Kavya Krishnan'),
        findsOneWidget,
      );

      // Switch back to All and mark all as read
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();

      expect(fakeRepo.markedAllRead, isTrue);
      expect(find.text('All caught up'), findsOneWidget);
    },
  );
}
