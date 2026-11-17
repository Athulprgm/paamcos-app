import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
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
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.dashboard),
        ),
        title: Text(
          'Notifications',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              ref.read(notificationsNotifierProvider.notifier).markAllAsRead();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications marked as read.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: Column(
          children: <Widget>[
            // Category filter tabs
            Container(
              height: 52,
              color: context.cardBg,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: kNotificationFilterTabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final NotificationCategory tab = kNotificationFilterTabs[index];
                  final bool isSelected = tab == activeCategory;
                  return ChoiceChip(
                    label: Text(tab.label),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.18),
                    backgroundColor: context.isDark
                        ? const Color(0xFF16221C)
                        : const Color(0xFFF3F4F6),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : context.textSecondary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12.5,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : context.cardBorderColor,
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
            Divider(height: 1, color: context.dividerColor),
            // List
            Expanded(
              child: asyncState.when(
                loading: () => const ListPageSkeleton(hasHeader: false),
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
                    backgroundColor: context.cardBg,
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

    final bool isUnread = !item.isRead;
    final Color cardBackground = isUnread
        ? (context.isDark
            ? const Color(0xFF132A1C)
            : const Color(0xFFF0FDF4))
        : context.cardBg;

    final Color borderColor = isUnread
        ? (context.isDark
            ? AppColors.primary.withValues(alpha: 0.4)
            : const Color(0x3315803D))
        : context.cardBorderColor;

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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: isUnread ? 1.4 : 1.0),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isDark ? 0.25 : (isUnread ? 0.06 : 0.03),
              ),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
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
            const SizedBox(width: 14),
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
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      if (isUnread)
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
                    const SizedBox(height: 6),
                    Text(
                      item.body!,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    formatter.format(item.createdAt.toLocal()),
                    style: AppTypography.caption.copyWith(
                      color: context.textMuted,
                      fontSize: 11.5,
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
