import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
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
    final NotificationCategory selectedCategory =
        ref.watch(notificationCategoryFilterProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.cardBorderColor),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: context.textPrimary,
              ),
              onPressed: () => context.safePop(RouteNames.dashboard),
            ),
          ),
        ),
        title: Text(
          context.l10n.notifications,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
          children: <Widget>[
            // Category filter chip bar
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                itemCount: kNotificationFilterTabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final NotificationCategory tab =
                      kNotificationFilterTabs[index];
                  final bool isSelected = tab == selectedCategory;
                  return FilterChip(
                    selected: isSelected,
                    showCheckmark: false,
                    label: Text(context.l10n.localizeStatus(tab.label)),
                    labelStyle: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.accentLime
                          : context.textPrimary,
                    ),
                    backgroundColor: context.cardBg,
                    selectedColor: AppColors.ink,
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.ink
                          : context.cardBorderColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    onSelected: (_) {
                      ref
                          .read(notificationCategoryFilterProvider.notifier)
                          .state = tab;
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: asyncState.when(
                loading: () => const ListPageSkeleton(hasHeader: false),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi(
                    'Unable to load notifications',
                    'അറിയിപ്പുകൾ ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () =>
                      ref.read(notificationsNotifierProvider.notifier).refresh(),
                ),
                data: (NotificationPageResult page) {
                  final int unreadCount = page.unreadCount;
                  final List<_NotificationGroup> groups =
                      _groupByDay(page.notifications);

                  return RefreshIndicator(
                    color: AppColors.ink,
                    backgroundColor: AppColors.accentLime,
                    onRefresh: () => ref
                        .read(notificationsNotifierProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: <Widget>[
                        // Top Subheader Row: unread badge & "Mark all read"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: unreadCount > 0
                                    ? AppColors.ink
                                    : context.cardBg,
                                borderRadius: BorderRadius.circular(999),
                                border: unreadCount > 0
                                    ? null
                                    : Border.all(
                                        color: context.cardBorderColor,
                                      ),
                              ),
                              child: Text(
                                unreadCount > 0
                                    ? '$unreadCount unread'
                                    : 'All caught up',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: unreadCount > 0
                                      ? Colors.white
                                      : context.textMuted,
                                ),
                              ),
                            ),
                            if (unreadCount > 0)
                              GestureDetector(
                                onTap: () async {
                                  await ref
                                      .read(
                                        notificationsNotifierProvider.notifier,
                                      )
                                      .markAllAsRead();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'All notifications marked as read.',
                                        ),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: context.textPrimary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Mark all read',
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (page.notifications.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: EmptyStateView(
                              icon: Icons.notifications_none_rounded,
                              title: 'No notifications yet',
                              message: selectedCategory ==
                                      NotificationCategory.all
                                  ? 'Updates for your commissions, lead conversions, deposits, and career will appear here.'
                                  : 'No ${selectedCategory.label.toLowerCase()} notifications right now.',
                              actionLabel: selectedCategory !=
                                      NotificationCategory.all
                                  ? 'Show All'
                                  : null,
                              onAction: selectedCategory !=
                                      NotificationCategory.all
                                  ? () {
                                      ref
                                          .read(
                                            notificationCategoryFilterProvider
                                                .notifier,
                                          )
                                          .state = NotificationCategory.all;
                                    }
                                  : null,
                            ),
                          )
                        else ...<Widget>[
                          for (final _NotificationGroup group in groups) ...<Widget>[
                            Text(
                              group.label,
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: context.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: context.cardBg,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: context.cardBorderColor,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: <Widget>[
                                  for (int i = 0;
                                      i < group.items.length;
                                      i++) ...<Widget>[
                                    if (i > 0)
                                      Divider(
                                        height: 1,
                                        color: context.cardBorderColor,
                                      ),
                                    _NotificationRowItem(
                                      notification: group.items[i],
                                      onTap: () => _handleItemTap(
                                        context,
                                        ref,
                                        group.items[i],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                          ],
                          if (page.meta.hasNextPage)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: OutlinedButton(
                                onPressed: () => ref
                                    .read(
                                      notificationsNotifierProvider.notifier,
                                    )
                                    .loadMore(),
                                child: const Text('Load older notifications'),
                              ),
                            ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Future<void> _handleItemTap(
    BuildContext context,
    WidgetRef ref,
    AgentNotificationModel item,
  ) async {
    if (item.isUnread) {
      try {
        await ref
            .read(notificationsNotifierProvider.notifier)
            .markAsRead(item.id);
      } catch (_) {
        // Non-blocking: still allow navigation
      }
    }

    if (context.mounted && item.hasDeepLink) {
      context.push(item.linkRoute!);
    }
  }

  List<_NotificationGroup> _groupByDay(List<AgentNotificationModel> items) {
    final DateTime now = DateTime.now();
    final DateTime todayStart = DateTime(now.year, now.month, now.day);
    final DateTime yesterdayStart = todayStart.subtract(const Duration(days: 1));

    final List<AgentNotificationModel> today = <AgentNotificationModel>[];
    final List<AgentNotificationModel> yesterday = <AgentNotificationModel>[];
    final List<AgentNotificationModel> earlier = <AgentNotificationModel>[];

    for (final AgentNotificationModel item in items) {
      final DateTime local = item.createdAt.toLocal();
      if (!local.isBefore(todayStart)) {
        today.add(item);
      } else if (!local.isBefore(yesterdayStart)) {
        yesterday.add(item);
      } else {
        earlier.add(item);
      }
    }

    return <_NotificationGroup>[
      if (today.isNotEmpty) _NotificationGroup(label: 'TODAY', items: today),
      if (yesterday.isNotEmpty)
        _NotificationGroup(label: 'YESTERDAY', items: yesterday),
      if (earlier.isNotEmpty)
        _NotificationGroup(label: 'EARLIER', items: earlier),
    ];
  }
}

class _NotificationGroup {
  const _NotificationGroup({required this.label, required this.items});

  final String label;
  final List<AgentNotificationModel> items;
}

class _NotificationRowItem extends StatelessWidget {
  const _NotificationRowItem({
    required this.notification,
    required this.onTap,
  });

  final AgentNotificationModel notification;
  final VoidCallback onTap;

  IconData _resolveIcon() {
    return switch (notification.category) {
      NotificationCategory.commissions => Icons.account_balance_wallet_rounded,
      NotificationCategory.leads =>
        (notification.meta?.toUpperCase() == 'CONVERTED')
            ? Icons.check_circle_outline_rounded
            : Icons.phone_forwarded_rounded,
      NotificationCategory.deposits => Icons.savings_outlined,
      NotificationCategory.shares => Icons.pie_chart_outline_rounded,
      NotificationCategory.pigmi => Icons.account_balance_wallet_rounded,
      NotificationCategory.career => Icons.emoji_events_outlined,
      NotificationCategory.branchNotices ||
      NotificationCategory.all =>
        Icons.campaign_outlined,
    };
  }

  String _formatRelativeTime(DateTime dt) {
    final DateTime local = dt.toLocal();
    final Duration diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM').format(local);
  }

  @override
  Widget build(BuildContext context) {
    final bool isUnread = notification.isUnread;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isUnread
                    ? AppColors.ink
                    : (context.isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFEBE6D9)),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                _resolveIcon(),
                size: 22,
                color: isUnread ? AppColors.accentLime : context.textPrimary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: context.textPrimary,
                    ),
                  ),
                  if (notification.body != null &&
                      notification.body!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      notification.body!,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: context.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Text(
                        _formatRelativeTime(notification.createdAt),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                      if (notification.hasDeepLink) ...<Widget>[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 11,
                          color: context.textMuted,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (isUnread)
              Container(
                margin: const EdgeInsets.only(top: 4, left: 8),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: context.isDark ? AppColors.accentLime : AppColors.ink,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
