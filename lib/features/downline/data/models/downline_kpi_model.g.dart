// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'downline_kpi_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DownlineKpiModelImpl _$$DownlineKpiModelImplFromJson(
        Map<String, dynamic> json) =>
    _$DownlineKpiModelImpl(
      totalDownlines: (json['total_downlines'] as num?)?.toInt() ?? 0,
      activeCount: (json['active_count'] as num?)?.toInt() ?? 0,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      inactiveCount: (json['inactive_count'] as num?)?.toInt() ?? 0,
      rejectedCount: (json['rejected_count'] as num?)?.toInt() ?? 0,
      totalTeamLeads: (json['total_team_leads'] as num?)?.toInt() ?? 0,
      totalTeamCollection:
          (json['total_team_collection'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$DownlineKpiModelImplToJson(
        _$DownlineKpiModelImpl instance) =>
    <String, dynamic>{
      'total_downlines': instance.totalDownlines,
      'active_count': instance.activeCount,
      'pending_count': instance.pendingCount,
      'inactive_count': instance.inactiveCount,
      'rejected_count': instance.rejectedCount,
      'total_team_leads': instance.totalTeamLeads,
      'total_team_collection': instance.totalTeamCollection,
    };
