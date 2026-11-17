import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../lookups/data/models/agent_rank_model.dart';
import 'promotion_history_model.dart';

part 'promotion_request_result.freezed.dart';
part 'promotion_request_result.g.dart';

/// Dual outcome of `POST /api/v1/agent/career/promotion-requests`.
enum PromotionOutcome {
  @JsonValue('PROMOTED') promoted,
  @JsonValue('PENDING_REVIEW') pendingReview,
}

/// Response of the promotion request endpoint.
@freezed
class PromotionRequestResult with _$PromotionRequestResult {
  const PromotionRequestResult._();

  const factory PromotionRequestResult({
    @Default(PromotionOutcome.pendingReview) PromotionOutcome outcome,
    AgentRankSummary? newRank,
    PromotionRequestItem? request,
  }) = _PromotionRequestResult;

  factory PromotionRequestResult.fromJson(Map<String, dynamic> json) =>
      _$PromotionRequestResultFromJson(json);

  bool get wasPromoted => outcome == PromotionOutcome.promoted;
}
