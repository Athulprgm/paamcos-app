import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/agent_scaffold_with_navbar.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/presentation/screens/agent_status_gate_screen.dart';
import 'package:multicred_agent/features/auth/presentation/screens/login_screen.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/career/presentation/screens/career_screen.dart';
import 'package:multicred_agent/features/career/presentation/screens/promotion_history_screen.dart';
import 'package:multicred_agent/features/commissions/presentation/screens/commission_detail_screen.dart';
import 'package:multicred_agent/features/commissions/presentation/screens/my_commissions_screen.dart';
import 'package:multicred_agent/features/dashboard/presentation/screens/agent_dashboard_screen.dart';
import 'package:multicred_agent/features/downline/presentation/screens/downline_detail_screen.dart';
import 'package:multicred_agent/features/downline/presentation/screens/my_team_screen.dart';
import 'package:multicred_agent/features/downline/presentation/screens/recruit_downline_screen.dart';
import 'package:multicred_agent/features/leads/presentation/screens/lead_detail_screen.dart';
import 'package:multicred_agent/features/leads/presentation/screens/lead_form_screen.dart';
import 'package:multicred_agent/features/leads/presentation/screens/my_leads_screen.dart';
import 'package:multicred_agent/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multicred_agent/features/profile/presentation/screens/change_password_screen.dart';
import 'package:multicred_agent/features/profile/presentation/screens/profile_screen.dart';

/// Auth / status redirect guard.
///
/// * no agent        -> `/login`
/// * non-active agent -> `/status-gate`
/// * active agent    -> free navigation (blocked from login/status-gate)
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _subscription = _ref.listen<AsyncValue<AgentUser?>>(
      authNotifierProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AsyncValue<AgentUser?>> _subscription;

  String? redirect(BuildContext context, GoRouterState state) {
    final AsyncValue<AgentUser?> auth = _ref.read(authNotifierProvider);
    final String location = state.matchedLocation;

    // Session bootstrap in progress - keep the current location (the shell
    // renders the branded splash until the session resolves).
    if (auth.isLoading && !auth.hasValue && !auth.hasError) return null;

    final AgentUser? agent = auth.valueOrNull;

    if (agent == null) {
      return location == RouteNames.login ? null : RouteNames.login;
    }

    if (!agent.isActive) {
      return location == RouteNames.statusGate ? null : RouteNames.statusGate;
    }

    if (location == RouteNames.login || location == RouteNames.statusGate) {
      return RouteNames.dashboard;
    }

    return null;
  }

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

/// Application router (`keepAlive` - never rebuilt on auth changes; the
/// [RouterNotifier] refreshes it instead).
final routerProvider = Provider<GoRouter>((ref) {
  final RouterNotifier notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: RouteNames.dashboard,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: <RouteBase>[
      // ── Unauthenticated / gated routes ──────────────────────────────────
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.statusGate,
        name: 'status-gate',
        builder: (BuildContext context, GoRouterState state) =>
            const AgentStatusGateScreen(),
      ),

      // ── Global routes ───────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.notifications,
        name: 'notifications',
        builder: (BuildContext context, GoRouterState state) =>
            const NotificationsScreen(),
      ),
      GoRoute(
        path: RouteNames.profile,
        name: 'profile',
        builder: (BuildContext context, GoRouterState state) =>
            const ProfileScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'change-password',
            name: 'change-password',
            builder: (BuildContext context, GoRouterState state) =>
                const ChangePasswordScreen(),
          ),
        ],
      ),

      // ── 5-tab persistent shell ──────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
                StatefulNavigationShell navigationShell) =>
            AgentScaffoldWithNavBar(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          // Tab 0 - Dashboard
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.dashboard,
                name: 'dashboard',
                builder: (BuildContext context, GoRouterState state) =>
                    const AgentDashboardScreen(),
              ),
            ],
          ),

          // Tab 1 - My Leads
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.leads,
                name: 'leads',
                builder: (BuildContext context, GoRouterState state) =>
                    const MyLeadsScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'new',
                    name: 'leads-new',
                    builder: (BuildContext context, GoRouterState state) =>
                        const LeadFormScreen(),
                  ),
                  GoRoute(
                    path: ':leadId',
                    name: 'lead-detail',
                    builder: (BuildContext context, GoRouterState state) =>
                        LeadDetailScreen(
                      leadId: int.parse(state.pathParameters['leadId']!),
                    ),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'edit',
                        name: 'lead-edit',
                        builder: (BuildContext context, GoRouterState state) =>
                            LeadFormScreen(
                          leadId: int.parse(state.pathParameters['leadId']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Tab 2 - My Team
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.downline,
                name: 'downline',
                builder: (BuildContext context, GoRouterState state) =>
                    const MyTeamScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'recruit',
                    name: 'downline-recruit',
                    builder: (BuildContext context, GoRouterState state) =>
                        const RecruitDownlineScreen(),
                  ),
                  GoRoute(
                    path: ':agentId',
                    name: 'downline-detail',
                    builder: (BuildContext context, GoRouterState state) =>
                        DownlineDetailScreen(
                      agentId: int.parse(state.pathParameters['agentId']!),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Tab 3 - Commissions
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.commissions,
                name: 'commissions',
                builder: (BuildContext context, GoRouterState state) =>
                    const MyCommissionsScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':commissionId',
                    name: 'commission-detail',
                    builder: (BuildContext context, GoRouterState state) =>
                        CommissionDetailScreen(
                      commissionId:
                          int.parse(state.pathParameters['commissionId']!),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Tab 4 - Career
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.career,
                name: 'career',
                builder: (BuildContext context, GoRouterState state) =>
                    const CareerScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'history',
                    name: 'career-history',
                    builder: (BuildContext context, GoRouterState state) =>
                        const PromotionHistoryScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
