import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/agent_scaffold_with_navbar.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/presentation/screens/agent_status_gate_screen.dart';
import 'package:multicred_agent/features/auth/presentation/screens/get_started_screen.dart';
import 'package:multicred_agent/features/auth/presentation/screens/login_screen.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/career/presentation/screens/career_screen.dart';
import 'package:multicred_agent/features/career/presentation/screens/promotion_history_screen.dart';
import 'package:multicred_agent/features/career/presentation/screens/promotion_statement_screen.dart';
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
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_accounts_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_amount_collection_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_collection_detail_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_collect_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_collection_detail_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_customer_detail_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_customer_form_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_dashboard_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_history_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_receipt_screen.dart';
import 'package:multicred_agent/features/profile/presentation/screens/change_password_screen.dart';
import 'package:multicred_agent/features/profile/presentation/screens/profile_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/my_shares_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_certificate_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_purchase_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_receipt_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_invoice_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_transaction_detail_screen.dart';
import 'package:multicred_agent/features/support/presentation/screens/support_ticket_detail_screen.dart';
import 'package:multicred_agent/features/support/presentation/screens/support_tickets_screen.dart';

/// Auth / status redirect guard.
///
/// * unauthenticated -> `/get-started` (or `/login` if already navigating to login)
/// * non-active agent -> `/status-gate`
/// * active agent     -> free navigation (blocked from get-started/login/status-gate)
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _authSubscription = _ref.listen<AsyncValue<AgentUser?>>(
      authNotifierProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AsyncValue<AgentUser?>> _authSubscription;
  GoRouter? _router;

  /// Attaches the owning [GoRouter] so redirects can avoid pushing a shell
  /// route onto a stack that already hosts [StatefulShellRoute].
  void attachRouter(GoRouter router) {
    _router = router;
  }

  String get _safeDashboardTarget {
    final bool isInsideShell = _router?.routerDelegate.currentConfiguration
            .matches
            .any((RouteMatchBase m) => m is ShellRouteMatch) ??
        false;
    return isInsideShell ? RouteNames.blockedRedirect : RouteNames.dashboard;
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final AsyncValue<AgentUser?> auth = _ref.read(authNotifierProvider);
    final String location = state.matchedLocation;

    // Session bootstrap in progress - keep the current location (renders splash).
    if (auth.isLoading && !auth.hasValue && !auth.hasError) return null;

    final AgentUser? agent = auth.valueOrNull;

    // Unauthenticated: default to Get Started page on launch/reload/refresh.
    if (agent == null) {
      if (location == RouteNames.getStarted || location == RouteNames.login) {
        return null;
      }
      return RouteNames.getStarted;
    }

    if (!agent.isActive) {
      return location == RouteNames.statusGate ? null : RouteNames.statusGate;
    }

    if (location == RouteNames.getStarted ||
        location == RouteNames.login ||
        location == RouteNames.statusGate) {
      return RouteNames.dashboard;
    }

    // Separate dedicated Pigmi-only collection agents from full-agent modules
    if (agent.isPigmiOnly &&
        (location.startsWith(RouteNames.leads) ||
            location.startsWith(RouteNames.downline) ||
            location.startsWith(RouteNames.commissions) ||
            location.startsWith(RouteNames.shares) ||
            location.startsWith(RouteNames.career))) {
      return _safeDashboardTarget;
    }

    // Normal agents can only access Pigmi routes when Pigmi is assigned/enabled
    if (!agent.pigmiEnabled && location.startsWith(RouteNames.pigmi)) {
      return _safeDashboardTarget;
    }

    return null;
  }

  @override
  void dispose() {
    _authSubscription.close();
    super.dispose();
  }
}

