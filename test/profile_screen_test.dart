import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/localization/app_language.dart';
import 'package:multicred_agent/core/localization/locale_provider.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/lookups/data/models/agent_rank_model.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/profile/presentation/screens/profile_screen.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

void main() {
  final AgentUser testAgent = AgentUser(
    id: 4,
    agentId: 'AG-2026-004',
    memberCode: 'MEM-004',
    name: 'Athul Krishna',
    email: 'athul@multicred.internal',
    phone: '9876543210',
    status: AgentAccountStatus.active,
    joiningDate: DateTime(2026, 11, 18),
    place: 'Kochi',
    address: '123 Palm Grove, Marine Drive, Kochi 682031',
    rank: const AgentRankSummary(id: 1, name: 'Senior Advisor', code: 'ADV', level: 2),
    branch: const BranchSummary(id: 1, name: 'Central HQ Branch', code: 'HQ01'),
  );

  Widget createWidgetUnderTest({AgentUser? agentOverride}) {
    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith(
          () => _MockAuthNotifier(agentOverride ?? testAgent),
        ),
        profileChangeRequestsProvider.overrideWith(
          (ref) async => <AgentProfileChangeRequest>[
            AgentProfileChangeRequest(
              id: 1,
              requestNumber: 'CR20261118-0001',
              agentId: 4,
              phone: '9845000000',
              requestedChanges: const <String, dynamic>{
                'phone': <String, dynamic>{
                  'field': 'Mobile Number',
                  'old': '9876543210',
                  'new': '9845000000',
                },
              },
              reason: 'New primary SIM card',
              isUrgent: true,
              status: 'pending',
              createdAt: DateTime(2026, 11, 18, 10, 30),
            ),
          ],
        ),
        profileShareCardProvider.overrideWith(
          (ref) async => ShareProfileCardBundle(
            shareCard: ShareCardModel(
              hasShareAccount: true,
              shareAccountNumber: 'SHA-2026-0004',
              holderType: ShareHolderType.agent,
              holderName: 'Athul Krishna',
              holderCode: 'AG-2026-004',
              status: 'ACTIVE',
              totalShares: 5,
              sharePrice: 100.0,
              totalShareCapital: 500.0,
              certificatesCount: 1,
              distinctiveRanges: const <String>['0000001 - 0000005'],
              latestCertificateNumber: 'SHC-2026-00004',
              firstAllottedAt: DateTime(2026, 12, 10),
              lastPurchaseAt: DateTime(2026, 12, 10),
            ),
            invoices: <ShareProfileInvoiceItem>[
              ShareProfileInvoiceItem(
                transactionId: 501,
                invoiceNumber: 'SHINV-2026-0001',
                transactionNumber: 'SHT-2026-0001',
                certificateNumber: 'SHC-2026-00004',
                shareAccountNumber: 'SHA-2026-0004',
                purchaseType: 'INITIAL',
                sharesCount: 5,
                sharePrice: 100.0,
                amount: 500.0,
                distinctiveRange: '0000001 - 0000005',
                approvedAt: DateTime(2026, 12, 10),
              ),
            ],
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const ProfileScreen(),
      ),
    );
  }

  testWidgets('Renders all software design sections matching http://127.0.0.1:8000/superadmin/profile', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // 1. Header & ID Card
    expect(find.text('Profile Settings'), findsWidgets);
    expect(find.text('Active Account'), findsWidgets);
    expect(find.text('PAAMCOS'), findsOneWidget);
    expect(find.text('Co-operative Banking'), findsOneWidget);
    expect(find.text('OFFICIAL ID'), findsOneWidget);
    expect(find.text('Athul Krishna'), findsWidgets);
    expect(find.text('Senior Advisor (L2)'), findsOneWidget);

    // 2. ID Spec Grid
    expect(find.text('ID NUMBER'), findsOneWidget);
    expect(find.text('AG-2026-004'), findsWidgets);
    expect(find.text('MOBILE'), findsOneWidget);
    expect(find.text('9876543210'), findsWidgets);
    expect(find.text('STATUS'), findsOneWidget);
    expect(find.text('JOINED'), findsOneWidget);
    expect(find.text('BRANCH / TERRITORY'), findsOneWidget);
    expect(find.text('Central HQ Branch'), findsOneWidget);

    // 2b. Equity Share Card & Approved Invoices
    expect(find.text('EQUITY SHARE CARD'), findsOneWidget);
    expect(find.text('SHA-2026-0004'), findsOneWidget);
    expect(find.text('SHC-2026-00004'), findsOneWidget);
    expect(find.text('Approved Share Invoices'), findsOneWidget);
    expect(find.text('SHINV-2026-0001'), findsOneWidget);

    // 3. Account Protection
    expect(find.text('Account Protection'), findsOneWidget);
    expect(find.text('Agent KYC Protection Active'), findsOneWidget);

    // 4. Protected Credentials & Locked items
    expect(find.text('Protected Account Credentials'), findsOneWidget);
    expect(find.textContaining('Institutional Audit Trail Protection'), findsOneWidget);
    expect(find.text('Locked'), findsWidgets);
    expect(find.text('Fixed System ID'), findsOneWidget);
    expect(find.text('Super Admin Managed'), findsOneWidget);

    // 5. Residential Address
    expect(find.text('Residential Address'), findsOneWidget);
    expect(find.text('Direct Edit'), findsOneWidget);
    expect(find.text('Save Residential Address'), findsOneWidget);

    // 6. Change Requests History
    expect(find.text('Change Requests History'), findsOneWidget);
    expect(find.text('CR20261118-0001'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Pending Review'), findsOneWidget);

    // 7. Update Password
    expect(find.text('Update Account Password'), findsOneWidget);
    expect(find.text('Secured'), findsOneWidget);
    expect(find.text('Current Password *'), findsOneWidget);
    expect(find.text('New Password *'), findsOneWidget);
    expect(find.text('Confirm New Password *'), findsOneWidget);
  });

  testWidgets('Opens Request Changes Modal BottomSheet when tapped', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    final Finder requestChangesBtn = find.text('Request Changes').first;
    await tester.tap(requestChangesBtn);
    await tester.pumpAndSettle();

    expect(find.text('Request Profile Edit'), findsOneWidget);
    expect(find.text('Fill only the fields you wish to update'), findsOneWidget);
    expect(find.text('Mark as Urgent Request'), findsOneWidget);
    expect(find.text('New Mobile Number'), findsOneWidget);
    expect(find.text('New Full Name'), findsOneWidget);
    expect(find.text('New Email Address'), findsOneWidget);
    expect(find.text('Submit Request'), findsOneWidget);
  });

  testWidgets('Hides Equity Share Card when agent.isPigmiOnly is true', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final AgentUser pigmiOnlyAgent = testAgent.copyWith(
      pigmiEnabled: true,
      isPigmiOnly: true,
    );

    await tester.pumpWidget(
      createWidgetUnderTest(agentOverride: pigmiOnlyAgent),
    );
    await tester.pumpAndSettle();

    expect(find.text('EQUITY SHARE CARD'), findsNothing);
    expect(find.text('My Shares'), findsNothing);
    expect(find.text('Buy Initial (Min 5)'), findsNothing);
    expect(find.text('Print Share Card'), findsNothing);
    expect(find.text('Approved Share Invoices'), findsNothing);
  });

  testWidgets('Exposes English / Malayalam / Dual language switcher', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    final Finder mlChip = find.widgetWithText(ChoiceChip, 'മലയാളം');
    await tester.ensureVisible(mlChip);
    await tester.tap(mlChip);
    await tester.pumpAndSettle();

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(ProfileScreen)),
    );
    expect(container.read(appLanguageProvider), AppLanguage.malayalam);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Dual'));
    await tester.pumpAndSettle();
    expect(container.read(appLanguageProvider), AppLanguage.dual);

    await tester.tap(find.widgetWithText(ChoiceChip, 'English'));
    await tester.pumpAndSettle();
    expect(container.read(appLanguageProvider), AppLanguage.english);
  });
}

class _MockAuthNotifier extends AsyncNotifier<AgentUser?> implements AuthNotifier {
  _MockAuthNotifier(this._user);
  final AgentUser? _user;

  @override
  Future<AgentUser?> build() async => _user;

  @override
  Future<void> login({required String identifier, required String password}) async {}

  @override
  Future<void> logout() async {}

  @override
  Future<void> refreshProfile() async {}

  @override
  void updateLocalUser(AgentUser user) {
    state = AsyncData<AgentUser?>(user);
  }

  @override
  void handleForcedStatusTrap({required AgentAccountStatus status, String? rejectionReason}) {}

  @override
  Future<void> forceLogout() async {}

  @override
  Future<String> sendForgotPasswordEmail(String email) async => '';
}
