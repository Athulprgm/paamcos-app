import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/downline/data/models/recruit_agent_request.dart';
import 'package:multicred_agent/features/downline/data/repositories/downline_repository.dart';

final downlineSearchQueryProvider = StateProvider<String>((ref) => '');

final downlineStatusFilterProvider = StateProvider<String>((ref) => 'all');

final downlinesListProvider =
    FutureProvider.autoDispose<DownlinePageResult>((ref) async {
  final String search = ref.watch(downlineSearchQueryProvider);
  final String status = ref.watch(downlineStatusFilterProvider);
  return ref.watch(downlineRepositoryProvider).fetchDownlines(
        search: search.isEmpty ? null : search,
        status: status == 'all' ? null : status,
      );
});

final downlineDetailProvider =
    FutureProvider.autoDispose.family<DownlineAgentModel, int>(
        (ref, id) async {
  return ref.watch(downlineRepositoryProvider).fetchDownline(id);
});

class RecruitMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<DownlineAgentModel> recruit(RecruitAgentRequest request) async {
    state = const AsyncLoading<void>();
    try {
      final DownlineAgentModel created =
          await ref.read(downlineRepositoryProvider).recruit(request);
      ref.invalidate(downlinesListProvider);
      ref.invalidate(dashboardSummaryProvider);
      state = const AsyncData<void>(null);
      return created;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }
}

final recruitMutationNotifierProvider =
    AsyncNotifierProvider<RecruitMutationNotifier, void>(
  RecruitMutationNotifier.new,
);
