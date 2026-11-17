import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';

void main() {
  testWidgets('Renders EmptyStateView with title, message, and action CTA',
      (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'No items found',
            message: 'Try adjusting your search criteria.',
            actionLabel: 'Reset Filters',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No items found'), findsOneWidget);
    expect(find.text('Try adjusting your search criteria.'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);
    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);

    await tester.tap(find.text('Reset Filters'));
    expect(tapped, isTrue);
  });

  testWidgets('Renders ErrorRetryView with error message and retry CTA',
      (WidgetTester tester) async {
    bool retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetryView(
            error: Exception('Network timeout'),
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('Renders ListPageSkeleton without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ListPageSkeleton(),
        ),
      ),
    );

    expect(find.byType(ListPageSkeleton), findsOneWidget);
    expect(find.byType(AppShimmer), findsWidgets);
  });

  testWidgets('Renders DashboardSkeleton without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardSkeleton(),
        ),
      ),
    );

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expect(find.byType(AppShimmer), findsWidgets);
  });

  testWidgets('Renders DetailPageSkeleton without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetailPageSkeleton(),
        ),
      ),
    );

    expect(find.byType(DetailPageSkeleton), findsOneWidget);
    expect(find.byType(AppShimmer), findsWidgets);
  });
}
