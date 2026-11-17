/// All `/api/v1/agent/...` path constants.
///
/// Paths are relative to [AppEnv.baseUrl] which already contains the
/// `/api/v1/agent` prefix.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';

  // ── Lookups ─────────────────────────────────────────────────────────────
  static const String lookupsBootstrap = '/lookups/bootstrap';

  // ── Dashboard ───────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';

  // ── Leads ───────────────────────────────────────────────────────────────
  static const String leads = '/leads';
  static String leadById(int id) => '/leads/$id';
  static String leadQuickStatus(int id) => '/leads/$id/quick-status';

  // ── Downline ────────────────────────────────────────────────────────────
  static const String downlines = '/downlines';
  static const String downlineNextId = '/downlines/next-id';
  static String downlineById(int id) => '/downlines/$id';

  // ── Commissions ─────────────────────────────────────────────────────────
  static const String commissionsOverview = '/commissions/overview';
  static const String commissions = '/commissions';
  static String commissionById(int id) => '/commissions/$id';

  // ── Career ──────────────────────────────────────────────────────────────
  static const String careerEvaluation = '/career/evaluation';
  static const String careerPromotionRequests = '/career/promotion-requests';
  static const String careerHistory = '/career/history';

  // ── Notifications ───────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static String notificationRead(int id) => '/notifications/$id/read';

  // ── Profile & security ──────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String profilePassword = '/profile/password';
}
