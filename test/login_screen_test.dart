import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/core/storage/secure_storage_service.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multicred_agent/features/auth/presentation/screens/login_screen.dart';
import 'package:multicred_agent/features/profile/presentation/screens/change_password_screen.dart';

class _FakeMockTokenStore extends AuthTokenStore {
  _FakeMockTokenStore() : super(SecureStorageService());

  @override
  bool get isMockToken => true;

  @override
  String? get token => 'mock-token-agent';
}

class _FakeLiveTokenStore extends AuthTokenStore {
  _FakeLiveTokenStore() : super(SecureStorageService());

  @override
  bool get isMockToken => false;

  @override
  String? get token => null;
}

class _MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
  });

  Widget createWidgetUnderTest({
    required Size size,
    AuthTokenStore? tokenStore,
    Dio? dio,
    Widget child = const LoginScreen(),
  }) {
    return ProviderScope(
      overrides: <Override>[
        authTokenStoreProvider.overrideWithValue(
          tokenStore ?? _FakeMockTokenStore(),
        ),
        if (dio != null) dioProvider.overrideWithValue(dio),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final mode = ref.watch(themeModeProvider);
          return MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: MediaQuery(
              data: MediaQueryData(size: size),
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  testWidgets('Renders Login Screen layout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(390, 844)));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(
      find.text('Welcome back! Please enter your agent credentials.'),
      findsOneWidget,
    );
    expect(find.text('Email / Agent ID'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login now'), findsOneWidget);
  });

  testWidgets('Opens Forgot Password dialog and sends reset link', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(390, 844)));
    await tester.pumpAndSettle();

    // Tap "Forgot password?"
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);

    // Enter email address
    await tester.enterText(
      find.byType(TextFormField).last,
      'testagent@pristineagro.com',
    );

    // Tap "Send Reset Link"
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.text('Reset Link Sent!'), findsOneWidget);

    // Tap "Back to Login"
    await tester.tap(find.text('Back to Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Reset Link Sent!'), findsNothing);
  });

  testWidgets('Forgot Password dialog validates empty and malformed email', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(390, 844)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    // Empty submit
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address'), findsOneWidget);

    // Malformed email submit
    await tester.enterText(find.byType(TextFormField).last, 'invalid-email@');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Reset Link Sent!'), findsNothing);
  });

  testWidgets('Forgot Password dialog calls live API endpoint and renders server confirmation or error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final _MockDio mockDio = _MockDio();
    when(
      () => mockDio.post<dynamic>(
        ApiEndpoints.forgotPassword,
        data: <String, String>{'email': 'agent@example.com'},
      ),
    ).thenAnswer(
      (_) async => Response<dynamic>(
        requestOptions: RequestOptions(path: ApiEndpoints.forgotPassword),
        statusCode: 200,
        data: <String, dynamic>{
          'success': true,
          'message': 'Password reset link mailed to agent@example.com.',
        },
      ),
    );

    await tester.pumpWidget(
      createWidgetUnderTest(
        size: const Size(390, 844),
        tokenStore: _FakeLiveTokenStore(),
        dio: mockDio,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).last,
      'agent@example.com',
    );
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Link Sent!'), findsOneWidget);
    expect(
      find.text('Password reset link mailed to agent@example.com.'),
      findsOneWidget,
    );
    verify(
      () => mockDio.post<dynamic>(
        ApiEndpoints.forgotPassword,
        data: <String, String>{'email': 'agent@example.com'},
      ),
    ).called(1);
  });

  test('AuthRemoteDataSourceImpl.sendForgotPasswordEmail rejects non-JSON HTML error payloads', () async {
    final _MockDio mockDio = _MockDio();
    when(
      () => mockDio.post<dynamic>(
        ApiEndpoints.forgotPassword,
        data: any(named: 'data'),
      ),
    ).thenAnswer(
      (_) async => Response<dynamic>(
        requestOptions: RequestOptions(path: ApiEndpoints.forgotPassword),
        statusCode: 200,
        data: '<html>404 Not Found</html>',
      ),
    );

    final AuthRemoteDataSourceImpl ds = AuthRemoteDataSourceImpl(mockDio);
    await expectLater(
      ds.sendForgotPasswordEmail('agent@example.com'),
      throwsA(isA<ServerException>()),
    );
  });

  testWidgets('ChangePasswordScreen exposes Forgot password option and opens dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      createWidgetUnderTest(
        size: const Size(390, 844),
        child: const ChangePasswordScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Forgot password? Send reset link to mail'),
      findsOneWidget,
    );
    await tester.tap(find.text('Forgot password? Send reset link to mail'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
  });
}
