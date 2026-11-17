// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_pipeline_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LeadPipelineStatsImpl _$$LeadPipelineStatsImplFromJson(
        Map<String, dynamic> json) =>
    _$LeadPipelineStatsImpl(
      totalLeads: (json['total_leads'] as num?)?.toInt() ?? 0,
      totalPipelineValue:
          (json['total_pipeline_value'] as num?)?.toDouble() ?? 0.0,
      convertedCount: (json['converted_count'] as num?)?.toInt() ?? 0,
      convertedValue: (json['converted_value'] as num?)?.toDouble() ?? 0.0,
      dueTodayCount: (json['due_today_count'] as num?)?.toInt() ?? 0,
      overdueCount: (json['overdue_count'] as num?)?.toInt() ?? 0,
      statusCounts: (json['status_counts'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
    );

Map<String, dynamic> _$$LeadPipelineStatsImplToJson(
        _$LeadPipelineStatsImpl instance) =>
    <String, dynamic>{
      'total_leads': instance.totalLeads,
      'total_pipeline_value': instance.totalPipelineValue,
      'converted_count': instance.convertedCount,
      'converted_value': instance.convertedValue,
      'due_today_count': instance.dueTodayCount,
      'overdue_count': instance.overdueCount,
      'status_counts': instance.statusCounts,
    };
