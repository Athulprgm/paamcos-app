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
      _$LeadPipelineStatsFromJson(json);

  /// Count for a specific status (falls back to `0`).
  int countFor(LeadStatus status) => statusCounts[status.apiValue] ?? 0;
}
