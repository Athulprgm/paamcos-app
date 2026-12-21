import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/core/router/agent_scaffold_with_navbar.dart';
import 'package:multicred_agent/core/theme/app_theme.dart';

void main() {
  const List<AgentNavItem> standardItems = <AgentNavItem>[
    AgentNavItem(
      label: 'Home',
      icon: Icons.grid_view_rounded,
      activeIcon: Icons.grid_view_rounded,
    ),
    AgentNavItem(
      label: 'Leads',
      icon: Icons.bar_chart_rounded,
      activeIcon: Icons.bar_chart_rounded,
    ),
    AgentNavItem(
      label: 'Team',
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    AgentNavItem(
      label: 'Commissions',
      icon: Icons.credit_card_outlined,
      activeIcon: Icons.credit_card_rounded,
    ),
    AgentNavItem(
      label: 'Career',
      icon: Icons.wine_bar_outlined,
      activeIcon: Icons.wine_bar_rounded,
    ),
    AgentNavItem(
      label: 'Support',
      icon: Icons.support_agent_outlined,
      activeIcon: Icons.support_agent_rounded,
    ),
  ];

  const List<AgentNavItem> pigmiItems = <AgentNavItem>[
    AgentNavItem(
      label: 'Pigmi',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    AgentNavItem(
      label: 'Add Customer',
      icon: Icons.person_add_alt_1_outlined,
      activeIcon: Icons.person_add_alt_1_rounded,
    ),
    AgentNavItem(
      label: 'Collect',
      icon: Icons.qr_code_2_outlined,
      activeIcon: Icons.qr_code_2_rounded,
      isQr: true,
    ),
    AgentNavItem(
      label: 'History',
      icon: Icons.history_rounded,
      activeIcon: Icons.history_rounded,
    ),
    AgentNavItem(
      label: 'Support',
      icon: Icons.support_agent_outlined,
      activeIcon: Icons.support_agent_rounded,
    ),
  ];

  testWidgets(
    'Standard 6-tab PremiumFloatingNavBar switches tabs without overflow on 360px width',
    (WidgetTester tester) async {
      int selectedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328, // 360px screen minus 32px horizontal margin
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return PremiumFloatingNavBar(
                      currentIndex: selectedIndex,
                      items: standardItems,
                      onTap: (int i) => setState(() => selectedIndex = i),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Commissions'), findsNothing);

      // Tap Commissions tab (index 3)
      await tester.tap(find.byTooltip('Commissions'));
      await tester.pumpAndSettle();

      expect(selectedIndex, 3);
      expect(find.text('Commissions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pigmi center-QR PremiumFloatingNavBar renders notched dock and triggers QR orb',
    (WidgetTester tester) async {
      int selectedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return PremiumFloatingNavBar(
                      currentIndex: selectedIndex,
                      items: pigmiItems,
                      onTap: (int i) => setState(() => selectedIndex = i),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pigmi'), findsOneWidget);

      // Tap center QR Collect orb (index 2)
      await tester.tap(find.byTooltip('Collect'));
      await tester.pumpAndSettle();
      expect(selectedIndex, 2);

      // Tap Add Customer tab (index 1) to verify long label shrinks cleanly
      await tester.tap(find.byTooltip('Add Customer'));
      await tester.pumpAndSettle();
      expect(selectedIndex, 1);
      expect(find.text('Add Customer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pigmi center-QR Support tab renders full label without truncation at 360px and 1.3x text scale',
    (WidgetTester tester) async {
      int selectedIndex = 4;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: child!,
            );
          },
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return PremiumFloatingNavBar(
                      currentIndex: selectedIndex,
                      items: pigmiItems,
                      onTap: (int i) => setState(() => selectedIndex = i),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder supportTextFinder = find.text('Support');
      expect(supportTextFinder, findsOneWidget);
      final Text supportText = tester.widget<Text>(supportTextFinder);
      expect(supportText.overflow, isNot(TextOverflow.ellipsis));
      expect(tester.takeException(), isNull);
    },
  );
}
