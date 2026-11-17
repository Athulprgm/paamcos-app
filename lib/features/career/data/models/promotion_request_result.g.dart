// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promotion_request_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PromotionRequestResultImpl _$$PromotionRequestResultImplFromJson(
        Map<String, dynamic> json) =>
    _$PromotionRequestResultImpl(
      outcome:
          $enumDecodeNullable(_$PromotionOutcomeEnumMap, json['outcome']) ??
              PromotionOutcome.pendingReview,
      newRank: json['new_rank'] == null
          ? null
          : AgentRankSummary.fromJson(json['new_rank'] as Map<String, dynamic>),
      request: json['request'] == null
          ? null
          : PromotionRequestItem.fromJson(
              json['request'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$PromotionRequestResultImplToJson(
        _$PromotionRequestResultImpl instance) =>
    <String, dynamic>{
      'outcome': _$PromotionOutcomeEnumMap[instance.outcome]!,
      'new_rank': instance.newRank?.toJson(),
      'request': instance.request?.toJson(),
    };

const _$PromotionOutcomeEnumMap = {
  PromotionOutcome.promoted: 'PROMOTED',
  PromotionOutcome.pendingReview: 'PENDING_REVIEW',
};