/// Application router (`keepAlive` - never rebuilt on auth changes; the
/// [RouterNotifier] refreshes it instead).
final routerProvider = Provider<GoRouter>((ref) {
  final RouterNotifier notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  final GoRouter router = GoRouter(
    initialLocation: RouteNames.getStarted,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.blockedRedirect,
        name: 'blocked-redirect',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            NoTransitionPage<void>(
          key: state.pageKey,
          child: const _BlockedRouteRedirectScreen(),
        ),
      ),
      // ── Unauthenticated / gated routes ──────────────────────────────────
      GoRoute(
        path: RouteNames.getStarted,
        name: 'get-started',
        builder: (BuildContext context, GoRouterState state) =>
            const GetStartedScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: const LoginScreen(),
            transitionsBuilder: (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              const Offset begin = Offset(1.0, 0.0);
              const Offset end = Offset.zero;
              const Curve curve = Curves.easeInOutCubic;
              final Animatable<Offset> tween =
                  Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              final Animation<Offset> offsetAnimation = animation.drive(tween);
              final Animation<double> fadeAnimation = CurvedAnimation(
                parent: animation,
                curve: Curves.easeIn,
              );

              return SlideTransition(
                position: offsetAnimation,
                child: FadeTransition(
                  opacity: fadeAnimation,
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 400),
          );
        },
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
        path: RouteNames.supportDetail,
        name: 'support-detail',
        builder: (BuildContext context, GoRouterState state) =>
            SupportTicketDetailScreen(
          ticketId: int.parse(state.pathParameters['ticketId']!),
        ),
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

      // ── Full-screen Sub-routes (pushed over shell) ─────────────────────
      GoRoute(
        path: RouteNames.leadsNew,
        name: 'leads-new',
        builder: (BuildContext context, GoRouterState state) =>
            const LeadFormScreen(),
      ),
      GoRoute(
        path: RouteNames.leadDetail,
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
      GoRoute(
        path: RouteNames.downlineRecruit,
        name: 'downline-recruit',
        builder: (BuildContext context, GoRouterState state) =>
            const RecruitDownlineScreen(),
      ),
      GoRoute(
        path: RouteNames.downlineDetail,
        name: 'downline-detail',
        builder: (BuildContext context, GoRouterState state) =>
            DownlineDetailScreen(
          agentId: int.parse(state.pathParameters['agentId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.commissionDetail,
        name: 'commission-detail',
        builder: (BuildContext context, GoRouterState state) =>
            CommissionDetailScreen(
          commissionId:
              int.parse(state.pathParameters['commissionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.shares,
        name: 'shares',
        builder: (BuildContext context, GoRouterState state) =>
            const MySharesScreen(),
      ),
      GoRoute(
        path: RouteNames.sharesPurchase,
        name: 'shares-purchase',
        builder: (BuildContext context, GoRouterState state) =>
            const SharePurchaseScreen(),
      ),
      GoRoute(
        path: RouteNames.shareTransactionDetail,
        name: 'share-transaction-detail',
        builder: (BuildContext context, GoRouterState state) =>
            ShareTransactionDetailScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.shareCertificate,
        name: 'share-certificate',
        builder: (BuildContext context, GoRouterState state) =>
            ShareCertificateScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.shareReceipt,
        name: 'share-receipt',
        builder: (BuildContext context, GoRouterState state) =>
            ShareReceiptScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.shareInvoice,
        name: 'share-invoice',
        builder: (BuildContext context, GoRouterState state) =>
            ShareInvoiceScreen(
          transactionId: int.parse(state.pathParameters['transactionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.careerHistory,
        name: 'career-history',
        builder: (BuildContext context, GoRouterState state) =>
            const PromotionHistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.careerStatement,
        name: 'career-statement',
        builder: (BuildContext context, GoRouterState state) =>
            const PromotionStatementScreen(),
      ),
      GoRoute(
        path: RouteNames.pigmi,
        name: 'pigmi',
        builder: (BuildContext context, GoRouterState state) =>
            const PigmiDashboardScreen(),
      ),
      GoRoute(
        path: RouteNames.pigmiCollect,
        name: 'pigmi-collect',
        builder: (BuildContext context, GoRouterState state) {
          final int? accountId = int.tryParse(
            state.uri.queryParameters['accountId'] ?? '',
          );
          return PigmiCollectScreen(initialAccountId: accountId);
        },
      ),
      GoRoute(
        path: RouteNames.pigmiCustomerNew,
        name: 'pigmi-customer-new',
        builder: (BuildContext context, GoRouterState state) =>
            const PigmiCustomerFormScreen(),
      ),
      GoRoute(
        path: RouteNames.pigmiCustomerDetail,
        name: 'pigmi-customer-detail',
        builder: (BuildContext context, GoRouterState state) =>
            PigmiCustomerDetailScreen(
          customerId: int.parse(state.pathParameters['customerId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.pigmiCustomerEdit,
        name: 'pigmi-customer-edit',
        builder: (BuildContext context, GoRouterState state) =>
            PigmiCustomerFormScreen(
          customerId: int.parse(state.pathParameters['customerId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.pigmiHistory,
        name: 'pigmi-history',
        builder: (BuildContext context, GoRouterState state) =>
            const PigmiHistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.pigmiCollectionDetail,
        name: 'pigmi-collection-detail',
        builder: (BuildContext context, GoRouterState state) =>
            PigmiCollectionDetailScreen(
          collectionId: int.parse(state.pathParameters['collectionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.pigmiReceipt,
        name: 'pigmi-receipt',
        builder: (BuildContext context, GoRouterState state) =>
            PigmiReceiptScreen(
          collectionId: int.parse(state.pathParameters['collectionId']!),
        ),
      ),
      GoRoute(
        path: RouteNames.depositsCollection,
        name: RouteNames.depositsCollection,
        builder: (BuildContext context, GoRouterState state) {
          final int? depositId = int.tryParse(
            state.uri.queryParameters['depositId'] ?? '',
          );
          final DepositAccountSummaryModel? extra =
              state.extra is DepositAccountSummaryModel
                  ? state.extra as DepositAccountSummaryModel
                  : null;
          return DepositAmountCollectionScreen(
            initialDepositId: depositId ?? extra?.depositId,
            initialAccount: extra,
          );
        },
      ),
      GoRoute(
        path: RouteNames.pigmiDeposits,
        name: RouteNames.pigmiDeposits,
        builder: (BuildContext context, GoRouterState state) =>
            const DepositAccountsScreen(),
      ),
      GoRoute(
        path: RouteNames.pigmiDepositCollection,
        name: RouteNames.pigmiDepositCollection,
        builder: (BuildContext context, GoRouterState state) {
          final int? depositId = int.tryParse(
            state.uri.queryParameters['depositId'] ?? '',
          );
          final DepositAccountSummaryModel? extra =
              state.extra is DepositAccountSummaryModel
                  ? state.extra as DepositAccountSummaryModel
                  : null;
          return DepositAmountCollectionScreen(
            initialDepositId: depositId ?? extra?.depositId,
            initialAccount: extra,
          );
        },
      ),
      GoRoute(
        path: RouteNames.pigmiDepositCollect,
        name: RouteNames.pigmiDepositCollect,
        builder: (BuildContext context, GoRouterState state) {
          final int id = int.parse(state.pathParameters['id']!);
          final DepositAccountSummaryModel? extra =
              state.extra is DepositAccountSummaryModel
                  ? state.extra as DepositAccountSummaryModel
                  : null;
          return DepositAmountCollectionScreen(
            initialDepositId: id,
            initialAccount: extra,
          );
        },
      ),
      GoRoute(
        path: RouteNames.pigmiDepositCollectionDetail,
        name: 'pigmi-deposit-collection-detail',
        builder: (BuildContext context, GoRouterState state) {
          final DepositCollectionSubmissionModel? extra =
              state.extra is DepositCollectionSubmissionModel
                  ? state.extra as DepositCollectionSubmissionModel
                  : null;
          return DepositCollectionDetailScreen(
            collectionId: int.parse(state.pathParameters['collectionId']!),
            initialSubmission: extra,
          );
        },
      ),
      GoRoute(
        path: RouteNames.pigmiDepositReceipt,
        name: 'pigmi-deposit-receipt',
        builder: (BuildContext context, GoRouterState state) =>
            PigmiReceiptScreen(
          collectionId: int.parse(state.pathParameters['collectionId']!),
          isDeposit: true,
        ),
      ),

      // ── 5-tab persistent shell ──────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
                StatefulNavigationShell navigationShell) =>
            AgentScaffoldWithNavBar(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          // Tab 0 - Dashboard (or Pigmi Dashboard for Pigmi-only Collection Agents)
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.dashboard,
                name: 'dashboard',
                builder: (BuildContext context, GoRouterState state) {
                  return Consumer(
                    builder: (BuildContext context, WidgetRef ref, _) {
                      final AgentUser? agent =
                          ref.watch(authNotifierProvider).valueOrNull;
                      if (agent != null && agent.isPigmiOnly) {
                        return const PigmiDashboardScreen(isRootHome: true);
                      }
                      return const AgentDashboardScreen();
                    },
                  );
                },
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
              ),
            ],
          ),

          // Tab 5 - Help & Support
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RouteNames.support,
                name: 'support',
                builder: (BuildContext context, GoRouterState state) =>
                    const SupportTicketsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  notifier.attachRouter(router);
  return router;
});

class _BlockedRouteRedirectScreen extends StatefulWidget {
  const _BlockedRouteRedirectScreen();

  @override
  State<_BlockedRouteRedirectScreen> createState() =>
      _BlockedRouteRedirectScreenState();
}

class _BlockedRouteRedirectScreenState
    extends State<_BlockedRouteRedirectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      GoRouter.of(context).go(RouteNames.dashboard);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: SizedBox.shrink(),
      );
}
