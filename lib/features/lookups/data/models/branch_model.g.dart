// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BranchSummaryImpl _$$BranchSummaryImplFromJson(Map<String, dynamic> json) =>
    _$BranchSummaryImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String?,
      district: json['district'] as String?,
      place: json['place'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$$BranchSummaryImplToJson(_$BranchSummaryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'district': instance.district,
      'place': instance.place,
      'phone': instance.phone,
      'email': instance.email,
    };
