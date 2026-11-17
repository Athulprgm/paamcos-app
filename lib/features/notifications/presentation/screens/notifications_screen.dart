import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<NotificationPageResult> asyncState =
        ref.watch(notificationsNotifierProvider);
    final NotificationCategory activeCategory =
        ref.watch(notificationCategoryFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Notifications', style: AppTypography.titleLarge),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              ref.read(notificationsNotifierProvider.notifier).markAllAsRead();
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(color: AppColors.primary, fontSize: 13),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Category filter tabs
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: kNotificationFilterTabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final NotificationCategory tab = kNotificationFilterTabs[index];
                final bool isSelected = tab == activeCategory;
                return ChoiceChip(
                  label: Text(tab.label),
                  selected: isSelected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.18),
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 12.5,
                  ),
                  side: BorderSide(
                    color:
                        isSelected ? AppColors.primary : AppColors.cardBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (bool selected) {
                    if (selected) {
                      ref
                          .read(notificationCategoryFilterProvider.notifier)
                          .state = tab;
                    }
                  },
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          // List
          Expanded(
            child: asyncState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (Object err, _) => ErrorRetryView(
                title: 'Unable to load notifications',
                error: err,
                onRetry: () =>
                    ref.read(notificationsNotifierProvider.notifier).refresh(),
              ),
              data: (NotificationPageResult data) {
                final List<AgentNotificationModel> items = data.notifications;
                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: 'No notifications',
                    message: 'You are all caught up for this category.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: () => ref
                      .read(notificationsNotifierProvider.notifier)
                      .refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final AgentNotificationModel item = items[index];
                      return _NotificationCard(item: item);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard({required this.item});

  final AgentNotificationModel item;

  IconData _iconForCategory(NotificationCategory cat) {
    return switch (cat) {
      NotificationCategory.deposits => Icons.savings_rounded,
      NotificationCategory.commissions => Icons.currency_rupee_rounded,
      NotificationCategory.career => Icons.emoji_events_rounded,
      NotificationCategory.branchNotices => Icons.campaign_rounded,
      NotificationCategory.all => Icons.notifications_rounded,
    };
  }

  Color _colorForCategory(NotificationCategory cat) {
    return switch (cat) {
      NotificationCategory.deposits => AppColors.info,
      NotificationCategory.commissions => AppColors.success,
      NotificationCategory.career => AppColors.warning,
      NotificationCategory.branchNotices => AppColors.primary,
      NotificationCategory.all => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateFormat formatter = DateFormat('dd MMM, hh:mm a');
    final Color catColor = _colorForCategory(item.category);

    return InkWell(
      onTap: () {
        if (!item.isRead) {
          ref
              .read(notificationsNotifierProvider.notifier)
              .markAsRead(item.id);
        }
        if (item.hasDeepLink && item.linkRoute != null) {
          context.push(item.linkRoute!);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isRead
              ? AppColors.surface
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: item.isRead
                ? AppColors.cardBorder
                : AppColors.cardBorderLime,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconForCategory(item.category),
                color: catColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTypography.titleSmall.copyWith(
                            fontWeight: item.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: item.isRead
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  if (item.body != null && item.body!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      item.body!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    formatter.format(item.createdAt.toLocal()),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
