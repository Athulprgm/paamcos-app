import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/pagination_meta.dart';

part 'agent_notification_model.freezed.dart';
part 'agent_notification_model.g.dart';

/// Notification category filter (`all` is query-only).
enum NotificationCategory {
  all,
  commissions,
  leads,
  deposits,
  shares,
  pigmi,
  career,
  @JsonValue('branch_notices') branchNotices,
}

extension NotificationCategoryX on NotificationCategory {
  String get apiValue => switch (this) {
        NotificationCategory.all => 'all',
        NotificationCategory.commissions => 'commissions',
        NotificationCategory.leads => 'leads',
        NotificationCategory.deposits => 'deposits',
        NotificationCategory.shares => 'shares',
        NotificationCategory.pigmi => 'pigmi',
        NotificationCategory.career => 'career',
        NotificationCategory.branchNotices => 'branch_notices',
      };

  String get label => switch (this) {
        NotificationCategory.all => 'All',
        NotificationCategory.commissions => 'Commissions',
        NotificationCategory.leads => 'Leads',
        NotificationCategory.deposits => 'Deposits',
        NotificationCategory.shares => 'Shares',
        NotificationCategory.pigmi => 'Pigmi',
        NotificationCategory.career => 'Career',
        NotificationCategory.branchNotices => 'Notices',
      };

  /// Tab strip excludes the query-only `all` pseudo category.
}

/// Categories rendered in the Notifications filter chip strip.
const List<NotificationCategory> kNotificationFilterTabs =
    <NotificationCategory>[
  NotificationCategory.all,
  NotificationCategory.commissions,
  NotificationCategory.leads,
  NotificationCategory.deposits,
  NotificationCategory.shares,
  NotificationCategory.pigmi,
  NotificationCategory.career,
  NotificationCategory.branchNotices,
];

/// A single agent notification.
@freezed
class AgentNotificationModel with _$AgentNotificationModel {
  const AgentNotificationModel._();

  const factory AgentNotificationModel({
    required int id,
    required String title,
    String? body,
    @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
    required NotificationCategory category,
    @Default(false) bool isRead,
    required DateTime createdAt,
    /// In-app route deep link (`/leads/12`, `/commissions/7`, ...).
    String? linkRoute,
    String? entityType,
    int? entityId,
    String? meta,
  }) = _AgentNotificationModel;

  factory AgentNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$AgentNotificationModelFromJson(json);

  bool get isUnread => !isRead;

  bool get hasDeepLink => linkRoute != null && linkRoute!.startsWith('/');
}

/// Envelope of `GET /api/v1/agent/notifications`.
class NotificationPageResult {
  const NotificationPageResult({
    required this.unreadCount,
    required this.notifications,
    required this.meta,
  });

  factory NotificationPageResult.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return NotificationPageResult(
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      notifications: data is List
          ? data
              .map(
                (dynamic e) => AgentNotificationModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : <AgentNotificationModel>[],
      meta: PaginationMeta.fromJson(
        Map<String, dynamic>.from((json['meta'] ?? const <String, dynamic>{}) as Map),
      ),
    );
  }

  final int unreadCount;
  final List<AgentNotificationModel> notifications;
  final PaginationMeta meta;
}
