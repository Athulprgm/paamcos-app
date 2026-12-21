/// Typed route paths & names for the Field Agent portal.
class RouteNames {
  RouteNames._();

  // ── Top level ───────────────────────────────────────────────────────────
  static const String getStarted = '/get-started';
  static const String login = '/login';
  static const String statusGate = '/status-gate';
  static const String blockedRedirect = '/redirect-dashboard';
  static const String notifications = '/notifications';
  static const String support = '/support';
  static const String supportDetail = '/support/:ticketId';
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

  static const String shares = '/shares';
  static const String sharesPurchase = '/shares/purchase';
  static const String shareTransactionDetail =
      '/shares/transactions/:transactionId';
  static const String shareCertificate =
      '/shares/transactions/:transactionId/certificate';
  static const String shareReceipt =
      '/shares/transactions/:transactionId/receipt';
  static const String shareInvoice =
      '/shares/transactions/:transactionId/invoice';

  static const String pigmi = '/pigmi';
  static const String pigmiCollect = '/pigmi/collect';
  static const String pigmiCustomers = '/pigmi/customers';
  static const String pigmiCustomerNew = '/pigmi/customers/new';
  static const String pigmiCustomerDetail = '/pigmi/customers/:customerId';
  static const String pigmiCustomerEdit = '/pigmi/customers/:customerId/edit';
  static const String pigmiHistory = '/pigmi/history';
  static const String pigmiCollectionDetail =
      '/pigmi/collections/:collectionId';
  static const String pigmiReceipt =
      '/pigmi/collections/:collectionId/receipt';
  static const String depositsCollection = '/deposit-collection';
  static const String pigmiDeposits = '/pigmi/deposits';
  static const String pigmiDepositCollection = '/pigmi/deposits/collect';
  static const String pigmiDepositCollect = '/pigmi/deposits/:id/collect';
  static const String pigmiDepositCollectionDetail =
      '/pigmi/deposit-collections/:collectionId';
  static const String pigmiDepositReceipt =
      '/pigmi/deposit-collections/:collectionId/receipt';

  static const String careerHistory = '/career/history';
  static const String careerStatement = '/career/statement';

  // ── Builders ────────────────────────────────────────────────────────────
  static String lead(int id) => '/leads/$id';
  static String leadEditOf(int id) => '/leads/$id/edit';
  static String downlineAgent(int id) => '/downline/$id';
  static String commission(int id) => '/commissions/$id';
  static String shareTransaction(int id) => '/shares/transactions/$id';
  static String shareCertificateOf(int id) =>
      '/shares/transactions/$id/certificate';
  static String shareReceiptOf(int id) => '/shares/transactions/$id/receipt';
  static String shareInvoiceOf(int id) => '/shares/transactions/$id/invoice';
  static String pigmiCustomerOf(int id) => '/pigmi/customers/$id';
  static String pigmiCustomerEditOf(int id) => '/pigmi/customers/$id/edit';
  static String pigmiCollectionOf(int id) => '/pigmi/collections/$id';
  static String pigmiReceiptOf(int id) => '/pigmi/collections/$id/receipt';
  static String pigmiDepositCollectionOf(int id) =>
      '/pigmi/deposit-collections/$id';
  static String pigmiDepositReceiptOf(int id) =>
      '/pigmi/deposit-collections/$id/receipt';
  static String supportTicketOf(int id) => '/support/$id';

  /// Tab titles aligned with the 6 shell branches.
  static const List<String> tabTitles = <String>[
    'Dashboard',
    'My Leads',
    'My Team',
    'Commissions',
    'Career',
    'Support',
  ];
}
