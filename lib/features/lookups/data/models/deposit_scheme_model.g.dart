// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_scheme_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DepositSchemeSummaryImpl _$$DepositSchemeSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$DepositSchemeSummaryImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String?,
      type: json['type'] as String? ?? 'RD',
      schemeType: json['scheme_type'] as String?,
      minAmount: (json['min_amount'] as num?)?.toDouble(),
      maxAmount: (json['max_amount'] as num?)?.toDouble(),
      ratePercentage: (json['rate_percentage'] as num?)?.toDouble(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$DepositSchemeSummaryImplToJson(
        _$DepositSchemeSummaryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'type': instance.type,
      'scheme_type': instance.schemeType,
      'min_amount': instance.minAmount,
      'max_amount': instance.maxAmount,
      'rate_percentage': instance.ratePercentage,
      'description': instance.description,
    };
