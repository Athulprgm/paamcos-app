import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_rank_model.freezed.dart';
part 'agent_rank_model.g.dart';

/// Rank / level reference. `level` gates which ranks an agent may assign to
/// their downline (`rank.level <= currentAgent.rank.level`).
@freezed
class AgentRankSummary with _$AgentRankSummary {
  const factory AgentRankSummary({
    required int id,
    required String name,
    required String code,
    required int level,
    @Default(0.0) double targetAmount,
  }) = _AgentRankSummary;

  factory AgentRankSummary.fromJson(Map<String, dynamic> json) =>
      _$AgentRankSummaryFromJson(json);
}
