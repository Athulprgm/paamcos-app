import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/presentation/screens/my_shares_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_invoice_screen.dart';
import 'package:multicred_agent/features/shares/presentation/screens/share_purchase_screen.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class _FakeMockTokenStore extends AuthTokenStore {
  _FakeMockTokenStore() : super(SecureStorageService());

  @override
  bool get isMockToken => true;

  @override
  bool get hasToken => true;

  @override
  String? get token => 'mock-token-demo';
}

void main() {
  group('MockAgentDatabase Share Management', () {
    test('summary and dashboard expose ₹100/share shareholding metrics', () {
      final MockAgentDatabase db = MockAgentDatabase.instance;
      final AgentUser agent = db.primaryDemoAgent;

      final ShareSummaryModel summary = db.shareSummary(agent);
      expect(summary.shareConfig.shareValue, 100.0);
      expect(summary.shareConfig.minAgentInitialShares, 5);
      expect(summary.shareConfig.minCustomerInitialShares, 1);
      expect(summary.account, isNotNull);
      expect(summary.account!.totalShares, 5);
      expect(summary.account!.totalAmount, 500.0);
      expect(summary.kpis.pendingPurchasesCount, greaterThanOrEqualTo(1));

      final DashboardSummary dash = db.dashboard(agent);
      expect(dash.shareSummary, isNotNull);
      expect(dash.shareSummary!.totalShares, 5);
      expect(dash.shareSummary!.totalShareCapital, 500.0);
      expect(dash.shareSummary!.shareValue, 100.0);
    });

    test('enforces minimum 5 initial shares for a zero-balance agent', () {
      final MockAgentDatabase db = MockAgentDatabase.instance;
      final AgentUser freshAgent = db.primaryDemoAgent.copyWith(
        id: 99991,
        agentId: 'AG-2026-991',
        name: 'Fresh Agent',
      );

      expect(
        () => db.purchaseShares(
          freshAgent,
          SharePurchaseInput(
            holderType: ShareHolderType.agent,
            sharesCount: 4,
            paymentMode: 'CASH',
            paymentReference: 'FRESH-UNDER-MIN',
            paymentDate: DateTime(2026, 12, 10),
          ),
        ),
        throwsA(isA<ValidationException>()),
      );

      final ShareTransactionModel created = db.purchaseShares(
        freshAgent,
        SharePurchaseInput(
          holderType: ShareHolderType.agent,
          sharesCount: 5,
          paymentMode: 'BANK_TRANSFER',
          paymentReference: 'FRESH-MIN-5',
          paymentDate: DateTime(2026, 12, 10),
        ),
      );
      expect(created.sharesCount, 5);
      expect(created.amount, 500.0);
      expect(created.purchaseType, 'INITIAL');
      expect(created.status, ShareTransactionStatus.pendingVerification);

      // Duplicate pending initial agent purchase is blocked.
      expect(
        () => db.purchaseShares(
          freshAgent,
          SharePurchaseInput(
            holderType: ShareHolderType.agent,
            sharesCount: 5,
            paymentMode: 'CASH',
            paymentReference: 'FRESH-DUP-INITIAL',
            paymentDate: DateTime(2026, 12, 10),
          ),
        ),
        throwsA(isA<BusinessException>()),
      );
    });

    test(
      'supports customer initial purchase (min 1 share), idempotency, duplicate reference guard, receipt & certificate',
      () {
        final MockAgentDatabase db = MockAgentDatabase.instance;
        final AgentUser agent = db.primaryDemoAgent;
        final List<ShareCustomerOption> customers = db.shareCustomers(agent);
        final ShareCustomerOption zeroShareCust = customers.firstWhere(
          (ShareCustomerOption c) => c.totalShares == 0,
        );

        final String idemKey = 'test-idem-${DateTime.now().microsecondsSinceEpoch}';
        final ShareTransactionModel first = db.purchaseShares(
          agent,
          SharePurchaseInput(
            holderType: ShareHolderType.customer,
            customerId: zeroShareCust.id,
            sharesCount: 1,
            paymentMode: 'ONLINE_UPI',
            paymentReference: 'UPI-CUST-TEST-01',
            paymentDate: DateTime(2026, 12, 10),
            idempotencyKey: idemKey,
          ),
        );
        expect(first.sharesCount, 1);
        expect(first.amount, 100.0);
        expect(first.holderType, ShareHolderType.customer);
        expect(first.status, ShareTransactionStatus.pendingVerification);

        // Idempotent retry returns the same transaction.
        final ShareTransactionModel retry = db.purchaseShares(
          agent,
          SharePurchaseInput(
            holderType: ShareHolderType.customer,
            customerId: zeroShareCust.id,
            sharesCount: 1,
            paymentMode: 'ONLINE_UPI',
            paymentReference: 'UPI-CUST-TEST-01',
            paymentDate: DateTime(2026, 12, 10),
            idempotencyKey: idemKey,
          ),
        );
        expect(retry.id, first.id);

        // Duplicate payment reference across another request is rejected.
        expect(
          () => db.purchaseShares(
            agent,
            SharePurchaseInput(
              holderType: ShareHolderType.agent,
              sharesCount: 2,
              paymentMode: 'ONLINE_UPI',
              paymentReference: 'UPI-CUST-TEST-01',
              paymentDate: DateTime(2026, 12, 10),
            ),
          ),
          throwsA(isA<ValidationException>()),
        );

        // Pending purchase yields receipt, but refuses certificate before approval.
        final ShareReceiptModel receipt = db.shareReceipt(first.id);
        expect(receipt.amount, 100.0);
        expect(
          () => db.shareCertificate(first.id),
          throwsA(isA<BusinessException>()),
        );

        // Seeded approved purchase #501 issues a valid digital share certificate.
        final ShareCertificateModel cert = db.shareCertificate(501);
        expect(cert.certificateNumber, 'SHC-2026-00001');
        expect(cert.sharesCount, 5);
        expect(cert.totalAmount, 500.0);

        // Seeded approved purchase #501 issues an official invoice & profile bundle.
        final ShareInvoiceModel invoice = db.shareInvoice(501);
        expect(invoice.invoiceNumber, 'SHINV-2026-0001');
        expect(invoice.amount, 500.0);
        expect(invoice.distinctiveRange, '0000001 - 0000005');
        expect(
          () => db.shareInvoice(first.id),
          throwsA(isA<BusinessException>()),
        );

        final ShareProfileCardBundle bundle = db.shareProfileBundle(agent);
        expect(bundle.shareCard.hasShareAccount, isTrue);
        expect(bundle.shareCard.shareAccountNumber, 'SHA-2026-0001');
        expect(bundle.invoices, isNotEmpty);
        expect(bundle.invoices.first.invoiceNumber, 'SHINV-2026-0001');

        // Filter and search work on transactions page.
        final ShareTransactionsPageResult customerApproved =
            db.shareTransactionsPage(
          agent: agent,
          holderType: ShareHolderType.customer,
          status: ShareTransactionStatus.approved,
          search: 'Ramesh',
        );
        expect(customerApproved.transactions.length, 1);
        expect(customerApproved.transactions.first.holderName, 'Ramesh Nair');
      },
    );
  });

  group('Share Management Screens', () {
    testWidgets('MySharesScreen renders shareholding card and transactions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authTokenStoreProvider.overrideWithValue(_FakeMockTokenStore()),
          ],
          child: const MaterialApp(
            home: MySharesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Shares'), findsWidgets);
      expect(find.text('SHA-2026-0001'), findsOneWidget);
      expect(find.text('Buy Shares'), findsOneWidget);
      expect(find.text('Ramesh Nair'), findsOneWidget);
    });

    testWidgets('SharePurchaseScreen auto-calculates share capital', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authTokenStoreProvider.overrideWithValue(_FakeMockTokenStore()),
          ],
          child: const MaterialApp(
            home: SharePurchaseScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Purchase Shares'), findsOneWidget);
      expect(find.text('5 shares'), findsOneWidget);
      expect(find.text(InrFormatter.format(500.0)), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Number of Shares'),
        '10',
      );
      await tester.pump();

      expect(find.text('10 shares'), findsOneWidget);
      expect(find.text(InrFormatter.format(1000.0)), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('ShareInvoiceScreen renders official invoice details', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authTokenStoreProvider.overrideWithValue(_FakeMockTokenStore()),
          ],
          child: const MaterialApp(
            home: ShareInvoiceScreen(transactionId: 501),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('OFFICIAL SHARE INVOICE'), findsOneWidget);
      expect(find.text('SHINV-2026-0001'), findsOneWidget);
      expect(find.text('SHC-2026-00001'), findsOneWidget);
      expect(find.text(InrFormatter.format(500.0)), findsOneWidget);
    });

    testWidgets(
      'MySharesScreen renders Pending Initial Allotment without overflow at 720x1280 and 1.3x textScaleFactor',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(720, 1280);
        tester.view.devicePixelRatio = 2.0; // 360x640 logical dp
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const ShareSummaryModel zeroShareSummary = ShareSummaryModel(
          kpis: ShareKpisModel(
            totalShares: 0,
            totalShareCapital: 0,
            pendingPurchasesCount: 1,
            pendingPurchasesAmount: 500,
            certificatesCount: 0,
            introducedCustomerShareholders: 0,
          ),
          shareConfig: ShareConfigModel(
            shareValue: 100,
            minAgentInitialShares: 5,
            minNextAgentShares: 5,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeMockTokenStore()),
              shareSummaryProvider.overrideWith((_) async => zeroShareSummary),
              shareTransactionsProvider.overrideWith(
                (_) async => const ShareTransactionsPageResult(
                  transactions: <ShareTransactionModel>[],
                  meta: PaginationMeta(),
                ),
              ),
            ],
            child: MaterialApp(
              builder: (BuildContext context, Widget? child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: child!,
                );
              },
              home: const MySharesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pending Initial Allotment'), findsOneWidget);
        expect(find.text('0 Approved Shares'), findsOneWidget);
        expect(find.text('Min next: 5 sh'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
