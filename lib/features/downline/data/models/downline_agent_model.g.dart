// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'downline_agent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DownlineAgentModelImpl _$$DownlineAgentModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DownlineAgentModelImpl(
      id: (json['id'] as num).toInt(),
      parentAgentId: (json['parent_agent_id'] as num).toInt(),
      agentId: json['agent_id'] as String,
      memberCode: json['member_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      status: $enumDecode(_$AgentAccountStatusEnumMap, json['status'],
          unknownValue: AgentAccountStatus.inactive),
      rank: AgentRankSummary.fromJson(json['rank'] as Map<String, dynamic>),
      branch: json['branch'] == null
          ? null
          : BranchSummary.fromJson(json['branch'] as Map<String, dynamic>),
      place: json['place'] as String?,
      address: json['address'] as String?,
      joiningDate: DateTime.parse(json['joining_date'] as String),
      profileImageUrl: json['profile_image_url'] as String?,
      totalLeadsCount: (json['total_leads_count'] as num?)?.toInt() ?? 0,
      convertedLeadsCount:
          (json['converted_leads_count'] as num?)?.toInt() ?? 0,
      totalCollectionAmount:
          (json['total_collection_amount'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$DownlineAgentModelImplToJson(
        _$DownlineAgentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'parent_agent_id': instance.parentAgentId,
      'agent_id': instance.agentId,
      'member_code': instance.memberCode,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'status': _$AgentAccountStatusEnumMap[instance.status]!,
      'rank': instance.rank.toJson(),
      'branch': instance.branch?.toJson(),
      'place': instance.place,
      'address': instance.address,
      'joining_date': instance.joiningDate.toIso8601String(),
      'profile_image_url': instance.profileImageUrl,
      'total_leads_count': instance.totalLeadsCount,
      'converted_leads_count': instance.convertedLeadsCount,
      'total_collection_amount': instance.totalCollectionAmount,
    };

const _$AgentAccountStatusEnumMap = {
  AgentAccountStatus.active: 'active',
  AgentAccountStatus.pending: 'pending',
  AgentAccountStatus.inactive: 'inactive',
  AgentAccountStatus.rejected: 'rejected',
};
