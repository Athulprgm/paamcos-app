// Smoke test: the app builds and renders its session bootstrap splash
// (no agent session exists inside the test environment).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:multicred_agent/app.dart';

void main() {
  testWidgets('app renders the session bootstrap view',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MulticredAgentApp()),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.textContaining('Restoring your session'), findsOneWidget);
  });
}
