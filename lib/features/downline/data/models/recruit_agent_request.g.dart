// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recruit_agent_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RecruitAgentRequestImpl _$$RecruitAgentRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$RecruitAgentRequestImpl(
      agentId: json['agent_id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      password: json['password'] as String?,
      rankId: (json['rank_id'] as num).toInt(),
      branchId: (json['branch_id'] as num?)?.toInt(),
      place: json['place'] as String?,
      address: json['address'] as String?,
      joiningDate: DateTime.parse(json['joining_date'] as String),
      profileImagePath: json['profile_image_path'] as String?,
      sendWelcomeEmail: json['send_welcome_email'] as bool? ?? true,
    );

Map<String, dynamic> _$$RecruitAgentRequestImplToJson(
        _$RecruitAgentRequestImpl instance) =>
    <String, dynamic>{
      'agent_id': instance.agentId,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'password': instance.password,
      'rank_id': instance.rankId,
      'branch_id': instance.branchId,
      'place': instance.place,
      'address': instance.address,
      'joining_date': instance.joiningDate.toIso8601String(),
      'profile_image_path': instance.profileImagePath,
      'send_welcome_email': instance.sendWelcomeEmail,
    };
