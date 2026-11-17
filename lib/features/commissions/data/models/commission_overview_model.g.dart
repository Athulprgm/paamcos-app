// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_overview_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CommissionOverviewImpl _$$CommissionOverviewImplFromJson(
        Map<String, dynamic> json) =>
    _$CommissionOverviewImpl(
      period: json['period'] as String? ?? '',
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      pendingAmount: (json['pending_amount'] as num?)?.toDouble() ?? 0.0,
      approvedCount: (json['approved_count'] as num?)?.toInt() ?? 0,
      approvedAmount: (json['approved_amount'] as num?)?.toDouble() ?? 0.0,
      payableCount: (json['payable_count'] as num?)?.toInt() ?? 0,
      payableAmount: (json['payable_amount'] as num?)?.toDouble() ?? 0.0,
      paidCount: (json['paid_count'] as num?)?.toInt() ?? 0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      rejectedCount: (json['rejected_count'] as num?)?.toInt() ?? 0,
      rejectedAmount: (json['rejected_amount'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$CommissionOverviewImplToJson(
        _$CommissionOverviewImpl instance) =>
    <String, dynamic>{
      'period': instance.period,
      'total_count': instance.totalCount,
      'total_amount': instance.totalAmount,
      'pending_count': instance.pendingCount,
      'pending_amount': instance.pendingAmount,
      'approved_count': instance.approvedCount,
      'approved_amount': instance.approvedAmount,
      'payable_count': instance.payableCount,
      'payable_amount': instance.payableAmount,
      'paid_count': instance.paidCount,
      'paid_amount': instance.paidAmount,
      'rejected_count': instance.rejectedCount,
      'rejected_amount': instance.rejectedAmount,
    };
