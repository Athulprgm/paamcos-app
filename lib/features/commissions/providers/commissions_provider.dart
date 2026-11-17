import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_filter_params.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_overview_model.dart';
import 'package:multicred_agent/features/commissions/data/repositories/commissions_repository.dart';

final selectedCommissionPeriodProvider =
    StateProvider<String>((ref) => DatePeriodUtils.currentPeriod());

final selectedCommissionStatusProvider =
    StateProvider<CommissionStatus?>((ref) => null);

final selectedCommissionSchemeIdProvider =
    StateProvider<int?>((ref) => null);

final commissionOverviewProvider =
    FutureProvider.autoDispose<CommissionOverview>((ref) async {
  final String period = ref.watch(selectedCommissionPeriodProvider);
  return ref.watch(commissionsRepositoryProvider).fetchOverview(period);
});

final commissionsListProvider =
    FutureProvider.autoDispose<CommissionPageResult>((ref) async {
  final String period = ref.watch(selectedCommissionPeriodProvider);
  final CommissionStatus? status =
      ref.watch(selectedCommissionStatusProvider);
  final int? schemeId = ref.watch(selectedCommissionSchemeIdProvider);

  final CommissionFilterParams params = CommissionFilterParams(
    period: period,
    status: status,
    schemeId: schemeId,
  );

  return ref.watch(commissionsRepositoryProvider).fetchCommissions(params);
});

final commissionDetailProvider =
    FutureProvider.autoDispose.family<CommissionModel, int>((ref, id) async {
  return ref.watch(commissionsRepositoryProvider).fetchCommission(id);
});
