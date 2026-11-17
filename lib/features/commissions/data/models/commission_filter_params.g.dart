// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_filter_params.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CommissionFilterParamsImpl _$$CommissionFilterParamsImplFromJson(
        Map<String, dynamic> json) =>
    _$CommissionFilterParamsImpl(
      period: json['period'] as String,
      schemeId: (json['scheme_id'] as num?)?.toInt(),
      status: $enumDecodeNullable(_$CommissionStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$$CommissionFilterParamsImplToJson(
        _$CommissionFilterParamsImpl instance) =>
    <String, dynamic>{
      'period': instance.period,
      'scheme_id': instance.schemeId,
      'status': _$CommissionStatusEnumMap[instance.status],
    };

const _$CommissionStatusEnumMap = {
  CommissionStatus.pending: 'PENDING',
  CommissionStatus.approved: 'APPROVED',
  CommissionStatus.payable: 'PAYABLE',
  CommissionStatus.paid: 'PAID',
  CommissionStatus.rejected: 'REJECTED',
};
