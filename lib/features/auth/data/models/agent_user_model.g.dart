// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AgentUserImpl _$$AgentUserImplFromJson(Map<String, dynamic> json) =>
    _$AgentUserImpl(
      id: (json['id'] as num).toInt(),
      agentId: json['agent_id'] as String,
      memberCode: json['member_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      status: $enumDecode(_$AgentAccountStatusEnumMap, json['status'],
          unknownValue: AgentAccountStatus.inactive),
      rejectionReason: json['rejection_reason'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      place: json['place'] as String?,
      address: json['address'] as String?,
      joiningDate: DateTime.parse(json['joining_date'] as String),
      rank: AgentRankSummary.fromJson(json['rank'] as Map<String, dynamic>),
      branch: json['branch'] == null
          ? null
          : BranchSummary.fromJson(json['branch'] as Map<String, dynamic>),
      parentAgent: json['parent_agent'] == null
          ? null
          : ParentAgentSummary.fromJson(
              json['parent_agent'] as Map<String, dynamic>),
      reportingStaff: json['reporting_staff'] == null
          ? null
          : ReportingStaffSummary.fromJson(
              json['reporting_staff'] as Map<String, dynamic>),
      unreadNotificationsCount:
          (json['unread_notifications_count'] as num?)?.toInt() ?? 0,
      pigmiEnabled: json['pigmi_enabled'] as bool? ?? false,
      isPigmiOnly: json['is_pigmi_only'] as bool? ?? false,
    );

Map<String, dynamic> _$$AgentUserImplToJson(_$AgentUserImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agent_id': instance.agentId,
      'member_code': instance.memberCode,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'status': _$AgentAccountStatusEnumMap[instance.status]!,
      'rejection_reason': instance.rejectionReason,
      'profile_image_url': instance.profileImageUrl,
      'place': instance.place,
      'address': instance.address,
      'joining_date': instance.joiningDate.toIso8601String(),
      'rank': instance.rank.toJson(),
      'branch': instance.branch?.toJson(),
      'parent_agent': instance.parentAgent?.toJson(),
      'reporting_staff': instance.reportingStaff?.toJson(),
      'unread_notifications_count': instance.unreadNotificationsCount,
      'pigmi_enabled': instance.pigmiEnabled,
      'is_pigmi_only': instance.isPigmiOnly,
    };

const _$AgentAccountStatusEnumMap = {
  AgentAccountStatus.active: 'active',
  AgentAccountStatus.pending: 'pending',
  AgentAccountStatus.inactive: 'inactive',
  AgentAccountStatus.rejected: 'rejected',
};

_$ParentAgentSummaryImpl _$$ParentAgentSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$ParentAgentSummaryImpl(
      id: (json['id'] as num).toInt(),
      agentId: json['agent_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      rankName: json['rank_name'] as String?,
    );

Map<String, dynamic> _$$ParentAgentSummaryImplToJson(
        _$ParentAgentSummaryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'agent_id': instance.agentId,
      'name': instance.name,
      'phone': instance.phone,
      'rank_name': instance.rankName,
    };

_$ReportingStaffSummaryImpl _$$ReportingStaffSummaryImplFromJson(
        Map<String, dynamic> json) =>
    _$ReportingStaffSummaryImpl(
      id: (json['id'] as num).toInt(),
      staffCode: json['staff_code'] as String,
      name: json['name'] as String,
      designation: json['designation'] as String?,
      phone: json['phone'] as String?,
      branchName: json['branch_name'] as String?,
    );

Map<String, dynamic> _$$ReportingStaffSummaryImplToJson(
        _$ReportingStaffSummaryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'staff_code': instance.staffCode,
      'name': instance.name,
      'designation': instance.designation,
      'phone': instance.phone,
      'branch_name': instance.branchName,
    };
