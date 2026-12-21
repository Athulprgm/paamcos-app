import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/app.dart';
import 'package:multicred_agent/features/auth/presentation/screens/get_started_screen.dart';
import 'package:multicred_agent/features/auth/presentation/screens/login_screen.dart';
import 'package:multicred_agent/features/auth/providers/get_started_provider.dart';

void main() {
  testWidgets('Agents can switch themes and tap Get Started on a phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MulticredAgentApp()));
    await tester.pumpAndSettle();

    expect(find.text('Pristine Agro & Allied'), findsOneWidget);
    expect(find.text('Get Started').hitTestable(), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    final welcome = tester.element(find.byType(GetStartedScreen));
    expect(Theme.of(welcome).brightness, Brightness.dark);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('GetStartedNotifier updates state on markCompleted', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(getStartedNotifierProvider.notifier);
    await notifier.markCompleted();

    final state = container.read(getStartedNotifierProvider);
    expect(state.value, isTrue);
  });
}
