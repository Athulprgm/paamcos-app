import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';
import 'package:multicred_agent/features/career/data/repositories/career_repository.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';

final careerEvaluationProvider =
    FutureProvider.autoDispose<CareerEvaluationModel>((ref) async {
  return ref.watch(careerRepositoryProvider).fetchEvaluation();
});

final promotionProgressProvider =
    FutureProvider.autoDispose<PromotionProgressModel>((ref) async {
  return ref.watch(careerRepositoryProvider).fetchPromotionProgress();
});

final promotionContributionsProvider = FutureProvider.autoDispose
    .family<PromotionContributionsPageModel, PromotionStatementFilter>(
        (ref, PromotionStatementFilter filter) async {
  return ref
      .watch(careerRepositoryProvider)
      .fetchPromotionContributions(filter: filter);
});

final careerHistoryProvider =
    FutureProvider.autoDispose<PromotionHistory>((ref) async {
  return ref.watch(careerRepositoryProvider).fetchHistory();
});

class PromotionRequestNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<PromotionRequestResult> submitRequest({
    required int targetRankId,
    String? notes,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final PromotionRequestResult result = await ref
          .read(careerRepositoryProvider)
          .requestPromotion(
            targetRankId: targetRankId,
            remarks: (notes != null && notes.trim().isNotEmpty)
                ? notes.trim()
                : 'Self-service promotion application',
          );

      if (result.wasPromoted && result.newRank != null) {
        final AgentUser? current =
            ref.read(authNotifierProvider).valueOrNull;
        if (current != null) {
          ref
              .read(authNotifierProvider.notifier)
              .updateLocalUser(current.copyWith(rank: result.newRank!));
        }
      }

      ref.invalidate(careerEvaluationProvider);
      ref.invalidate(promotionProgressProvider);
      ref.invalidate(promotionContributionsProvider);
      ref.invalidate(careerHistoryProvider);
      ref.invalidate(dashboardSummaryProvider);

      state = const AsyncData<void>(null);
      return result;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }
}

final promotionRequestNotifierProvider =
    AsyncNotifierProvider<PromotionRequestNotifier, void>(
  PromotionRequestNotifier.new,
);
