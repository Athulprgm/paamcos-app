import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';

/// 5-tab persistent bottom navigation shell with an AppBar carrying the
/// notification bell (unread badge) and the agent avatar.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          RouteNames.tabTitles[index],
          style: AppTypography.titleLarge,
        ),
        actions: <Widget>[
          _BellButton(
            unreadCount: unreadCount,
            onTap: () => context.push(RouteNames.notifications),
          ),
          const SizedBox(width: 6),
          _AvatarButton(
            agent: agent,
            onTap: () => context.push(RouteNames.profile),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (int i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: Icon(_icons[0]),
            selectedIcon: Icon(_icons[0], color: AppColors.primary),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(_icons[1]),
            selectedIcon: Icon(_icons[1], color: AppColors.primary),
            label: 'Leads',
          ),
          NavigationDestination(
            icon: Icon(_icons[2]),
            selectedIcon: Icon(_icons[2], color: AppColors.primary),
            label: 'Team',
          ),
          NavigationDestination(
            icon: Icon(_icons[3]),
            selectedIcon: Icon(_icons[3], color: AppColors.primary),
            label: 'Commissions',
          ),
          NavigationDestination(
            icon: Icon(_icons[4]),
            selectedIcon: Icon(_icons[4], color: AppColors.primary),
            label: 'Career',
          ),
        ],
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
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.notifications_none_rounded),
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
        width: 34,
        height: 34,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.oliveDark,
          border: Border.all(color: AppColors.cardBorderLime, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: image != null
            ? Image(image: image, fit: BoxFit.cover, errorBuilder:
                (_, __, ___) => _initialsBadge())
            : _initialsBadge(),
      ),
    );
  }

  Widget _initialsBadge() {
    return Center(
      child: Text(
        agent.initials,
        style: AppTypography.label.copyWith(
          color: AppColors.primary,
          fontSize: 12,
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
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.cardBorderLime),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: AppColors.glowLime,
                    blurRadius: 30,
                    spreadRadius: -6,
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
            const SizedBox(height: 26),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Restoring your session…',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
