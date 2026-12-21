import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/presentation/screens/career_screen.dart';
import 'package:multicred_agent/features/career/presentation/screens/promotion_history_screen.dart';
import 'package:multicred_agent/features/career/presentation/screens/promotion_statement_screen.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

PromotionProgressModel _sampleProgress() {
  return PromotionProgressModel.fromJson(<String, dynamic>{
    'agent_id': 77,
    'period_key': 'ALL',
    'rule_version': 2,
    'current_rank': <String, dynamic>{
      'id': 7,
      'name': 'Facilitator',
      'code': 'FACILITATOR',
      'level': 1,
    },
    'next_rank': <String, dynamic>{
      'id': 8,
      'name': 'Field Officer',
      'code': 'FIELD_OFFICER',
      'level': 2,
    },
    'required_target_amount': 500000.0,
    'total_actual_deposit_amount': 450000.0,
    'total_achieved_amount': 225000.0,
    'remaining_target_amount': 275000.0,
    'progress_percentage': 45.0,
    'personal_contribution': 200000.0,
    'downline_contribution': 25000.0,
    'eligible_lead_count': 4,
    'eligible_deposit_count': 4,
    'composition': <String, dynamic>{
      'enabled': true,
      'basis': 'weighted',
      'mode': 'minimum',
      'mandatory_fd_percentage': 90.0,
      'mandatory_rd_percentage': 10.0,
      'fd_actual_amount': 400000.0,
      'fd_weighted_amount': 180000.0,
      'fd_required_amount': 450000.0,
      'fd_remaining_amount': 270000.0,
      'fd_met': false,
      'rd_actual_amount': 50000.0,
      'rd_weighted_amount': 45000.0,
      'rd_required_amount': 50000.0,
      'rd_remaining_amount': 5000.0,
      'rd_met': false,
      'composition_met': false,
    },
    'is_eligible': false,
    'eligibility_status': 'in_progress',
    'pending_requirements': <String>[
      'Remaining weighted promotion target: ₹275000.00',
    ],
    'scheme_breakdown': <Map<String, dynamic>>[
      <String, dynamic>{
        'scheme_id': 1,
        'scheme_name': 'FD 3 Year (36 Months)',
        'scheme_code': 'FD3Y',
        'scheme_type': 'FD',
        'tenure_years': 3,
        'weightage_percentage': 40.0,
        'count': 1,
        'actual_amount': 200000.0,
        'credited_amount': 80000.0,
      },
    ],
    'has_pending_promotion_request': false,
    'can_request_promotion': false,
  });
}

PromotionContributionsPageModel _sampleStatement() {
  return PromotionContributionsPageModel.fromJson(<String, dynamic>{
    'summary': <String, dynamic>{
      'total_actual_deposit_amount': 450000.0,
      'total_achieved_amount': 225000.0,
      'required_target_amount': 500000.0,
      'remaining_target_amount': 275000.0,
      'progress_percentage': 45.0,
      'personal_contribution': 200000.0,
      'downline_contribution': 25000.0,
      'eligible_lead_count': 4,
    },
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'contribution_number': 'PC-20261221-TEST0001',
        'customer_name': 'Ravi Kumar',
        'lead_reference': 'LD-101',
        'deposit_number': 'DEP000101',
        'scheme_name': 'FD 3 Year (36 Months)',
        'scheme_code': 'FD3Y',
        'scheme_type': 'FD',
        'tenure_years': 3,
        'tenure_months': 36,
        'original_deposit_amount': 100000.0,
        'eligible_deposit_amount': 100000.0,
        'applied_weightage_percentage': 40.0,
        'credited_amount': 40000.0,
        'contribution_type': 'personal',
        'downline_depth': 0,
        'calculation_basis': 'deposit_principal',
        'rule_version': 1,
        'verification_status': 'verified',
        'status': 'credited',
        'transaction_date': '2026-12-21',
      },
    ],
    'meta': <String, dynamic>{
      'current_page': 1,
      'last_page': 1,
      'per_page': 20,
      'total': 1,
    },
  });
}

void main() {
  test('PromotionProgressModel parses server JSON without recalculation', () {
    final PromotionProgressModel model = _sampleProgress();
    expect(model.progressPercentage, 45.0);
    expect(model.totalAchievedAmount, 225000.0);
    expect(model.remainingTargetAmount, 275000.0);
    expect(model.ruleVersion, 2);
    expect(model.composition.fdWeightedAmount, 180000.0);
    expect(model.composition.rdWeightedAmount, 45000.0);
    expect(model.schemeBreakdown.first.weightagePercentage, 40.0);
  });

  test('PromotionContributionsPageModel parses lead-wise statement JSON', () {
    final PromotionContributionsPageModel page = _sampleStatement();
    expect(page.total, 1);
    final PromotionContributionItemModel item = page.items.first;
    expect(item.customerName, 'Ravi Kumar');
    expect(item.leadReference, 'LD-101');
    expect(item.appliedWeightagePercentage, 40.0);
    expect(item.creditedAmount, 40000.0);
    expect(item.tenureDisplay, '3 Yrs');
  });

  testWidgets('CareerScreen displays server-calculated promotion progress',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          promotionProgressProvider.overrideWith((_) async => _sampleProgress()),
        ],
        child: const MaterialApp(home: CareerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Facilitator'), findsWidgets);
    expect(find.text('45%'), findsOneWidget);
    expect(find.text('Rule v2 • ALL'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('FD 3 Year (36 Months)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('FD 3 Year (36 Months)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lead-wise Promotion Statement'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Lead-wise Promotion Statement'), findsOneWidget);
  });

  testWidgets('PromotionStatementScreen renders lead-wise credit details',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          promotionContributionsProvider.overrideWith(
            (_, __) async => _sampleStatement(),
          ),
        ],
        child: const MaterialApp(home: PromotionStatementScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('CREDITED'), findsOneWidget);
  });

  testWidgets('PromotionHistoryScreen renders dark theme and history records',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          promotionProgressProvider.overrideWith((_) async => _sampleProgress()),
          careerHistoryProvider.overrideWith(
            (_) async => PromotionHistory(
              careerHistory: <CareerHistoryItem>[
                CareerHistoryItem(
                  id: 1,
                  period: '2026-12',
                  rankName: 'Facilitator',
                  rankLevel: 1,
                  type: 'JOINING',
                  changedAt: DateTime(2026, 12, 1),
                ),
              ],
            ),
          ),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const PromotionHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Facilitator'), findsWidgets);
    expect(find.text('JOINING'), findsOneWidget);
  });
}
