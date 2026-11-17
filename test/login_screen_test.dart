import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/features/auth/presentation/screens/login_screen.dart';

void main() {
  Widget createWidgetUnderTest({required Size size}) {
    return ProviderScope(
      child: Consumer(
        builder: (context, ref, _) {
          final mode = ref.watch(themeModeProvider);
          return MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: MediaQuery(
              data: MediaQueryData(size: size),
              child: const SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: LoginScreen(),
              ),
            ),
          );
        },
      ),
    );
  }

  testWidgets('Renders Mobile layout when width < 640px', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(390, 844)));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Welcome Back! Please enter your agent credentials.'), findsOneWidget);
    expect(find.text('Email / Agent ID'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Remember Me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login Now'), findsOneWidget);
    expect(find.text('Pristine Agro'), findsOneWidget);
  });

  testWidgets('Renders Tablet layout when 640px <= width < 1024px', (tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(768, 1024)));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Login Now'), findsOneWidget);
  });

  testWidgets('Renders Desktop split-screen layout when width >= 1024px', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createWidgetUnderTest(size: const Size(1280, 800)));
    await tester.pumpAndSettle();

    expect(
      find.text('Log in to stay on top of your deposits and commissions'),
      findsOneWidget,
    );
    expect(find.text('Real-Time Commissions'), findsOneWidget);
    expect(find.text('Digital Onboarding'), findsOneWidget);
    expect(find.text('PRISTINE AGRO'), findsOneWidget);
    expect(find.text('Login Now'), findsOneWidget);
  });
}
