import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/core/router/app_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/lookups/data/models/agent_rank_model.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/data/repositories/pigmi_repository.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_amount_collection_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/deposit_collect_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_collect_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_collection_detail_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_customer_form_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/pigmi_dashboard_screen.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';

class _MockDio extends Mock implements Dio {}

class _FakeLiveTokenStore extends AuthTokenStore {
  _FakeLiveTokenStore() : super(SecureStorageService());

  @override
  bool get isMockToken => false;

  @override
  bool get hasToken => true;

  @override
  String? get token => 'live-token-test';
}

class _FakeAuthNotifier extends AsyncNotifier<AgentUser?>
    implements AuthNotifier {
  _FakeAuthNotifier(this._user);

  final AgentUser? _user;

  @override
  Future<AgentUser?> build() async => _user;

  @override
  Future<void> login({
    required String identifier,
    required String password,
  }) async {}

  @override
  Future<void> logout() async {}

  @override
  Future<void> refreshProfile() async {}

  @override
  void updateLocalUser(AgentUser user) {
    state = AsyncData<AgentUser?>(user);
  }

  @override
  void handleForcedStatusTrap({
    required AgentAccountStatus status,
    String? rejectionReason,
  }) {}

  @override
  Future<void> forceLogout() async {}

  @override
  Future<String> sendForgotPasswordEmail(String email) async => '';
}

class _FakeNotificationsNotifier extends AsyncNotifier<NotificationPageResult>
    implements NotificationsNotifier {
  @override
  Future<NotificationPageResult> build() async => const NotificationPageResult(
        unreadCount: 0,
        notifications: <AgentNotificationModel>[],
        meta: PaginationMeta(),
      );

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> markAllAsRead() async {}

  @override
  Future<void> markAsRead(int id) async {}

  @override
  Future<void> refresh() async {}
}

class _RecordedSubmitCall {
  const _RecordedSubmitCall({
    required this.depositId,
    required this.idempotencyKey,
    required this.utrNumber,
  });

  final int depositId;
  final String? idempotencyKey;
  final String? utrNumber;
}

class _RecordingPigmiRepository extends PigmiRepository {
  _RecordingPigmiRepository({
    required super.dio,
    required super.ref,
    this.deposits = const <DepositAccountSummaryModel>[],
    this.customersPage,
    this.dashboardModel,
  });

  final List<DepositAccountSummaryModel> deposits;
  final PigmiCustomersPageModel? customersPage;
  final PigmiDashboardModel? dashboardModel;

  final List<_RecordedSubmitCall> recordedDepositSubmits =
      <_RecordedSubmitCall>[];
  bool failNextDepositSubmitWithTimeout = false;
  bool failNextPigmiSubmitWithTimeout = false;
  String? lastCreatedCustomerIdType;
  String? lastCreatedCustomerIdNumber;
  String? lastCreatedCustomerDob;

  @override
  Future<PigmiDashboardModel> fetchDashboard() async {
    return dashboardModel ??
        const PigmiDashboardModel(
          pigmiEnabled: true,
          limits: PigmiLimitsModel(isPigmiEnabled: true),
          bankQr: PigmiBankQrModel(),
        );
  }

  @override
  Future<List<AuthorizedSchemeModel>> fetchAuthorizedSchemes() async =>
      const <AuthorizedSchemeModel>[];

  @override
  Future<List<DepositAccountSummaryModel>> fetchAuthorizedDeposits({
    int? schemeId,
    String? search,
    String? dueStatus,
  }) async =>
      deposits;

  @override
  Future<DepositDetailModel> fetchDepositDetail(int depositId) async {
    final DepositAccountSummaryModel summary = deposits.firstWhere(
      (DepositAccountSummaryModel d) => d.depositId == depositId,
      orElse: () => _sampleDeposit(depositId: depositId),
    );
    return DepositDetailModel(summary: summary);
  }

  @override
  Future<PigmiBankQrModel> fetchBankQr({double? amount, String? note}) async =>
      const PigmiBankQrModel();

