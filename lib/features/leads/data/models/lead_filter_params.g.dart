// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_filter_params.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LeadFilterParamsImpl _$$LeadFilterParamsImplFromJson(
        Map<String, dynamic> json) =>
    _$LeadFilterParamsImpl(
      status: $enumDecodeNullable(_$LeadStatusEnumMap, json['status']),
      search: json['search'] as String? ?? '',
      followUp: json['follow_up'] as String?,
      branchId: (json['branch_id'] as num?)?.toInt(),
      schemeId: (json['scheme_id'] as num?)?.toInt(),
      sort: $enumDecodeNullable(_$LeadSortEnumMap, json['sort']) ??
          LeadSort.latest,
    );

Map<String, dynamic> _$$LeadFilterParamsImplToJson(
        _$LeadFilterParamsImpl instance) =>
    <String, dynamic>{
      'status': _$LeadStatusEnumMap[instance.status],
      'search': instance.search,
      'follow_up': instance.followUp,
      'branch_id': instance.branchId,
      'scheme_id': instance.schemeId,
      'sort': _$LeadSortEnumMap[instance.sort]!,
    };

const _$LeadStatusEnumMap = {
  LeadStatus.newLead: 'NEW',
  LeadStatus.contacted: 'CONTACTED',
  LeadStatus.interested: 'INTERESTED',
  LeadStatus.converted: 'CONVERTED',
  LeadStatus.notInterested: 'NOT INTERESTED',
};

const _$LeadSortEnumMap = {
  LeadSort.latest: 'latest',
  LeadSort.amountDesc: 'amountDesc',
  LeadSort.amountAsc: 'amountAsc',
  LeadSort.followUpAsc: 'followUpAsc',
  LeadSort.nameAsc: 'nameAsc',
};
