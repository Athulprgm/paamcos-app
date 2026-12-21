// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AgentNotificationModelImpl _$$AgentNotificationModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AgentNotificationModelImpl(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String?,
      category: $enumDecode(_$NotificationCategoryEnumMap, json['category'],
          unknownValue: NotificationCategory.branchNotices),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      linkRoute: json['link_route'] as String?,
      entityType: json['entity_type'] as String?,
      entityId: (json['entity_id'] as num?)?.toInt(),
      meta: json['meta'] as String?,
    );

Map<String, dynamic> _$$AgentNotificationModelImplToJson(
        _$AgentNotificationModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'category': _$NotificationCategoryEnumMap[instance.category]!,
      'is_read': instance.isRead,
      'created_at': instance.createdAt.toIso8601String(),
      'link_route': instance.linkRoute,
      'entity_type': instance.entityType,
      'entity_id': instance.entityId,
      'meta': instance.meta,
    };

const _$NotificationCategoryEnumMap = {
  NotificationCategory.all: 'all',
  NotificationCategory.commissions: 'commissions',
  NotificationCategory.leads: 'leads',
  NotificationCategory.deposits: 'deposits',
  NotificationCategory.shares: 'shares',
  NotificationCategory.pigmi: 'pigmi',
  NotificationCategory.career: 'career',
  NotificationCategory.branchNotices: 'branch_notices',
};
