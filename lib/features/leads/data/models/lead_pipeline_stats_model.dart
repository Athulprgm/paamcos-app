import 'package:freezed_annotation/freezed_annotation.dart';

import 'lead_model.dart';

part 'lead_pipeline_stats_model.freezed.dart';
part 'lead_pipeline_stats_model.g.dart';

/// `pipeline_banner` block returned by `GET /api/v1/agent/leads`.
///
/// [statusCounts] is keyed by the raw API status (`NEW`, `CONTACTED`, ...).
@freezed
class LeadPipelineStats with _$LeadPipelineStats {
  const LeadPipelineStats._();

  const factory LeadPipelineStats({
    @Default(0) int totalLeads,
    @Default(0.0) double totalPipelineValue,
    @Default(0) int convertedCount,
    @Default(0.0) double convertedValue,
    @Default(0) int dueTodayCount,
    @Default(0) int overdueCount,
    @Default(<String, int>{}) Map<String, int> statusCounts,
  }) = _LeadPipelineStats;

  factory LeadPipelineStats.fromJson(Map<String, dynamic> json) =>
      _$LeadPipelineStatsFromJson(_normalizeLeadPipelineStatsJson(json));

  /// Count for a specific status (falls back to `0`).
  int countFor(LeadStatus status) => statusCounts[status.apiValue] ?? 0;
}

Map<String, dynamic> _normalizeLeadPipelineStatsJson(Map<String, dynamic> json) {
  final Map<String, dynamic> map = Map<String, dynamic>.from(json);
  if (!map.containsKey('converted_count') && map.containsKey('converted_leads')) {
    map['converted_count'] = map['converted_leads'];
  }
  if (!map.containsKey('status_counts')) {
    map['status_counts'] = <String, int>{
      'NEW': (map['new_leads'] as num?)?.toInt() ?? 0,
      'CONTACTED': (map['contacted_leads'] as num?)?.toInt() ?? 0,
      'INTERESTED': (map['interested_leads'] as num?)?.toInt() ?? 0,
      'CONVERTED': (map['converted_leads'] as num?)?.toInt() ?? 0,
      'NOT INTERESTED': (map['not_interested_leads'] as num?)?.toInt() ?? 0,
      'NOT_INTERESTED': (map['not_interested_leads'] as num?)?.toInt() ?? 0,
    };
  }
  return map;
}
