// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_rank_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AgentRankSummaryImpl _$$AgentRankSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$AgentRankSummaryImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String,
      level: (json['level'] as num).toInt(),
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$AgentRankSummaryImplToJson(
        _$AgentRankSummaryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'level': instance.level,
      'target_amount': instance.targetAmount,
    };
