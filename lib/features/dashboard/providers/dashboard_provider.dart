import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/dashboard/data/repositories/dashboard_repository.dart';

/// Provides the full agent dashboard summary (agent card, KPIs, career snapshot,
/// pending follow-ups, recent leads and recent commissions).
final dashboardSummaryProvider =
    FutureProvider.autoDispose<DashboardSummary>((ref) async {
  return ref.watch(dashboardRepositoryProvider).fetchSummary();
});
