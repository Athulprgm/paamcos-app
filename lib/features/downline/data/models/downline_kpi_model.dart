import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/pagination_meta.dart';
import 'downline_agent_model.dart';

part 'downline_kpi_model.freezed.dart';
part 'downline_kpi_model.g.dart';

/// Header counters for the My Team screen.
@freezed
class DownlineKpiModel with _$DownlineKpiModel {
  const factory DownlineKpiModel({
    @Default(0) int totalDownlines,
    @Default(0) int activeCount,
    @Default(0) int pendingCount,
    @Default(0) int inactiveCount,
    @Default(0) int rejectedCount,
    @Default(0) int totalTeamLeads,
    @Default(0.0) double totalTeamCollection,
  }) = _DownlineKpiModel;

  factory DownlineKpiModel.fromJson(Map<String, dynamic> json) =>
      _$DownlineKpiModelFromJson(json);
}

/// Envelope of `GET /api/v1/agent/downlines`.
class DownlinePageResult {
  const DownlinePageResult({
    required this.kpis,
    required this.agents,
    required this.meta,
  });

  factory DownlinePageResult.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return DownlinePageResult(
      kpis: DownlineKpiModel.fromJson(
        Map<String, dynamic>.from((json['kpis'] ?? const <String, dynamic>{}) as Map),
      ),
      agents: data is List
          ? data
              .map(
                (dynamic e) =>
                    DownlineAgentModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList()
          : <DownlineAgentModel>[],
      meta: PaginationMeta.fromJson(
        Map<String, dynamic>.from((json['meta'] ?? const <String, dynamic>{}) as Map),
      ),
    );
  }

  final DownlineKpiModel kpis;
  final List<DownlineAgentModel> agents;
  final PaginationMeta meta;
}
