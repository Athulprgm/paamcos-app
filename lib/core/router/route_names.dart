/// Typed route paths & names for the Field Agent portal.
class RouteNames {
  RouteNames._();

  // ── Top level ───────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String statusGate = '/status-gate';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String changePassword = '/profile/change-password';

  // ── Shell tabs ──────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';
  static const String leads = '/leads';
  static const String downline = '/downline';
  static const String commissions = '/commissions';
  static const String career = '/career';

  // ── Nested ──────────────────────────────────────────────────────────────
  static const String leadsNew = '/leads/new';
  static const String leadDetail = '/leads/:leadId';
  static const String leadEdit = '/leads/:leadId/edit';

  static const String downlineRecruit = '/downline/recruit';
  static const String downlineDetail = '/downline/:agentId';

  static const String commissionDetail = '/commissions/:commissionId';

  static const String careerHistory = '/career/history';

  // ── Builders ────────────────────────────────────────────────────────────
  static String lead(int id) => '/leads/$id';
  static String leadEditOf(int id) => '/leads/$id/edit';
  static String downlineAgent(int id) => '/downline/$id';
  static String commission(int id) => '/commissions/$id';

  /// Tab titles aligned with the 5 shell branches.
  static const List<String> tabTitles = <String>[
    'Dashboard',
    'My Leads',
    'My Team',
    'Commissions',
    'Career',
  ];
}
