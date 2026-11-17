// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConvertedCustomerSummaryImpl _$$ConvertedCustomerSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$ConvertedCustomerSummaryImpl(
      customerId: (json['customer_id'] as num).toInt(),
      customerCode: json['customer_code'] as String,
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      kycVerifiedAt: json['kyc_verified_at'] == null
          ? null
          : DateTime.parse(json['kyc_verified_at'] as String),
    );

Map<String, dynamic> _$$ConvertedCustomerSummaryImplToJson(
        _$ConvertedCustomerSummaryImpl instance) =>
    <String, dynamic>{
      'customer_id': instance.customerId,
      'customer_code': instance.customerCode,
      'name': instance.name,
      'mobile': instance.mobile,
      'kyc_verified_at': instance.kycVerifiedAt?.toIso8601String(),
    };

_$LinkedDepositSummaryImpl _$$LinkedDepositSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$LinkedDepositSummaryImpl(
      depositId: (json['deposit_id'] as num).toInt(),
      depositNumber: json['deposit_number'] as String,
      schemeName: json['scheme_name'] as String,
      schemeType: json['scheme_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String?,
      openedAt: json['opened_at'] == null
          ? null
          : DateTime.parse(json['opened_at'] as String),
      maturityDate: json['maturity_date'] == null
          ? null
          : DateTime.parse(json['maturity_date'] as String),
    );

Map<String, dynamic> _$$LinkedDepositSummaryImplToJson(
        _$LinkedDepositSummaryImpl instance) =>
    <String, dynamic>{
      'deposit_id': instance.depositId,
      'deposit_number': instance.depositNumber,
      'scheme_name': instance.schemeName,
      'scheme_type': instance.schemeType,
      'amount': instance.amount,
      'status': instance.status,
      'opened_at': instance.openedAt?.toIso8601String(),
      'maturity_date': instance.maturityDate?.toIso8601String(),
    };

_$LeadModelImpl _$$LeadModelImplFromJson(Map<String, dynamic> json) =>
    _$LeadModelImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      email: json['email'] as String?,
      address: json['address'] as String?,
      branch: json['branch'] == null
          ? null
          : BranchSummary.fromJson(json['branch'] as Map<String, dynamic>),
      interestedScheme: json['interested_scheme'] == null
          ? null
          : DepositSchemeSummary.fromJson(
              json['interested_scheme'] as Map<String, dynamic>),
      expectedAmount: (json['expected_amount'] as num?)?.toDouble() ?? 0.0,
      status: $enumDecode(_$LeadStatusEnumMap, json['status'],
          unknownValue: LeadStatus.newLead),
      followUpDate: json['follow_up_date'] == null
          ? null
          : DateTime.parse(json['follow_up_date'] as String),
      notes: json['notes'] as String?,
      convertedCustomer: json['converted_customer'] == null
          ? null
          : ConvertedCustomerSummary.fromJson(
              json['converted_customer'] as Map<String, dynamic>),
      deposits: (json['deposits'] as List<dynamic>?)
              ?.map((e) =>
                  LinkedDepositSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <LinkedDepositSummary>[],
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$LeadModelImplToJson(_$LeadModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'mobile': instance.mobile,
      'email': instance.email,
      'address': instance.address,
      'branch': instance.branch?.toJson(),
      'interested_scheme': instance.interestedScheme?.toJson(),
      'expected_amount': instance.expectedAmount,
      'status': _$LeadStatusEnumMap[instance.status]!,
      'follow_up_date': instance.followUpDate?.toIso8601String(),
      'notes': instance.notes,
      'converted_customer': instance.convertedCustomer?.toJson(),
      'deposits': instance.deposits.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$LeadStatusEnumMap = {
  LeadStatus.newLead: 'NEW',
  LeadStatus.contacted: 'CONTACTED',
  LeadStatus.interested: 'INTERESTED',
  LeadStatus.converted: 'CONVERTED',
  LeadStatus.notInterested: 'NOT INTERESTED',
};

_$LeadFormInputImpl _$$LeadFormInputImplFromJson(Map<String, dynamic> json) =>
    _$LeadFormInputImpl(
      name: json['name'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      branchId: (json['branch_id'] as num?)?.toInt(),
      interestedSchemeId: (json['interested_scheme_id'] as num?)?.toInt(),
      expectedAmount: (json['expected_amount'] as num?)?.toDouble() ?? 0.0,
      status: $enumDecodeNullable(_$LeadStatusEnumMap, json['status'],
              unknownValue: LeadStatus.newLead) ??
          LeadStatus.newLead,
      followUpDate: json['follow_up_date'] == null
          ? null
          : DateTime.parse(json['follow_up_date'] as String),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$LeadFormInputImplToJson(_$LeadFormInputImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'mobile': instance.mobile,
      'email': instance.email,
      'address': instance.address,
      'branch_id': instance.branchId,
      'interested_scheme_id': instance.interestedSchemeId,
      'expected_amount': instance.expectedAmount,
      'status': _$LeadStatusEnumMap[instance.status]!,
      'follow_up_date': instance.followUpDate?.toIso8601String(),
      'notes': instance.notes,
    };
