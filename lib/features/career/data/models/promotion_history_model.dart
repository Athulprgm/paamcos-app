import 'package:freezed_annotation/freezed_annotation.dart';

part 'promotion_history_model.freezed.dart';
part 'promotion_history_model.g.dart';

/// Status of a submitted promotion request.
enum PromotionRequestStatus {
  @JsonValue('PENDING_REVIEW') pendingReview,
  @JsonValue('APPROVED') approved,
  @JsonValue('REJECTED') rejected,
  @JsonValue('PROMOTED') promoted,
}

extension PromotionRequestStatusX on PromotionRequestStatus {
  String get apiValue => switch (this) {
        PromotionRequestStatus.pendingReview => 'PENDING_REVIEW',
        PromotionRequestStatus.approved => 'APPROVED',
        PromotionRequestStatus.rejected => 'REJECTED',
        PromotionRequestStatus.promoted => 'PROMOTED',
      };

  String get label => switch (this) {
        PromotionRequestStatus.pendingReview => 'Pending Review',
        PromotionRequestStatus.approved => 'Approved',
        PromotionRequestStatus.rejected => 'Rejected',
        PromotionRequestStatus.promoted => 'Promoted',
      };
}

/// A historical rank change (joining, promotion, demotion...).
@freezed
class CareerHistoryItem with _$CareerHistoryItem {
  const factory CareerHistoryItem({
    int? id,
    /// `YYYY-MM`
    @Default('') String period,
    int? rankId,
    @Default('') String rankName,
    @Default(0) int rankLevel,
    DateTime? changedAt,
    String? remarks,
    /// `JOINING` | `PROMOTION` | ...
    String? type,
  }) = _CareerHistoryItem;

  factory CareerHistoryItem.fromJson(Map<String, dynamic> json) =>
      _$CareerHistoryItemFromJson(json);
}

/// A promotion request raised from the Career screen.
@freezed
class PromotionRequestItem with _$PromotionRequestItem {
  const PromotionRequestItem._();

  const factory PromotionRequestItem({
    required int id,
    /// `YYYY-MM`
    @Default('') String period,
    int? requestedRankId,
    String? requestedRankName,
    int? requestedRankLevel,
    @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
    @Default(PromotionRequestStatus.pendingReview)
    PromotionRequestStatus status,
    String? remarks,
    String? reviewRemarks,
    DateTime? reviewedAt,
    DateTime? createdAt,
  }) = _PromotionRequestItem;

  factory PromotionRequestItem.fromJson(Map<String, dynamic> json) =>
      _$PromotionRequestItemFromJson(json);

  bool get isPending => status == PromotionRequestStatus.pendingReview;
}

/// `GET /api/v1/agent/career/history` response.
@freezed
class PromotionHistory with _$PromotionHistory {
  const factory PromotionHistory({
    @Default(<CareerHistoryItem>[]) List<CareerHistoryItem> careerHistory,
    @Default(<PromotionRequestItem>[]) List<PromotionRequestItem> promotionRequests,
  }) = _PromotionHistory;

  factory PromotionHistory.fromJson(Map<String, dynamic> json) =>
      _$PromotionHistoryFromJson(json);
}
