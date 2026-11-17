import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';

/// 5-tab persistent bottom navigation shell with a clean AppBar carrying the
/// theme toggle, notification bell (unread badge) and the agent avatar.
class AgentScaffoldWithNavBar extends ConsumerWidget {
  const AgentScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const List<IconData> _icons = <IconData>[
    Icons.dashboard_rounded,
    Icons.leaderboard_rounded,
    Icons.groups_rounded,
    Icons.currency_rupee_rounded,
    Icons.emoji_events_rounded,
  ];

  static const List<IconData> _selectedIcons = <IconData>[
    Icons.dashboard_rounded,
    Icons.leaderboard_rounded,
    Icons.groups_rounded,
    Icons.currency_rupee_rounded,
    Icons.emoji_events_rounded,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    // Session bootstrap (or a mid-logout frame) -> branded splash.
    if (agent == null) return const _SessionBootstrapView();

    final int index = navigationShell.currentIndex;
    final int unreadCount = ref
            .watch(notificationsNotifierProvider)
            .valueOrNull
            ?.unreadCount ??
        0;
    final bool isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          RouteNames.tabTitles[index],
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          // Theme Toggle Quick Button
          IconButton(
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? const Color(0xFFFBBF24) : AppColors.textSecondary,
              size: 20,
            ),
          ),
          // Notification Bell
          _BellButton(
            unreadCount: unreadCount,
            onTap: () => context.push(RouteNames.notifications),
          ),
          const SizedBox(width: 4),
          // Profile Avatar
          _AvatarButton(
            agent: agent,
            onTap: () => context.push(RouteNames.profile),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: context.cardBorderColor,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: context.cardBg,
          selectedIndex: index,
          onDestinationSelected: (int i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: Icon(_icons[0]),
              selectedIcon: Icon(_selectedIcons[0], color: context.primaryColor),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(_icons[1]),
              selectedIcon: Icon(_selectedIcons[1], color: context.primaryColor),
              label: 'Leads',
            ),
            NavigationDestination(
              icon: Icon(_icons[2]),
              selectedIcon: Icon(_selectedIcons[2], color: context.primaryColor),
              label: 'Team',
            ),
            NavigationDestination(
              icon: Icon(_icons[3]),
              selectedIcon: Icon(_selectedIcons[3], color: context.primaryColor),
              label: 'Commissions',
            ),
            NavigationDestination(
              icon: Icon(_icons[4]),
              selectedIcon: Icon(_selectedIcons[4], color: context.primaryColor),
              label: 'Career',
            ),
          ],
        ),
      ),
    );
  }
}

/// Bell action with a lime unread pill.
class _BellButton extends StatelessWidget {
  const _BellButton({required this.unreadCount, required this.onTap});

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Notifications',
      icon: Badge(
        isLabelVisible: unreadCount > 0,
        label: Text(
          unreadCount > 99 ? '99+' : '$unreadCount',
          style: AppTypography.caption
              .copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
        ),
        backgroundColor: context.primaryColor,
        child: Icon(
          Icons.notifications_none_rounded,
          color: context.textPrimary,
        ),
      ),
    );
  }
}

/// Avatar action -> `/profile`.
class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.agent, required this.onTap});

  final AgentUser agent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? image =
        agent.profileImageUrl == null || agent.profileImageUrl!.isEmpty
            ? null
            : NetworkImage(agent.profileImageUrl!);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(right: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.primaryColor.withValues(alpha: 0.15),
          border: Border.all(color: context.primaryColor, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: image != null
            ? Image(
                image: image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _initialsBadge(context),
              )
            : _initialsBadge(context),
      ),
    );
  }

  Widget _initialsBadge(BuildContext context) {
    return Center(
      child: Text(
        agent.initials,
        style: AppTypography.label.copyWith(
          color: context.primaryColor,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Branded splash rendered while the session is bootstrapping.
class _SessionBootstrapView extends StatelessWidget {
  const _SessionBootstrapView();

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF1E2E25)
                      : AppColors.cardBorderLime,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 32,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'M',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Restoring your session…',
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
