import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/lookups/data/models/agent_rank_model.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/lookups/data/models/deposit_scheme_model.dart';
import 'package:multicred_agent/features/lookups/data/models/lookups_bundle_model.dart';
import 'package:multicred_agent/features/lookups/data/repositories/lookups_repository.dart';

/// Cached bootstrap bundle (branches, deposit schemes, ranks).
/// `keepAlive` - refreshed explicitly, never auto-disposed.
final lookupsBootstrapProvider = FutureProvider<LookupsBundle>((ref) {
  return ref.watch(lookupsRepositoryProvider).fetchBootstrap();
});

/// Ranks the current agent is allowed to assign to a downline:
/// strictly `rank.level <= currentAgent.rank.level`.
final assignableRanksProvider = Provider<List<AgentRankSummary>>((ref) {
  final AsyncValue<LookupsBundle> bundle = ref.watch(lookupsBootstrapProvider);
  final AgentUser? agent = ref.watch(authNotifierProvider).valueOrNull;

  final List<AgentRankSummary> ranks =
      bundle.valueOrNull?.ranks ?? const <AgentRankSummary>[];
  if (agent == null) return const <AgentRankSummary>[];

  final int maxLevel = agent.rank.level;
  final List<AgentRankSummary> assignable = ranks
      .where((AgentRankSummary rank) => rank.level <= maxLevel)
      .toList()
    ..sort((AgentRankSummary a, AgentRankSummary b) =>
        a.level.compareTo(b.level));
  return assignable;
});

/// Convenience: branches list (empty until bootstrap resolves).
final branchesProvider = Provider<List<BranchSummary>>((ref) =>
    ref.watch(lookupsBootstrapProvider).valueOrNull?.branches ??
    const <BranchSummary>[]);

/// Convenience: deposit schemes list (empty until bootstrap resolves).
final depositSchemesProvider = Provider<List<DepositSchemeSummary>>((ref) =>
    ref.watch(lookupsBootstrapProvider).valueOrNull?.schemes ??
    const <DepositSchemeSummary>[]);
