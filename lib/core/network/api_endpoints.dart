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
  static const String forgotPassword = '/auth/forgot-password';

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

  // ── Shares ──────────────────────────────────────────────────────────────
  static const String sharesSummary = '/shares/summary';
  static const String sharesCustomers = '/shares/customers';
  static const String sharesTransactions = '/shares/transactions';
  static const String sharesPurchase = '/shares/purchase';
  static String shareTransactionById(int id) => '/shares/transactions/$id';
  static String shareTransactionCertificate(int id) =>
      '/shares/transactions/$id/certificate';
  static String shareTransactionReceipt(int id) =>
      '/shares/transactions/$id/receipt';
  static String shareTransactionInvoice(int id) =>
      '/shares/transactions/$id/invoice';
  static String shareSendInvoiceEmail(int id) =>
      '/shares/transactions/$id/send-email';

  // ── Pigmi Collection ────────────────────────────────────────────────────
  static const String pigmiDashboard = '/pigmi/dashboard';
  static const String pigmiCustomers = '/pigmi/customers';
  static String pigmiCustomerById(int id) => '/pigmi/customers/$id';
  static const String pigmiBankQr = '/pigmi/bank-qr';
  static const String pigmiCollections = '/pigmi/collections';
  static String pigmiCollectionById(int id) => '/pigmi/collections/$id';
  static String pigmiCollectionReceipt(int id) =>
      '/pigmi/collections/$id/receipt';
  static String pigmiCollectionReceiptPdf(int id) =>
      '/pigmi/collections/$id/receipt/pdf';
  static String pigmiSendReceiptEmail(int id) =>
      '/pigmi/collections/$id/send-email';
  static const String pigmiSchemes = '/pigmi/schemes';
  static const String pigmiDeposits = '/pigmi/deposits';
  static String pigmiDepositById(int id) => '/pigmi/deposits/$id';
  static String pigmiDepositCollect(int id) => '/pigmi/deposits/$id/collect';
  static const String pigmiDepositCollections = '/pigmi/deposit-collections';
  static String pigmiDepositCollectionReceipt(int id) =>
      '/pigmi/deposit-collections/$id/receipt';
  static String pigmiDepositCollectionReceiptPdf(int id) =>
      '/pigmi/deposit-collections/$id/receipt/pdf';

  // ── Career ──────────────────────────────────────────────────────────────
  static const String careerEvaluation = '/career/evaluation';
  static const String careerPromotionProgress = '/career/promotion-progress';
  static const String careerPromotionContributions =
      '/career/promotion-contributions';
  static const String careerPromotionRequests = '/career/promotion-requests';
  static const String careerHistory = '/career/history';

  // ── Notifications ───────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String notificationsTestPush = '/notifications/test-push';
  static const String notificationsMarkAllRead = '/notifications/mark-all-read';
  static String notificationRead(int id) => '/notifications/$id/read';

  // ── Push Device Tokens ──────────────────────────────────────────────────
  static const String deviceTokens = '/device-tokens';
  static const String deviceTokensUnregister = '/device-tokens/unregister';

  // ── Profile & security ──────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String profileShareCard = '/profile/share-card';
  static const String profilePassword = '/profile/password';
  static const String profileRequests = '/profile/requests';

  // ── Help & Support ──────────────────────────────────────────────────────
  static const String supportTickets = '/support-tickets';
  static String supportTicketById(int id) => '/support-tickets/$id';
  static String supportTicketReply(int id) => '/support-tickets/$id/reply';
}