  @override
  Future<DepositCollectionSubmissionModel> submitDepositCollection({
    required int depositId,
    required double amount,
    required String paymentMethod,
    String? utrNumber,
    String collectionMode = 'CURRENT',
    int installmentCount = 1,
    String? remarks,
    String? idempotencyKey,
    XFile? screenshot,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) async {
    recordedDepositSubmits.add(
      _RecordedSubmitCall(
        depositId: depositId,
        idempotencyKey: idempotencyKey,
        utrNumber: utrNumber,
      ),
    );
    if (failNextDepositSubmitWithTimeout) {
      failNextDepositSubmitWithTimeout = false;
      throw ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/pigmi/deposits/$depositId'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
    }
    return DepositCollectionSubmissionModel(
      id: 901,
      collectionNumber: 'DEP-COL-901',
      depositId: depositId,
      depositNumber: 'DEP-001',
      schemeName: 'Monthly RD',
      customerName: 'QA Deposit Cust',
      amount: amount,
      paymentMethod: paymentMethod,
      utrNumber: utrNumber ?? '',
      status: PigmiCollectionStatus.pending,
    );
  }

  @override
  Future<PigmiCustomersPageModel> fetchCustomers({
    String? search,
    String? filter,
  }) async {
    return customersPage ??
        const PigmiCustomersPageModel(
          customers: <PigmiCustomerModel>[],
          limits: PigmiLimitsModel(isPigmiEnabled: true),
        );
  }

  @override
  Future<PigmiCollectionModel> submitCollection({
    required int pigmiCustomerAccountId,
    required int customerId,
    required double amount,
    String? utrNumber,
    String? paymentMethod,
    bool allowAdvance = false,
    String? customerEmail,
    bool sendEmail = true,
    String? remarks,
    String? idempotencyKey,
    XFile? screenshot,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) async {
    if (failNextPigmiSubmitWithTimeout) {
      failNextPigmiSubmitWithTimeout = false;
      throw ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/pigmi/collections'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
    }
    return PigmiCollectionModel(
      id: 701,
      collectionNumber: 'PIG-COL-701',
      pigmiCustomerAccountId: pigmiCustomerAccountId,
      pigmiAccountNumber: 'PIG-001',
      customerId: customerId,
      customerName: 'QA Deposit Cust',
      customerNumber: 'CUST-001',
      customerMobile: '9876543210',
      amount: amount,
      utrNumber: utrNumber ?? '',
      paymentMethod: paymentMethod ?? 'UPI',
      status: PigmiCollectionStatus.pending,
    );
  }

  @override
  Future<PigmiCollectionModel> fetchCollectionDetail(int id) async {
    return PigmiCollectionModel(
          id: id,
          collectionNumber: 'PIG-COL-$id',
          pigmiCustomerAccountId: 1,
          pigmiAccountNumber: 'PIG-001',
          customerId: 10,
          customerName: 'QA Deposit Cust',
          customerNumber: 'CUST-010',
          customerMobile: '9876543210',
          amount: 500,
          utrNumber: 'UPI123456',
          status: PigmiCollectionStatus.rejected,
          rejectionReason: 'Duplicate UTR',
        );
  }

  @override
  Future<PigmiCustomerModel> createCustomer({
    required String name,
    required String mobile,
    double? dailyExpectedAmount,
    double? targetAmount,
    String? email,
    String? address,
    String? pinCode,
    String? notes,
    String? dob,
    int? age,
    String? idType,
    String? idNumber,
  }) async {
    lastCreatedCustomerDob = dob;
    lastCreatedCustomerIdType = idType;
    lastCreatedCustomerIdNumber = idNumber;
    return PigmiCustomerModel(
      pigmiCustomerAccountId: 55,
      pigmiAccountNumber: 'PIG-2026-055',
      customerId: 550,
      customerNumber: 'CUST-2026-055',
      name: name,
      mobile: mobile,
      dailyExpectedAmount: dailyExpectedAmount,
      targetAmount: targetAmount ?? 0,
    );
  }
}

DepositAccountSummaryModel _sampleDeposit({
  int depositId = 101,
  String customerName = 'QA Deposit Cust',
  double installmentAmount = 5000,
  double nextDueAmount = 5000,
  double outstandingBalance = 20000,
  bool allowsCollection = true,
}) {
  return DepositAccountSummaryModel(
    depositId: depositId,
    depositNumber: 'DEP-$depositId',
    status: 'ACTIVE',
    customerId: 10,
    customerName: customerName,
    customerNumber: 'CUST-010',
    customerMobile: '9876543210',
    schemeId: 1,
    schemeName: 'Monthly RD',
    schemeType: 'RD',
    frequency: 'MONTHLY',
    depositAmount: 60000,
    installmentAmount: installmentAmount,
    nextDueAmount: nextDueAmount,
    outstandingBalance: outstandingBalance,
    allowsCollection: allowsCollection,
  );
}

AgentUser _sampleAgent({bool isPigmiOnly = false, bool pigmiEnabled = true}) {
  return AgentUser(
    id: 4,
    agentId: 'PAG11262',
    memberCode: 'MEM-004',
    name: 'Test Agent',
    email: 'agent@multicred.internal',
    phone: '9876543210',
    status: AgentAccountStatus.active,
    joiningDate: DateTime(2026, 11, 18),
    rank: const AgentRankSummary(id: 1, name: 'Advisor', code: 'ADV', level: 1),
    branch: const BranchSummary(id: 1, name: 'HQ Branch', code: 'HQ01'),
    pigmiEnabled: pigmiEnabled,
    isPigmiOnly: isPigmiOnly,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
  });

  group('Timeout Error Mapping & Deterministic UTR', () {
    test('ApiErrorMapper distinguishes timeouts from offline connection errors', () {
      final AppException receiveTimeout = ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/pigmi/collections'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      final AppException connectionTimeout = ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/pigmi/collections'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      final AppException offline = ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/pigmi/collections'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        receiveTimeout.userFriendlyMessage,
        'Request timed out — please check collection history before retrying.',
      );
      expect(
        connectionTimeout.userFriendlyMessage,
        'Request timed out — please check collection history before retrying.',
      );
      expect(
        offline.userFriendlyMessage,
        contains('No internet connection'),
      );
    });

    test(
      'PigmiRepository.submitCollection produces identical fallback UTR across retries with same idempotencyKey',
      () async {
        final _MockDio mockDio = _MockDio();
        final List<Map<String, dynamic>> sentPayloads = <Map<String, dynamic>>[];

        when(
          () => mockDio.post<dynamic>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((Invocation inv) async {
          sentPayloads.add(
            Map<String, dynamic>.from(
              inv.namedArguments[#data] as Map<dynamic, dynamic>,
            ),
          );
          if (sentPayloads.length == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: '/pigmi/collections'),
              type: DioExceptionType.receiveTimeout,
            );
          }
          return Response<dynamic>(
            requestOptions: RequestOptions(path: '/pigmi/collections'),
            statusCode: 201,
            data: <String, dynamic>{
              'data': <String, dynamic>{
                'id': 1,
                'collection_number': 'COL-1',
                'pigmi_customer_account_id': 10,
                'pigmi_account_number': 'PIG-10',
                'customer_id': 20,
                'customer_name': 'QA Deposit Cust',
                'customer_number': 'CUST-20',
                'customer_mobile': '9999999999',
                'amount': 500,
                'utr_number': sentPayloads.last['utr_number'],
                'status': 'PENDING',
              },
            },
          );
        });

        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
            dioProvider.overrideWithValue(mockDio),
          ],
        );
        addTearDown(container.dispose);

        final PigmiRepository repo = container.read(pigmiRepositoryProvider);

        await expectLater(
          repo.submitCollection(
            pigmiCustomerAccountId: 10,
            customerId: 20,
            amount: 500,
            paymentMethod: 'UPI',
            idempotencyKey: 'flutter-pigmi-1765880000123456',
          ),
          throwsA(isA<NetworkException>()),
        );

        await repo.submitCollection(
          pigmiCustomerAccountId: 10,
          customerId: 20,
          amount: 500,
          paymentMethod: 'UPI',
          idempotencyKey: 'flutter-pigmi-1765880000123456',
        );

        expect(sentPayloads.length, 2);
        expect(sentPayloads[0]['idempotency_key'], sentPayloads[1]['idempotency_key']);
        expect(sentPayloads[0]['utr_number'], sentPayloads[1]['utr_number']);
      },
    );
  });

  group('Deposit Retry Idempotency Stability', () {
    testWidgets(
      'DepositAmountCollectionScreen reuses idempotencyKey and fallback UTR on timeout retry and rotates when account changes',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final DepositAccountSummaryModel dep1 = _sampleDeposit(depositId: 101);
        final DepositAccountSummaryModel dep2 = _sampleDeposit(
          depositId: 202,
          customerName: 'Second Customer',
        );

        late _RecordingPigmiRepository repo;

        final GoRouter router = GoRouter(
          initialLocation: '/collect',
          routes: <RouteBase>[
            GoRoute(
              path: '/collect',
              builder: (_, __) => DepositAmountCollectionScreen(
                initialDepositId: 101,
                initialAccount: dep1,
              ),
            ),
            GoRoute(
              path: '/pigmi/deposit-collections/:collectionId',
              builder: (_, __) => const Scaffold(body: Text('Detail')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _RecordingPigmiRepository(
                  dio: _MockDio(),
                  ref: ref,
                  deposits: <DepositAccountSummaryModel>[dep1, dep2],
                )..failNextDepositSubmitWithTimeout = true;
                return repo;
              }),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder utrField = find.byKey(const Key('upi_utr_field'));
        await tester.dragUntilVisible(
          utrField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(utrField, '405192837465');
        await tester.pumpAndSettle();

        final Finder submitBtn = find.text('Submit Deposit Collection');
        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(submitBtn),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Request timed out'),
          findsWidgets,
        );
        expect(find.textContaining('AppException.network'), findsNothing);
        expect(repo.recordedDepositSubmits.length, 1);

        // Retry tap after timeout (hide SnackBar first so it doesn't intercept tap)
        repo.failNextDepositSubmitWithTimeout = true;
        ScaffoldMessenger.of(
          tester.element(submitBtn),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.recordedDepositSubmits.length, 2);
        expect(
          repo.recordedDepositSubmits[1].idempotencyKey,
          repo.recordedDepositSubmits[0].idempotencyKey,
        );
        expect(
          repo.recordedDepositSubmits[1].utrNumber,
          repo.recordedDepositSubmits[0].utrNumber,
        );

        // Change account via picker -> idempotencyKey must rotate
        await tester.dragUntilVisible(
          find.text('Select Customer & Deposit'),
          find.byType(ListView).first,
          const Offset(0, 300),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(dep1.customerName).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Second Customer').last);
        await tester.pumpAndSettle();

        await tester.dragUntilVisible(
          utrField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(utrField, '405192837466');
        await tester.pumpAndSettle();

        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(submitBtn),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.recordedDepositSubmits.length, 3);
        expect(
          repo.recordedDepositSubmits[2].idempotencyKey,
          isNot(repo.recordedDepositSubmits[1].idempotencyKey),
        );
      },
    );

    testWidgets(
      'DepositCollectScreen reuses idempotencyKey and fallback UTR on timeout retry',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final DepositAccountSummaryModel dep1 = _sampleDeposit(depositId: 303);
        late _RecordingPigmiRepository repo;

        final GoRouter router = GoRouter(
          initialLocation: '/dep-collect',
          routes: <RouteBase>[
            GoRoute(
              path: '/dep-collect',
              builder: (_, __) => DepositCollectScreen(
                depositId: 303,
                initialAccount: dep1,
              ),
            ),
            GoRoute(
              path: '/pigmi/deposit-collections/:collectionId',
              builder: (_, __) => const Scaffold(body: Text('Done')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _RecordingPigmiRepository(
                  dio: _MockDio(),
                  ref: ref,
                  deposits: <DepositAccountSummaryModel>[dep1],
                )..failNextDepositSubmitWithTimeout = true;
                return repo;
              }),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final Finder utrField = find.byKey(const Key('upi_utr_field'));
        await tester.dragUntilVisible(
          utrField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(utrField, '405192837467');
        await tester.pumpAndSettle();

        final Finder submitBtn = find.text('Submit Collection');
        await tester.dragUntilVisible(
          submitBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(submitBtn),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.textContaining('Request timed out'), findsOneWidget);
        expect(find.textContaining('AppException.network'), findsNothing);

        ScaffoldMessenger.of(
          tester.element(submitBtn),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(repo.recordedDepositSubmits.length, 2);
        expect(
          repo.recordedDepositSubmits[1].idempotencyKey,
          repo.recordedDepositSubmits[0].idempotencyKey,
        );
        expect(
          repo.recordedDepositSubmits[1].utrNumber,
          repo.recordedDepositSubmits[0].utrNumber,
        );
      },
    );
  });

  group('Router isPigmiOnly Blocked Route Redirect', () {
    testWidgets(
      'Pushing /shares from /profile as isPigmiOnly redirects to /dashboard without Navigator duplicate key crash',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final AgentUser pigmiAgent = _sampleAgent(isPigmiOnly: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              authNotifierProvider.overrideWith(
                () => _FakeAuthNotifier(pigmiAgent),
              ),
              notificationsNotifierProvider.overrideWith(
                () => _FakeNotificationsNotifier(),
              ),
              profileChangeRequestsProvider.overrideWith(
                (_) async => <AgentProfileChangeRequest>[],
              ),
              pigmiRepositoryProvider.overrideWith(
                (Ref ref) => _RecordingPigmiRepository(dio: _MockDio(), ref: ref),
              ),
            ],
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) {
                final GoRouter router = ref.watch(routerProvider);
                return MaterialApp.router(
                  theme: AppTheme.light,
                  routerConfig: router,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final BuildContext rootCtx = tester.element(find.byType(Navigator).first);
        final GoRouter router = ProviderScope.containerOf(rootCtx).read(routerProvider);

        router.push(RouteNames.profile);
        await tester.pumpAndSettle();
        expect(find.text('Profile Settings'), findsOneWidget);

        router.push(RouteNames.shares);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          RouteNames.dashboard,
        );
        expect(find.byType(PigmiDashboardScreen), findsOneWidget);
      },
    );
  });

  group('UI Feedback, Limits, Rejected Detail, Paid Cards & Optional KYC', () {
    testWidgets(
      'PigmiCollectScreen shows live limits, error SnackBar, and omits invoice sent on PENDING',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const PigmiCustomerModel customer = PigmiCustomerModel(
          pigmiCustomerAccountId: 11,
          pigmiAccountNumber: 'PIG-011',
          customerId: 110,
          customerNumber: 'CUST-110',
          name: 'QA Deposit Cust',
          mobile: '9876543210',
          dailyExpectedAmount: 500,
          targetAmount: 10000,
          availableCollectableBalance: 5000,
        );
        const PigmiLimitsModel liveLimits = PigmiLimitsModel(
          isPigmiEnabled: true,
          perTransactionLimit: 5000,
          dailyCollectionLimit: 50000,
          remainingDailyAmount: 42000,
        );

        late _RecordingPigmiRepository repo;
        final GoRouter router = GoRouter(
          initialLocation: '/pigmi-collect',
          routes: <RouteBase>[
            GoRoute(
              path: '/pigmi-collect',
              builder: (_, __) => const PigmiCollectScreen(initialAccountId: 11),
            ),
            GoRoute(
              path: '/pigmi/collections/:collectionId',
              builder: (_, __) => const Scaffold(body: Text('Collection Detail')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _RecordingPigmiRepository(
                  dio: _MockDio(),
                  ref: ref,
                  customersPage: const PigmiCustomersPageModel(
                    customers: <PigmiCustomerModel>[customer],
                    limits: liveLimits,
                  ),
                  dashboardModel: const PigmiDashboardModel(
                    pigmiEnabled: true,
                    limits: liveLimits,
                    bankQr: PigmiBankQrModel(),
                  ),
                )..failNextPigmiSubmitWithTimeout = true;
                return repo;
              }),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No Daily Limit'), findsNothing);
        expect(find.text('Uncapped'), findsNothing);
        expect(find.textContaining('₹42,000'), findsWidgets);
        expect(find.textContaining('₹5,000'), findsWidgets);

        // Trigger timeout error while scrolled down -> shows SnackBar & scrolls up
        final Finder emailField = find.widgetWithText(
          TextFormField,
          'Customer email for invoice (optional)',
        );
        await tester.dragUntilVisible(
          emailField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(emailField, 'qa@example.com');

        final Finder utrField = find.byKey(const Key('upi_utr_field'));
        await tester.dragUntilVisible(
          utrField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(utrField, '405192837468');
        await tester.pumpAndSettle();

        final Finder cta = find.text('Record UPI from QA Deposit Cust');
        await tester.dragUntilVisible(
          cta,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        expect(cta, findsOneWidget);
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Request timed out'), findsWidgets);

        // Retry and succeed with PENDING status -> must NOT claim invoice sent
        await tester.dragUntilVisible(
          cta,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(cta),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.tap(cta);
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Recorded ₹500 from QA Deposit Cust (PIG-COL-701)'),
          findsOneWidget,
        );
        expect(find.textContaining('invoice sent'), findsNothing);
      },
    );

    testWidgets(
      'PigmiCollectionDetailScreen hides Email invoice on REJECTED and uses full customer name',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith(
                (Ref ref) => _RecordingPigmiRepository(dio: _MockDio(), ref: ref),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const PigmiCollectionDetailScreen(collectionId: 44),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Collected from QA Deposit Cust'), findsOneWidget);
        expect(find.text('Email invoice to customer'), findsNothing);
      },
    );

    testWidgets(
      'DepositAmountCollectionScreen displays ₹0.00 and PAID when outstandingBalance <= 0',
      (WidgetTester tester) async {
        final DepositAccountSummaryModel paidDeposit = _sampleDeposit(
          depositId: 505,
          customerName: 'Paid Deposit Cust',
          installmentAmount: 100000,
          nextDueAmount: 0,
          outstandingBalance: 0,
          allowsCollection: false,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith(
                (Ref ref) => _RecordingPigmiRepository(
                  dio: _MockDio(),
                  ref: ref,
                  deposits: <DepositAccountSummaryModel>[paidDeposit],
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const DepositAmountCollectionScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Paid Deposit Cust'), findsOneWidget);
        expect(find.text('₹0.00'), findsOneWidget);
        expect(find.text('PAID'), findsOneWidget);
        expect(find.text('₹1,00,000.00'), findsNothing);
      },
    );

    testWidgets(
      'PigmiDashboardScreen syncs Waiting count with caught up card for reassigned collected-today customer',
      (WidgetTester tester) async {
        const PigmiCustomerModel collectedEarlierByOtherAgent =
            PigmiCustomerModel(
          pigmiCustomerAccountId: 88,
          pigmiAccountNumber: 'PIG-088',
          customerId: 880,
          customerNumber: 'CUST-880',
          name: 'Reassigned Customer',
          mobile: '9876543210',
          targetAmount: 10000,
          availableCollectableBalance: 9000,
          collectedToday: true,
          missedToday: false,
        );

        // Simulate stale dashboard KPI saying 1 missedToday even though customer is collectedToday
        const PigmiDashboardModel staleDash = PigmiDashboardModel(
          pigmiEnabled: true,
          assignedCustomersCount: 1,
          collectedTodayCount: 0,
          missedTodayCount: 1,
          limits: PigmiLimitsModel(isPigmiEnabled: true),
          bankQr: PigmiBankQrModel(),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              authNotifierProvider.overrideWith(
                () => _FakeAuthNotifier(_sampleAgent(isPigmiOnly: true)),
              ),
              notificationsNotifierProvider.overrideWith(
                () => _FakeNotificationsNotifier(),
              ),
              pigmiRepositoryProvider.overrideWith(
                (Ref ref) => _RecordingPigmiRepository(
                  dio: _MockDio(),
                  ref: ref,
                  dashboardModel: staleDash,
                  customersPage: const PigmiCustomersPageModel(
                    customers: <PigmiCustomerModel>[collectedEarlierByOtherAgent],
                    limits: PigmiLimitsModel(isPigmiEnabled: true),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const PigmiDashboardScreen(isRootHome: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("You're all caught up"), findsOneWidget);
        expect(find.textContaining('waiting today'), findsNothing);
      },
    );

    testWidgets(
      'PigmiCustomerFormScreen treats DOB, ID card type, and Aadhaar number as optional',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        late _RecordingPigmiRepository repo;
        final GoRouter router = GoRouter(
          initialLocation: '/new-customer',
          routes: <RouteBase>[
            GoRoute(
              path: '/new-customer',
              builder: (_, __) => const PigmiCustomerFormScreen(),
            ),
            GoRoute(
              path: '/pigmi',
              builder: (_, __) => const Scaffold(body: Text('Pigmi Hub')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              authTokenStoreProvider.overrideWithValue(_FakeLiveTokenStore()),
              pigmiRepositoryProvider.overrideWith((Ref ref) {
                repo = _RecordingPigmiRepository(dio: _MockDio(), ref: ref);
                return repo;
              }),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Date of birth *'), findsNothing);
        expect(find.text('ID card type *'), findsNothing);
        expect(find.text('Aadhaar number *'), findsNothing);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Full name *'),
          'Kiran Kumar',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Phone number *'),
          '9876543210',
        );
        final Finder addressField =
            find.widgetWithText(TextFormField, 'Address or village *');
        await tester.dragUntilVisible(
          addressField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(addressField, 'MG Road Kochi');

        final Finder pinField =
            find.widgetWithText(TextFormField, 'PIN code *');
        await tester.dragUntilVisible(
          pinField,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.enterText(pinField, '682011');

        final Finder saveBtn = find.text('Just save customer for now');
        await tester.dragUntilVisible(
          saveBtn,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(repo.lastCreatedCustomerDob, isNull);
        expect(repo.lastCreatedCustomerIdType, isNull);
        expect(repo.lastCreatedCustomerIdNumber, isNull);
        expect(find.text('Pigmi Hub'), findsOneWidget);
      },
    );
  });

  group('P0 Blockers & P1 Regression Tests', () {
    test('BUG-0016: Completed monthly deposit disables further collection', () {
      final DepositAccountSummaryModel completedDeposit =
          DepositAccountSummaryModel.fromJson(<String, dynamic>{
        'deposit_id': 9001,
        'deposit_number': 'DEP-9001',
        'status': 'ACTIVE',
        'customer': <String, dynamic>{'id': 1, 'name': 'Done Cust'},
        'scheme': <String, dynamic>{'id': 1, 'name': 'RD'},
        'frequency': 'MONTHLY',
        'deposit_amount': 12000.0,
        'installment_amount': 1000.0,
        'next_due_amount': 0.0,
        'is_due_today': false,
        'overdue_amount': 0.0,
        'outstanding_balance': 11000.0,
        'allows_collection': true,
      });

      expect(completedDeposit.allowsCollection, false);
    });

    test('BUG-0015: Overdue unpaid installments appear as isDueToday', () {
      final DepositAccountSummaryModel overdueDeposit =
          DepositAccountSummaryModel.fromJson(<String, dynamic>{
        'deposit_id': 9002,
        'deposit_number': 'DEP-9002',
        'status': 'ACTIVE',
        'customer': <String, dynamic>{'id': 2, 'name': 'Overdue Cust'},
        'scheme': <String, dynamic>{'id': 1, 'name': 'RD'},
        'frequency': 'MONTHLY',
        'deposit_amount': 12000.0,
        'installment_amount': 1000.0,
        'next_due_amount': 2000.0,
        'is_due_today': false,
        'overdue_amount': 2000.0,
        'overdue_installments_count': 2,
        'outstanding_balance': 10000.0,
        'allows_collection': true,
      });

      expect(overdueDeposit.isDueToday, true);
    });

    test('BUG-0006: Multiple collections for same customer on same day throw error', () {
      final MockAgentDatabase db = MockAgentDatabase.instance;
      db.sessionAgent = _sampleAgent();

      final PigmiCustomerModel cust = db.createPigmiCustomer(
        name: 'Single Day Cust',
        mobile: '9876543210',
        dailyExpectedAmount: 100,
      );

      db.submitPigmiCollection(
        pigmiCustomerAccountId: cust.pigmiCustomerAccountId,
        customerId: cust.customerId,
        amount: 100,
        utrNumber: 'CSH-1001',
        paymentMethod: 'CASH',
      );

      expect(
        () => db.submitPigmiCollection(
          pigmiCustomerAccountId: cust.pigmiCustomerAccountId,
          customerId: cust.customerId,
          amount: 100,
          utrNumber: 'CSH-1002',
          paymentMethod: 'CASH',
        ),
        throwsA(isA<AppException>()),
      );
    });

    test('BUG-0005 & BUG-0018: Ledger balance after partial payment retains currency format and accurate calculation', () {
      final MockAgentDatabase db = MockAgentDatabase.instance;
      db.sessionAgent = _sampleAgent();

      final PigmiCustomerModel cust = db.createPigmiCustomer(
        name: 'Partial Pay Cust',
        mobile: '9998887776',
        dailyExpectedAmount: 200,
        targetAmount: 10000,
      );

      final PigmiCollectionModel col = db.submitPigmiCollection(
        pigmiCustomerAccountId: cust.pigmiCustomerAccountId,
        customerId: cust.customerId,
        amount: 2000,
        utrNumber: 'CSH-998877',
        paymentMethod: 'CASH',
      );

      expect(col.ledgerBeforeBalance, 10000.0);
      expect(col.ledgerAfterBalance, 8000.0);

      final PigmiReceiptModel receipt = db.pigmiReceipt(col.id);
      expect(receipt.ledgerAfterBalance, 8000.0);
    });
  });
}
