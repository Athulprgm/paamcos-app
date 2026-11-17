// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CommissionModelImpl _$$CommissionModelImplFromJson(
        Map<String, dynamic> json) =>
    _$CommissionModelImpl(
      id: (json['id'] as num).toInt(),
      commissionNumber: json['commission_number'] as String,
      depositNumber: json['deposit_number'] as String,
      customerOrLeadName: json['customer_or_lead_name'] as String,
      scheme:
          DepositSchemeSummary.fromJson(json['scheme'] as Map<String, dynamic>),
      baseAmount: (json['base_amount'] as num?)?.toDouble() ?? 0.0,
      ratePercentage: (json['rate_percentage'] as num?)?.toDouble() ?? 0.0,
      commissionAmount: (json['commission_amount'] as num?)?.toDouble() ?? 0.0,
      status: $enumDecode(_$CommissionStatusEnumMap, json['status'],
          unknownValue: CommissionStatus.pending),
      period: json['period'] as String,
      approvedAt: json['approved_at'] == null
          ? null
          : DateTime.parse(json['approved_at'] as String),
      paymentDate: json['payment_date'] == null
          ? null
          : DateTime.parse(json['payment_date'] as String),
      paymentMethod: json['payment_method'] as String?,
      paymentReference: json['payment_reference'] as String?,
      referenceNumber: json['reference_number'] as String?,
      paymentNotes: json['payment_notes'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$CommissionModelImplToJson(
        _$CommissionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'commission_number': instance.commissionNumber,
      'deposit_number': instance.depositNumber,
      'customer_or_lead_name': instance.customerOrLeadName,
      'scheme': instance.scheme.toJson(),
      'base_amount': instance.baseAmount,
      'rate_percentage': instance.ratePercentage,
      'commission_amount': instance.commissionAmount,
      'status': _$CommissionStatusEnumMap[instance.status]!,
      'period': instance.period,
      'approved_at': instance.approvedAt?.toIso8601String(),
      'payment_date': instance.paymentDate?.toIso8601String(),
      'payment_method': instance.paymentMethod,
      'payment_reference': instance.paymentReference,
      'reference_number': instance.referenceNumber,
      'payment_notes': instance.paymentNotes,
      'rejection_reason': instance.rejectionReason,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$CommissionStatusEnumMap = {
  CommissionStatus.pending: 'PENDING',
  CommissionStatus.approved: 'APPROVED',
  CommissionStatus.payable: 'PAYABLE',
  CommissionStatus.paid: 'PAID',
  CommissionStatus.rejected: 'REJECTED',
};
