// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promotion_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CareerHistoryItemImpl _$$CareerHistoryItemImplFromJson(
        Map<String, dynamic> json) =>
    _$CareerHistoryItemImpl(
      id: (json['id'] as num?)?.toInt(),
      period: json['period'] as String? ?? '',
      rankId: (json['rank_id'] as num?)?.toInt(),
      rankName: json['rank_name'] as String? ?? '',
      rankLevel: (json['rank_level'] as num?)?.toInt() ?? 0,
      changedAt: json['changed_at'] == null
          ? null
          : DateTime.parse(json['changed_at'] as String),
      remarks: json['remarks'] as String?,
      type: json['type'] as String?,
    );

Map<String, dynamic> _$$CareerHistoryItemImplToJson(
        _$CareerHistoryItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'period': instance.period,
      'rank_id': instance.rankId,
      'rank_name': instance.rankName,
      'rank_level': instance.rankLevel,
      'changed_at': instance.changedAt?.toIso8601String(),
      'remarks': instance.remarks,
      'type': instance.type,
    };

_$PromotionRequestItemImpl _$$PromotionRequestItemImplFromJson(
        Map<String, dynamic> json) =>
    _$PromotionRequestItemImpl(
      id: (json['id'] as num).toInt(),
      period: json['period'] as String? ?? '',
      requestedRankId: (json['requested_rank_id'] as num?)?.toInt(),
      requestedRankName: json['requested_rank_name'] as String?,
      requestedRankLevel: (json['requested_rank_level'] as num?)?.toInt(),
      status: $enumDecodeNullable(
              _$PromotionRequestStatusEnumMap, json['status'],
              unknownValue: PromotionRequestStatus.pendingReview) ??
          PromotionRequestStatus.pendingReview,
      remarks: json['remarks'] as String?,
      reviewRemarks: json['review_remarks'] as String?,
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$PromotionRequestItemImplToJson(
        _$PromotionRequestItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'period': instance.period,
      'requested_rank_id': instance.requestedRankId,
      'requested_rank_name': instance.requestedRankName,
      'requested_rank_level': instance.requestedRankLevel,
      'status': _$PromotionRequestStatusEnumMap[instance.status]!,
      'remarks': instance.remarks,
      'review_remarks': instance.reviewRemarks,
      'reviewed_at': instance.reviewedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$PromotionRequestStatusEnumMap = {
  PromotionRequestStatus.pendingReview: 'PENDING_REVIEW',
  PromotionRequestStatus.approved: 'APPROVED',
  PromotionRequestStatus.rejected: 'REJECTED',
  PromotionRequestStatus.promoted: 'PROMOTED',
};

_$PromotionHistoryImpl _$$PromotionHistoryImplFromJson(
        Map<String, dynamic> json) =>
    _$PromotionHistoryImpl(
      careerHistory: (json['career_history'] as List<dynamic>?)
              ?.map(
                  (e) => CareerHistoryItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CareerHistoryItem>[],
      promotionRequests: (json['promotion_requests'] as List<dynamic>?)
              ?.map((e) =>
                  PromotionRequestItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PromotionRequestItem>[],
    );

Map<String, dynamic> _$$PromotionHistoryImplToJson(
        _$PromotionHistoryImpl instance) =>
    <String, dynamic>{
      'career_history': instance.careerHistory.map((e) => e.toJson()).toList(),
      'promotion_requests':
          instance.promotionRequests.map((e) => e.toJson()).toList(),
    };
