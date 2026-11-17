import 'package:freezed_annotation/freezed_annotation.dart';

import 'agent_rank_model.dart';
import 'branch_model.dart';
import 'deposit_scheme_model.dart';

part 'lookups_bundle_model.freezed.dart';
part 'lookups_bundle_model.g.dart';

/// Result of `GET /api/v1/agent/lookups/bootstrap`.
@freezed
class LookupsBundle with _$LookupsBundle {
  const LookupsBundle._();

  const factory LookupsBundle({
    @Default(<BranchSummary>[]) List<BranchSummary> branches,
    @Default(<DepositSchemeSummary>[]) List<DepositSchemeSummary> schemes,
    @Default(<AgentRankSummary>[]) List<AgentRankSummary> ranks,
  }) = _LookupsBundle;

  factory LookupsBundle.fromJson(Map<String, dynamic> json) =>
      _$LookupsBundleFromJson(json);

  BranchSummary? branchById(int? id) {
    if (id == null) return null;
    for (final BranchSummary branch in branches) {
      if (branch.id == id) return branch;
    }
    return null;
  }

  DepositSchemeSummary? schemeById(int? id) {
    if (id == null) return null;
    for (final DepositSchemeSummary scheme in schemes) {
      if (scheme.id == id) return scheme;
    }
    return null;
  }

  AgentRankSummary? rankById(int? id) {
    if (id == null) return null;
    for (final AgentRankSummary rank in ranks) {
      if (rank.id == id) return rank;
    }
    return null;
  }
}
