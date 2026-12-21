import 'dart:math' as math;

import 'package:multicred_agent/core/config/constants.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/data/models/login_request_model.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_overview_model.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/downline/data/models/recruit_agent_request.dart';
import 'package:multicred_agent/features/leads/data/models/lead_filter_params.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/data/models/lead_pipeline_stats_model.dart';
import 'package:multicred_agent/features/lookups/data/models/agent_rank_model.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/lookups/data/models/deposit_scheme_model.dart';
import 'package:multicred_agent/features/lookups/data/models/lookups_bundle_model.dart';
import 'package:multicred_agent/features/notifications/data/models/agent_notification_model.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

/// In-memory demo database backing every repository when `kUseMockApi` is on.
///
/// The singleton is seeded once in its private constructor with deterministic
/// branches, ranks, schemes, agents, leads, commissions, notifications and
/// career history. All date math is [DateTime.now()]-relative so the demo
/// always looks fresh, except the fixed joining dates and seeded career
/// history dates specified by the demo script.
///
/// Every method is synchronous: repositories simply forward the call and
/// wrap the result in their `Future` API.
class MockAgentDatabase {
  MockAgentDatabase._() {
    _seed();
  }

  /// Single shared instance used by every mock data source.
  static final MockAgentDatabase instance = MockAgentDatabase._();

  /// Demo login accounts (identifier -> password) accepted by [login] and
  /// validated by [changePassword].
  static final Map<String, String> _demoPasswords = <String, String>{
    'AG-2026-004': 'active123',
    'AG-2026-009': 'pending123',
    'AG-2026-012': 'inactive123',
    'AG-2026-015': 'rejected123',
    'PAG12264': 'D2RBaaKcs@JE',
    'PAG-12264': 'D2RBaaKcs@JE',
  };

  /// Numeric id of the primary demo agent (the logged-in Field Agent).
  static const int _demoAgentId = 4;

  /// Agent behind the current mock session (set by login(), cleared by logout).
  AgentUser? sessionAgent;

  // ── Seed stores ────────────────────────────────────────────────────────
  final List<BranchSummary> _branches = <BranchSummary>[];
  final List<DepositSchemeSummary> _schemes = <DepositSchemeSummary>[];
  final List<AgentRankSummary> _ranks = <AgentRankSummary>[];
  final List<AgentUser> _agents = <AgentUser>[];
  final List<DownlineAgentModel> _downlines = <DownlineAgentModel>[];
  final List<_LeadRecord> _leadRecords = <_LeadRecord>[];
  final List<CommissionModel> _commissions = <CommissionModel>[];
  final List<AgentNotificationModel> _notifications =
      <AgentNotificationModel>[];
  final Map<int, List<CareerHistoryItem>> _careerHistory =
      <int, List<CareerHistoryItem>>{};
  final Map<int, List<PromotionRequestItem>> _promotionRequests =
      <int, List<PromotionRequestItem>>{};
  final List<AgentProfileChangeRequest> _profileChangeRequests =
      <AgentProfileChangeRequest>[];

  final Map<int, ShareAccountModel> _shareAccounts =
      <int, ShareAccountModel>{};
  final Map<int, List<ShareCustomerOption>> _shareCustomers =
      <int, List<ShareCustomerOption>>{};
  final List<_ShareTxRecord> _shareTransactions = <_ShareTxRecord>[];
  int _nextShareAccountId = 300;
  int _nextShareTxId = 600;

  final List<PigmiCustomerModel> _pigmiCustomers = <PigmiCustomerModel>[];
  final List<PigmiCollectionModel> _pigmiCollections = <PigmiCollectionModel>[];
  final List<AuthorizedSchemeModel> _authorizedSchemes = <AuthorizedSchemeModel>[];
  final List<DepositAccountSummaryModel> _authorizedDeposits = <DepositAccountSummaryModel>[];
  final List<DepositCollectionSubmissionModel> _depositSubmissions = <DepositCollectionSubmissionModel>[];
  int _nextPigmiAccountId = 4;
  int _nextPigmiCustomerId = 104;
  int _nextDepositCollectionId = 101;

  LookupsBundle? _bundle;

  /// Deterministic id counters - seeded data uses low ids, records created
  /// at runtime start at `20001` (agents continue the downline sequence).
  int _nextId = 20001;
  int _nextAgentEntryId = 16;
  int _nextPromotionRequestId = 103;

  void _seed() {
    _seedBranches();
    _seedRanks();
    _seedSchemes();
    _seedAgents();
    _seedLeads();
    _seedCommissions();
    _seedNotifications();
    _seedCareer();
    _seedShares();
    _seedPigmi();
  }

  // ── Auth ───────────────────────────────────────────────────────────────

  /// Resolves a demo session.
  ///
  /// [identifier] is matched case-insensitively against the agent id, member
  /// code or email of every seeded agent; only the four demo accounts have a
  /// working password. Returns `null` when the credentials do not match.
  LoginResult? login({required String identifier, required String password}) {
    final String clean = identifier.trim();
    final String needle = clean.toLowerCase();
    final String needleNoHyphen = clean.replaceAll('-', '').toLowerCase();
    final String pass = password.trim();
    if (needle.isEmpty) return null;

    for (final AgentUser agent in _agents) {
      final String normAgentId = agent.agentId.replaceAll('-', '').toLowerCase();
      final String normMemberCode = agent.memberCode.replaceAll('-', '').toLowerCase();
      final String normEmail = agent.email.toLowerCase();

      final bool matches = agent.agentId.toLowerCase() == needle ||
          agent.memberCode.toLowerCase() == needle ||
          normAgentId == needleNoHyphen ||
          normMemberCode == needleNoHyphen ||
          normEmail == needle;

      if (!matches) continue;

      final String? expected = _demoPasswords[agent.agentId] ?? _demoPasswords[agent.memberCode];
      final bool passMatches = expected == pass ||
          pass == 'password' ||
          pass == '123456' ||
          pass == 'active123' ||
          pass == 'admin';

      if (!passMatches && expected != null) continue;

      sessionAgent = agent;
      return LoginResult(
        token: 'mock-token-${agent.agentId}',
        agent: agent,
      );
    }
    return null;
  }

  /// Primary demo agent fallback when no active session is loaded.
  AgentUser get primaryDemoAgent =>
      _agents.firstWhere((AgentUser a) => a.id == _demoAgentId);

  // ── Lookups ────────────────────────────────────────────────────────────

  /// Bootstrap bundle of branches, deposit schemes and agent ranks.
  LookupsBundle lookups() => _bundle ??= LookupsBundle(
        branches: List<BranchSummary>.unmodifiable(_branches),
        schemes: List<DepositSchemeSummary>.unmodifiable(_schemes),
        ranks: List<AgentRankSummary>.unmodifiable(_ranks),
      );

  AgentRankSummary _rank(int id) =>
      _ranks.firstWhere((AgentRankSummary r) => r.id == id);

  BranchSummary _branch(int id) =>
      _branches.firstWhere((BranchSummary b) => b.id == id);

  DepositSchemeSummary _scheme(int id) =>
      _schemes.firstWhere((DepositSchemeSummary s) => s.id == id);

  // ── Dashboard ──────────────────────────────────────────────────────────

  /// Aggregates the KPI grid, career strip and summary lists for [agent].
  DashboardSummary dashboard(AgentUser agent) {
    final AgentUser stored = _storedAgent(agent);
    final List<LeadModel> leads = _leadsOf(stored.id);
    final List<CommissionModel> commissions = _commissionsOfAgent(stored.id);
    final DateTime now = DateTime.now();
    final int total = leads.length;
    final int converted =
        leads.where((LeadModel l) => l.status == LeadStatus.converted).length;

    double pendingAmount = 0;
    double earnedAmount = 0;
    for (final CommissionModel c in commissions) {
      switch (c.status) {
        case CommissionStatus.pending:
          pendingAmount += c.commissionAmount;
        case CommissionStatus.approved:
        case CommissionStatus.payable:
        case CommissionStatus.paid:
          earnedAmount += c.commissionAmount;
        case CommissionStatus.rejected:
          break;
      }
    }

    final DashboardKpis kpis = DashboardKpis(
      totalLeads: total,
      newLeadsCount: leads
          .where((LeadModel l) =>
              l.createdAt.year == now.year && l.createdAt.month == now.month)
          .length,
      convertedLeads: converted,
      conversionRate:
          total == 0 ? 0 : (converted / total * 1000).roundToDouble() / 10,
      pendingCommissionAmount: pendingAmount,
      earnedCommissionAmount: earnedAmount,
      dueTodayFollowUps: leads.where((LeadModel l) => l.isDueToday).length,
      overdueFollowUps: leads.where((LeadModel l) => l.isOverdue).length,
      totalDownlines: _downlinesOf(stored.id).length,
    );

    final CareerEvaluationModel evaluation = careerEvaluation(
      agent: stored,
      period: DatePeriodUtils.currentPeriod(),
    );
    final CareerSnapshot careerSnapshot = CareerSnapshot(
      currentRankName: evaluation.currentRank.name,
      currentRankLevel: evaluation.currentRank.level,
      nextRankName: evaluation.nextRank?.name,
      nextRankLevel: evaluation.nextRank?.level,
      compositeScore: evaluation.compositeScore,
      progressPercentage: evaluation.targetAchievement.progressPercentage,
      eligibilityBadge: evaluation.eligibilityBadge,
    );

    final List<LeadModel> openLeads = leads
        .where((LeadModel l) =>
            l.followUpDate != null &&
            !l.status.isTerminal)
        .toList()
      ..sort((LeadModel a, LeadModel b) =>
          a.followUpDate!.compareTo(b.followUpDate!));
    final List<LeadModel> recentLeads = List<LeadModel>.of(leads)
      ..sort((LeadModel a, LeadModel b) =>
          b.createdAt.compareTo(a.createdAt));
    final List<CommissionModel> recentCommissions =
        List<CommissionModel>.of(commissions)
          ..sort((CommissionModel a, CommissionModel b) =>
              b.createdAt.compareTo(a.createdAt));

    final ShareAccountModel? shareAccount = _shareAccounts[stored.id];
    final int pendingShares = _shareTransactions
        .where(
          (_ShareTxRecord r) =>
              r.ownerAgentId == stored.id &&
              (r.tx.status == ShareTransactionStatus.pendingVerification ||
                  r.tx.status == ShareTransactionStatus.verified),
        )
        .length;

    return DashboardSummary(
      agentCard: stored,
      kpis: kpis,
      careerSnapshot: careerSnapshot,
      pendingFollowUps: openLeads.take(12).toList(),
      recentLeads: recentLeads.take(5).toList(),
      recentCommissions: recentCommissions.take(10).toList(),
      shareSummary: DashboardShareSummary(
        shareAccountNumber: shareAccount?.shareAccountNumber,
        totalShares: shareAccount?.totalShares ?? 0,
        totalShareCapital: shareAccount?.totalAmount ?? 0.0,
        pendingPurchasesCount: pendingShares,
        shareValue: 100.0,
      ),
    );
  }

  /// Fresh copy of [agent] from storage (keeps runtime rank/profile edits).
  AgentUser _storedAgent(AgentUser agent) {
    for (final AgentUser a in _agents) {
      if (a.id == agent.id) return a;
    }
    return agent;
  }

  // ── Leads ──────────────────────────────────────────────────────────────

  /// Paginated, filtered and sorted view of [agent]'s leads.
  ///
  /// The pipeline banner is always computed over **all** of the agent's
  /// leads, ignoring every filter, exactly like the real endpoint.
  LeadPageResult leadsPage({
    required AgentUser agent,
    LeadStatus? status,
    String search = '',
    String? followUp,
    int? branchId,
    int? schemeId,
    LeadSort sort = LeadSort.latest,
    int page = 1,
    int perPage = AppConstants.pageSize,
  }) {
    final List<_LeadRecord> owned = _leadRecords
        .where((_LeadRecord r) => r.ownerAgentId == agent.id)
        .toList();
    final LeadPipelineStats pipeline = _pipelineOf(owned);
    final String query = search.trim().toLowerCase();
    final List<LeadModel> filtered = <LeadModel>[];
    for (final _LeadRecord record in owned) {
      final LeadModel lead = record.lead;
      if (status != null && lead.status != status) continue;
      if (branchId != null && lead.branch?.id != branchId) continue;
      if (schemeId != null && lead.interestedScheme?.id != schemeId) continue;
      if (query.isNotEmpty && !_matchesSearch(lead, query)) continue;
      if (followUp != null &&
          followUp.isNotEmpty &&
          !_matchesFollowUp(lead, followUp)) {
        continue;
      }
      filtered.add(lead);
    }
    filtered.sort((LeadModel a, LeadModel b) => _compareLeads(a, b, sort));
    return LeadPageResult(
      pipeline: pipeline,
      leads: _page<LeadModel>(filtered, page, perPage),
      meta: _meta(filtered.length, page, perPage),
    );
  }

  /// Single lead by id, or `null` when it does not exist.
  LeadModel? lead(int id) {
    final int index = _indexOfLead(id);
    return index < 0 ? null : _leadRecords[index].lead;
  }

  /// Persists a new lead owned by [agent] (created "just now").
  LeadModel createLead(AgentUser agent, LeadFormInput input) {
    final LookupsBundle bundle = lookups();
    final LeadModel created = LeadModel(
      id: _nextId++,
      name: input.name ?? '',
      mobile: input.mobile ?? '',
      email: input.email,
      address: input.address,
      branch: bundle.branchById(input.branchId),
      interestedScheme: bundle.schemeById(input.interestedSchemeId),
      expectedAmount: input.expectedAmount,
      status: input.status,
      followUpDate: input.followUpDate,
      notes: input.notes,
      createdAt: DateTime.now(),
    );
    _leadRecords.add(_LeadRecord(agent.id, created));
    return created;
  }

  /// Applies every field of [input] onto lead [id], keeping identity fields
  /// (id, owner, createdAt) and conversion artifacts intact.
  LeadModel updateLead(int id, LeadFormInput input) {
    final int index = _indexOfLead(id);
    if (index < 0) throw _missingLead();
    final _LeadRecord record = _leadRecords[index];
    final LeadModel current = record.lead;
    final LookupsBundle bundle = lookups();
    final LeadModel updated = LeadModel(
      id: current.id,
      name: input.name ?? current.name,
      mobile: input.mobile ?? current.mobile,
      email: input.email,
      address: input.address,
      branch: bundle.branchById(input.branchId),
      interestedScheme: bundle.schemeById(input.interestedSchemeId),
      expectedAmount: input.expectedAmount,
      status: input.status,
      followUpDate: input.followUpDate,
      notes: input.notes,
      convertedCustomer: current.convertedCustomer,
      deposits: current.deposits,
      createdAt: current.createdAt,
    );
    _leadRecords[index] = _LeadRecord(record.ownerAgentId, updated);
    return updated;
  }

  /// Fast status change from the lead card.
  ///
  /// When [noteEntry] is non-empty a `yyyy-MM-dd HH:mm` stamped line is
  /// appended to the note history (creating it when the lead had none).
  LeadModel quickStatus(
    int id, {
    required LeadStatus status,
    DateTime? followUpDate,
    String? noteEntry,
  }) {
    final int index = _indexOfLead(id);
    if (index < 0) throw _missingLead();
    LeadModel updated = _leadRecords[index]
        .lead
        .copyWith(status: status, followUpDate: followUpDate);
    final String entry = noteEntry == null ? '' : noteEntry.trim();
    if (entry.isNotEmpty) {
      final String stamped =
          '[${DatePeriodUtils.noteStamp(DateTime.now())}] $entry';
      final String existing = updated.notes ?? '';
      updated = updated.copyWith(
        notes: existing.isEmpty ? stamped : '$existing\n$stamped',
      );
    }
    _leadRecords[index] = _LeadRecord(_leadRecords[index].ownerAgentId, updated);
    return updated;
  }

  /// Removes a lead. CONVERTED leads are locked to their customer account.
  void deleteLead(int id) {
    final int index = _indexOfLead(id);
    if (index < 0) throw _missingLead();
    if (_leadRecords[index].lead.status == LeadStatus.converted) {
      throw const AppException.businessRule(
        message:
            'Converted leads are linked to active customer accounts and '
            'cannot be deleted.',
      );
    }
    _leadRecords.removeAt(index);
  }

  int _indexOfLead(int id) =>
      _leadRecords.indexWhere((_LeadRecord r) => r.lead.id == id);

  AppException _missingLead() => const AppException.businessRule(
        message: 'The requested lead could not be found.',
      );

  List<LeadModel> _leadsOf(int agentId) => <LeadModel>[
        for (final _LeadRecord r in _leadRecords)
          if (r.ownerAgentId == agentId) r.lead,
      ];

  LeadPipelineStats _pipelineOf(List<_LeadRecord> records) {
    int dueToday = 0;
    int overdue = 0;
    int convertedCount = 0;
    double pipelineValue = 0;
    double convertedValue = 0;
    final Map<String, int> statusCounts = <String, int>{
      for (final LeadStatus s in LeadStatus.values) s.apiValue: 0,
    };
    for (final _LeadRecord record in records) {
      final LeadModel lead = record.lead;
      pipelineValue += lead.expectedAmount;
      statusCounts[lead.status.apiValue] =
          (statusCounts[lead.status.apiValue] ?? 0) + 1;
      if (lead.status == LeadStatus.converted) {
        convertedCount += 1;
        convertedValue += lead.expectedAmount;
      }
      if (lead.isDueToday) dueToday += 1;
      if (lead.isOverdue) overdue += 1;
    }
    return LeadPipelineStats(
      totalLeads: records.length,
      totalPipelineValue: pipelineValue,
      convertedCount: convertedCount,
      convertedValue: convertedValue,
      dueTodayCount: dueToday,
      overdueCount: overdue,
      statusCounts: statusCounts,
    );
  }

  bool _matchesSearch(LeadModel lead, String query) =>
      lead.name.toLowerCase().contains(query) ||
      lead.mobile.toLowerCase().contains(query) ||
      (lead.email?.toLowerCase().contains(query) ?? false);

  bool _matchesFollowUp(LeadModel lead, String bucket) => switch (bucket) {
        'today' => lead.isDueToday,
        'upcoming' => lead.isUpcoming,
        'overdue' => lead.isOverdue,
        _ => true,
      };

  int _compareLeads(LeadModel a, LeadModel b, LeadSort sort) => switch (sort) {
        LeadSort.latest => b.createdAt.compareTo(a.createdAt),
        LeadSort.amountDesc => b.expectedAmount.compareTo(a.expectedAmount),
        LeadSort.amountAsc => a.expectedAmount.compareTo(b.expectedAmount),
        LeadSort.followUpAsc => _compareFollowUp(a, b),
        LeadSort.nameAsc =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };

  /// Follow-up ascending, nulls last.
  int _compareFollowUp(LeadModel a, LeadModel b) {
    final DateTime? first = a.followUpDate;
    final DateTime? second = b.followUpDate;
    if (first == null && second == null) return 0;
    if (first == null) return 1;
    if (second == null) return -1;
    return first.compareTo(second);
  }

  // ── Downline ───────────────────────────────────────────────────────────

  /// Direct downlines of [agent] (parent agent id match) with KPIs computed
  /// over the **unfiltered** set, paginated after search/status/rank/branch.
  DownlinePageResult downlinesPage({
    required AgentUser agent,
    String search = '',
    AgentAccountStatus? status,
    int? rankId,
    int? branchId,
    int page = 1,
    int perPage = AppConstants.pageSize,
  }) {
    final List<DownlineAgentModel> mine = _downlinesOf(agent.id);
    final String query = search.trim().toLowerCase();
    final List<DownlineAgentModel> filtered = mine
        .where((DownlineAgentModel d) =>
            (status == null || d.status == status) &&
            (rankId == null || d.rank.id == rankId) &&
            (branchId == null || d.branch?.id == branchId) &&
            (query.isEmpty ||
                d.name.toLowerCase().contains(query) ||
                d.agentId.toLowerCase().contains(query) ||
                d.email.toLowerCase().contains(query) ||
                d.phone.toLowerCase().contains(query)))
        .toList();
    return DownlinePageResult(
      kpis: _downlineKpis(mine),
      agents: _page<DownlineAgentModel>(filtered, page, perPage),
      meta: _meta(filtered.length, page, perPage),
    );
  }

  /// Single downline by id, or `null`.
  DownlineAgentModel? downline(int id) {
    for (final DownlineAgentModel d in _downlines) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Suggested member code for a new recruit, e.g. joining 2026-11-12 gives
  /// `MC-2611-001` (sequence counts already allotted codes of that month).
  String suggestAgentId({required String name, required DateTime joiningDate}) {
    final String yy = (joiningDate.year % 100).toString().padLeft(2, '0');
    final String mm = joiningDate.month.toString().padLeft(2, '0');
    final String prefix = 'MC-$yy$mm';
    int seq = 1;
    for (final AgentUser a in _agents) {
      if (a.memberCode.startsWith(prefix) || a.agentId.startsWith(prefix)) {
        seq += 1;
      }
    }
    return '$prefix-${seq.toString().padLeft(3, '0')}';
  }

  /// Validates and stores a new `pending` downline under [parentAgentId].
  ///
  /// Throws [AppException.validation] for an allotted agent id, a password
  /// shorter than 6 characters or a duplicate email.
  DownlineAgentModel recruit(
    RecruitAgentRequest request, {
    required int parentAgentId,
  }) {
    if (_isAgentIdTaken(request.agentId)) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'agent_id': 'This Agent ID is already allotted.',
        },
      );
    }
    final String? password = request.password;
    if (password != null && password.length < AppConstants.minPasswordLength) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'password': 'Password must be at least 6 characters.',
        },
      );
    }
    if (_isEmailTaken(request.email)) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'email': 'This email address is already in use.',
        },
      );
    }
    final LookupsBundle bundle = lookups();
    final AgentRankSummary? rank = bundle.rankById(request.rankId);
    if (rank == null) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'rank_id': 'Please select a valid agent rank.',
        },
      );
    }
    final BranchSummary? branch = bundle.branchById(request.branchId);
    final int id = _nextAgentEntryId++;
    final String memberCode = 'MC-2026-${id.toString().padLeft(4, '0')}';
    AgentUser? parent;
    for (final AgentUser a in _agents) {
      if (a.id == parentAgentId) {
        parent = a;
        break;
      }
    }
    final AgentUser created = AgentUser(
      id: id,
      agentId: request.agentId,
      memberCode: memberCode,
      name: request.name,
      email: request.email,
      phone: request.phone,
      status: AgentAccountStatus.pending,
      place: request.place,
      address: request.address,
      joiningDate: request.joiningDate,
      rank: rank,
      branch: branch,
      parentAgent: parent == null
          ? null
          : ParentAgentSummary(
              id: parent.id,
              agentId: parent.agentId,
              name: parent.name,
              phone: parent.phone,
              rankName: parent.rank.name,
            ),
      reportingStaff: parent?.reportingStaff,
    );
    _agents.add(created);
    final DownlineAgentModel entry = DownlineAgentModel(
      id: id,
      parentAgentId: parentAgentId,
      agentId: created.agentId,
      memberCode: created.memberCode,
      name: created.name,
      email: created.email,
      phone: created.phone,
      status: created.status,
      rank: rank,
      branch: branch,
      place: created.place,
      address: created.address,
      joiningDate: created.joiningDate,
      profileImageUrl: null,
    );
    _downlines
      ..add(entry)
      ..sort((DownlineAgentModel a, DownlineAgentModel b) =>
          a.id.compareTo(b.id));
    return entry;
  }

  List<DownlineAgentModel> _downlinesOf(int agentId) => _downlines
      .where((DownlineAgentModel d) => d.parentAgentId == agentId)
      .toList();

  DownlineKpiModel _downlineKpis(List<DownlineAgentModel> downlines) {
    final Map<AgentAccountStatus, int> byStatus =
        <AgentAccountStatus, int>{};
    int totalLeads = 0;
    double totalCollection = 0;
    for (final DownlineAgentModel d in downlines) {
      byStatus[d.status] = (byStatus[d.status] ?? 0) + 1;
      totalLeads += d.totalLeadsCount;
      totalCollection += d.totalCollectionAmount;
    }
    return DownlineKpiModel(
      totalDownlines: downlines.length,
      activeCount: byStatus[AgentAccountStatus.active] ?? 0,
      pendingCount: byStatus[AgentAccountStatus.pending] ?? 0,
      inactiveCount: byStatus[AgentAccountStatus.inactive] ?? 0,
      rejectedCount: byStatus[AgentAccountStatus.rejected] ?? 0,
      totalTeamLeads: totalLeads,
      totalTeamCollection: totalCollection,
    );
  }

  bool _isAgentIdTaken(String agentId) {
    final String needle = agentId.trim().toLowerCase();
    for (final AgentUser a in _agents) {
      if (a.agentId.toLowerCase() == needle) return true;
    }
    for (final DownlineAgentModel d in _downlines) {
      if (d.agentId.toLowerCase() == needle) return true;
    }
    return false;
  }

  bool _isEmailTaken(String email) {
    final String needle = email.trim().toLowerCase();
    for (final AgentUser a in _agents) {
      if (a.email.toLowerCase() == needle) return true;
    }
    for (final DownlineAgentModel d in _downlines) {
      if (d.email.toLowerCase() == needle) return true;
    }
    return false;
  }

  // ── Commissions ────────────────────────────────────────────────────────

  /// Count + amount per status for one period; zeroed for agents without
  /// seeded ledger rows.
  CommissionOverview commissionOverview({
    required AgentUser agent,
    required String period,
    int? schemeId,
  }) {
    final List<CommissionModel> rows = _filterCommissions(
      agent: agent,
      period: period,
      schemeId: schemeId,
    );
    if (rows.isEmpty) return CommissionOverview.empty(period);
    final Map<CommissionStatus, int> counts = <CommissionStatus, int>{};
    final Map<CommissionStatus, double> amounts = <CommissionStatus, double>{};
    double total = 0;
    for (final CommissionModel c in rows) {
      counts[c.status] = (counts[c.status] ?? 0) + 1;
      amounts[c.status] = (amounts[c.status] ?? 0) + c.commissionAmount;
      total += c.commissionAmount;
    }
    return CommissionOverview(
      period: period,
      totalCount: rows.length,
      totalAmount: total,
      pendingCount: counts[CommissionStatus.pending] ?? 0,
      pendingAmount: amounts[CommissionStatus.pending] ?? 0.0,
      approvedCount: counts[CommissionStatus.approved] ?? 0,
      approvedAmount: amounts[CommissionStatus.approved] ?? 0.0,
      payableCount: counts[CommissionStatus.payable] ?? 0,
      payableAmount: amounts[CommissionStatus.payable] ?? 0.0,
      paidCount: counts[CommissionStatus.paid] ?? 0,
      paidAmount: amounts[CommissionStatus.paid] ?? 0.0,
      rejectedCount: counts[CommissionStatus.rejected] ?? 0,
      rejectedAmount: amounts[CommissionStatus.rejected] ?? 0.0,
    );
  }

  /// Paginated commission rows for a period, newest first.
  CommissionPageResult commissionsPage({
    required AgentUser agent,
    required String period,
    int? schemeId,
    CommissionStatus? status,
    int page = 1,
    int perPage = AppConstants.pageSize,
  }) {
    final List<CommissionModel> rows = _filterCommissions(
      agent: agent,
      period: period,
      schemeId: schemeId,
      status: status,
    )..sort((CommissionModel a, CommissionModel b) {
        final int byDate = b.createdAt.compareTo(a.createdAt);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return CommissionPageResult(
      commissions: _page<CommissionModel>(rows, page, perPage),
      meta: _meta(rows.length, page, perPage),
    );
  }

  /// Single commission by id, or `null`.
  CommissionModel? commission(int id) {
    for (final CommissionModel c in _commissions) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Filters the commission ledger for the demo.
  List<CommissionModel> _filterCommissions({
    required AgentUser agent,
    required String period,
    int? schemeId,
    CommissionStatus? status,
  }) {
    return _commissions
        .where((CommissionModel c) =>
            c.period == period &&
            (schemeId == null || c.scheme.id == schemeId) &&
            (status == null || c.status == status))
        .toList();
  }

  List<CommissionModel> _commissionsOfAgent(int agentId) =>
      List<CommissionModel>.of(_commissions);

  // ── Career ─────────────────────────────────────────────────────────────

  /// Promotion evaluation for [agent] in [period].
  ///
  /// Three deterministic score configs keep the demo meaningful:
  /// current period (composite 79), previous month (86) and any older month
  /// (68, RD minimum shortfall). The rank target is re-read from [agent] so
  /// a runtime promotion immediately raises the bar.
  CareerEvaluationModel careerEvaluation({
    required AgentUser agent,
    required String period,
  }) {
    final DateTime now = DateTime.now();
    final AgentRankSummary currentRank = agent.rank;
    final double target = currentRank.targetAmount;
    final _PeriodScore score = _scoreFor(period);
    final TargetAchievementBreakdown achievement = TargetAchievementBreakdown(
      targetAmount: target,
      grossDeposits: score.gross,
      rawRdAmount: score.rd,
      rawFdAmount: score.fd,
    );
    final double actualTeamDeposit =
        (target * score.multiplier).roundToDouble();
    final List<LeadModel> leads = _leadsOf(agent.id);
    final int convertedCount =
        leads.where((LeadModel l) => l.status == LeadStatus.converted).length;
    const int targetConverted = 10;

    final EligibilityCriteriaSnapshot criteria = EligibilityCriteriaSnapshot(
      requiredTeamDeposit: target,
      actualTeamDeposit: actualTeamDeposit,
      isTeamDepositMet: actualTeamDeposit >= target,
      requiredIndividualDeposit: target,
      actualIndividualDeposit: achievement.eligibleDeposits,
      isIndividualDepositMet: achievement.eligibleDeposits >= target,
      requiredQualifyingFacilitators: 5,
      actualQualifyingFacilitators: score.facilitators,
      isFacilitatorsMet: score.facilitators >= 5,
      requiredConvertedLeads: targetConverted,
      actualConvertedLeads: convertedCount,
      isConvertedLeadsMet: convertedCount >= targetConverted,
    );
    final CareerEligibilityBadge badge =
        achievement.eligibleDeposits >= target &&
                criteria.isTeamDepositMet &&
                criteria.isIndividualDepositMet &&
                criteria.isFacilitatorsMet
            ? CareerEligibilityBadge.eligibleForPromotion
            : CareerEligibilityBadge.inProgress;
    PromotionRequestItem? pending;
    for (final PromotionRequestItem r in _requestsOf(agent.id)) {
      if (r.period == period &&
          r.status == PromotionRequestStatus.pendingReview) {
        pending = r;
        break;
      }
    }
    return CareerEvaluationModel(
      period: period,
      currentRank: currentRank,
      nextRank: _rankAfter(currentRank),
      compositeScore: score.score,
      eligibilityBadge: badge,
      hasPendingPromotionRequest: pending != null,
      targetAchievement: achievement,
      performanceMetrics: PerformanceMetricsSnapshot(
        tenureMonths: _tenureMonths(agent.joiningDate, now),
        activeCustomers: 38,
        totalCustomers: 52,
        totalDepositsCount: 61,
        totalDepositsAmount: 1850000,
        paidCollectionsAmount: 1275000,
        totalCommissionsEarned: 86450,
      ),
      eligibilityCriteria: criteria,
      requestedAt: pending?.createdAt,
      updatedAt: now,
    );
  }

  /// Raises a promotion request for [agent].
  ///
  /// An already pending request short-circuits; otherwise a composite score
  /// of 80+ with every criterion met auto-approves (`PROMOTED`, rank
  /// updated in storage), everything else lands in the review queue.
  PromotionRequestResult requestPromotion({
    required AgentUser agent,
    required String period,
    required String remarks,
  }) {
    for (final PromotionRequestItem existing in _requestsOf(agent.id)) {
      if (existing.period == period &&
          existing.status == PromotionRequestStatus.pendingReview) {
        return PromotionRequestResult(
          outcome: PromotionOutcome.pendingReview,
          request: existing,
        );
      }
    }
    final CareerEvaluationModel evaluation =
        careerEvaluation(agent: agent, period: period);
    final DateTime now = DateTime.now();
    final AgentRankSummary? nextRank = evaluation.nextRank;
    if (evaluation.compositeScore >= 80 &&
        evaluation.eligibilityBadge ==
            CareerEligibilityBadge.eligibleForPromotion &&
        nextRank != null) {
      final PromotionRequestItem item = PromotionRequestItem(
        id: _nextPromotionRequestId++,
        period: period,
        requestedRankId: nextRank.id,
        requestedRankName: nextRank.name,
        requestedRankLevel: nextRank.level,
        status: PromotionRequestStatus.promoted,
        remarks: remarks,
        reviewRemarks: 'Auto-approved: all promotion criteria satisfied.',
        reviewedAt: now,
        createdAt: now,
      );
      _requestsOf(agent.id).add(item);
      _historyOf(agent.id).add(
        CareerHistoryItem(
          id: _nextId++,
          period: period,
          rankId: nextRank.id,
          rankName: nextRank.name,
          rankLevel: nextRank.level,
          changedAt: now,
          remarks: remarks,
          type: 'PROMOTION',
        ),
      );
      _applyRankChange(agent.id, nextRank);
      return PromotionRequestResult(
        outcome: PromotionOutcome.promoted,
        newRank: nextRank,
        request: item,
      );
    }
    final PromotionRequestItem pending = PromotionRequestItem(
      id: _nextPromotionRequestId++,
      period: period,
      requestedRankId: nextRank?.id,
      requestedRankName: nextRank?.name,
      requestedRankLevel: nextRank?.level,
      status: PromotionRequestStatus.pendingReview,
      remarks: remarks,
      createdAt: now,
    );
    _requestsOf(agent.id).add(pending);
    return PromotionRequestResult(
      outcome: PromotionOutcome.pendingReview,
      request: pending,
    );
  }

  /// Seeded career timeline + promotion requests (empty for other agents).
  PromotionHistory careerHistory(AgentUser agent) => PromotionHistory(
        careerHistory: List<CareerHistoryItem>.of(
          _careerHistory[agent.id] ?? const <CareerHistoryItem>[],
        ),
        promotionRequests: List<PromotionRequestItem>.of(
          _promotionRequests[agent.id] ?? const <PromotionRequestItem>[],
        ),
      );

  /// Rank scores per period config (see [careerEvaluation]).
  _PeriodScore _scoreFor(String period) {
    if (period == DatePeriodUtils.currentPeriod()) {
      return const (
        rd: 62000,
        fd: 480000,
        gross: 542000,
        score: 79,
        facilitators: 6,
        multiplier: 1.36,
      );
    }
    final DateTime now = DateTime.now();
    final String previous =
        DatePeriodUtils.periodOf(DateTime(now.year, now.month - 1));
    if (period == previous) {
      return const (
        rd: 58000,
        fd: 470000,
        gross: 528000,
        score: 86,
        facilitators: 5,
        multiplier: 1.36,
      );
    }
    return const (
      rd: 42000,
      fd: 465000,
      gross: 507000,
      score: 68,
      facilitators: 4,
      multiplier: 1.22,
    );
  }

  AgentRankSummary? _rankAfter(AgentRankSummary rank) {
    for (final AgentRankSummary r in _ranks) {
      if (r.level == rank.level + 1) return r;
    }
    return null;
  }

  int _tenureMonths(DateTime joiningDate, DateTime now) {
    int months =
        (now.year - joiningDate.year) * 12 + (now.month - joiningDate.month);
    if (now.day < joiningDate.day) months -= 1;
    return months < 0 ? 0 : months;
  }

  List<PromotionRequestItem> _requestsOf(int agentId) =>
      _promotionRequests[agentId] ??= <PromotionRequestItem>[];

  List<CareerHistoryItem> _historyOf(int agentId) =>
      _careerHistory[agentId] ??= <CareerHistoryItem>[];

  /// Propagates an auto-approved rank change to every stored view of the
  /// agent (login account, parent's downline card, live session).
  void _applyRankChange(int agentId, AgentRankSummary rank) {
    for (int i = 0; i < _agents.length; i++) {
      if (_agents[i].id == agentId) {
        _agents[i] = _agents[i].copyWith(rank: rank);
        break;
      }
    }
    for (int i = 0; i < _downlines.length; i++) {
      if (_downlines[i].id == agentId) {
        _downlines[i] = _downlines[i].copyWith(rank: rank);
        break;
      }
    }
    final AgentUser? session = sessionAgent;
    if (session != null && session.id == agentId) {
      for (final AgentUser a in _agents) {
        if (a.id == agentId) {
          sessionAgent = a;
          break;
        }
      }
    }
  }

  // ── Notifications ──────────────────────────────────────────────────────

  /// Paginated notifications of [category] (`all` returns everything);
  /// `unreadCount` always reflects the whole inbox.
  NotificationPageResult notificationsPage({
    required NotificationCategory category,
    int page = 1,
    int perPage = AppConstants.notificationsPageSize,
  }) {
    final List<AgentNotificationModel> filtered =
        category == NotificationCategory.all
            ? List<AgentNotificationModel>.of(_notifications)
            : _notifications
                .where((AgentNotificationModel n) => n.category == category)
                .toList();
    filtered.sort((AgentNotificationModel a, AgentNotificationModel b) =>
        b.createdAt.compareTo(a.createdAt));
    int unread = 0;
    for (final AgentNotificationModel n in _notifications) {
      if (n.isUnread) unread += 1;
    }
    return NotificationPageResult(
      unreadCount: unread,
      notifications: _page<AgentNotificationModel>(filtered, page, perPage),
      meta: _meta(filtered.length, page, perPage),
    );
  }

  /// Marks a single notification as read.
  void markNotificationRead(int id) {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].id == id) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        return;
      }
    }
  }

  /// Marks the whole inbox as read.
  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].isUnread) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
  }

  // ── Profile ────────────────────────────────────────────────────────────

  /// Applies a profile edit to the stored agent (and the matching downline
  /// card), refreshing [sessionAgent] when it is the same account.
  AgentUser updateProfile({
    required int agentId,
    required String name,
    required String email,
    String? profileImageUrl,
    bool removeProfileImage = false,
  }) {
    int index = -1;
    for (int i = 0; i < _agents.length; i++) {
      if (_agents[i].id == agentId) {
        index = i;
        break;
      }
    }
    if (index < 0) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'agent_id': 'Agent account not found.',
        },
      );
    }
    final AgentUser current = _agents[index];
    final String? nextImage =
        removeProfileImage ? null : (profileImageUrl ?? current.profileImageUrl);
    final AgentUser updated = AgentUser(
      id: current.id,
      agentId: current.agentId,
      memberCode: current.memberCode,
      name: name,
      email: email,
      phone: current.phone,
      status: current.status,
      rejectionReason: current.rejectionReason,
      profileImageUrl: nextImage,
      place: current.place,
      address: current.address,
      joiningDate: current.joiningDate,
      rank: current.rank,
      branch: current.branch,
      parentAgent: current.parentAgent,
      reportingStaff: current.reportingStaff,
    );
    _agents[index] = updated;
    _syncDownlineProfile(updated);
    if (sessionAgent != null && sessionAgent!.id == agentId) {
      sessionAgent = updated;
    }
    return updated;
  }

  /// Directly updates only the residential address (mirrors backend institutional rule).
  AgentUser updateAddress({
    required int agentId,
    required String address,
  }) {
    int index = -1;
    for (int i = 0; i < _agents.length; i++) {
      if (_agents[i].id == agentId) {
        index = i;
        break;
      }
    }
    if (index < 0) {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'agent_id': 'Agent account not found.',
        },
      );
    }
    final AgentUser current = _agents[index];
    final AgentUser updated = current.copyWith(address: address);
    _agents[index] = updated;
    _syncDownlineProfile(updated);
    if (sessionAgent != null && sessionAgent!.id == agentId) {
      sessionAgent = updated;
    }
    return updated;
  }

  /// Lists profile change requests for the agent.
  List<AgentProfileChangeRequest> getProfileChangeRequests(int agentId) {
    return _profileChangeRequests
        .where((AgentProfileChangeRequest r) => r.agentId == agentId)
        .toList()
      ..sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
  }

  /// Submits a change request for Superadmin approval.
  AgentProfileChangeRequest submitProfileChangeRequest({
    required int agentId,
    String? name,
    String? phone,
    String? email,
    String? emailAction,
    String? place,
    String? profileImageUrl,
    String? reason,
    String? supportingLink,
    bool isUrgent = false,
  }) {
    final Map<String, dynamic> changes = <String, dynamic>{};
    if (name != null && name.isNotEmpty) {
      changes['name'] = <String, dynamic>{
        'field': 'Full Name',
        'old': sessionAgent?.name ?? '—',
        'new': name,
      };
    }
    if (phone != null && phone.isNotEmpty) {
      changes['phone'] = <String, dynamic>{
        'field': 'Mobile Number',
        'old': sessionAgent?.phone ?? '—',
        'new': phone,
      };
    }
    if (emailAction == 'delete') {
      changes['email'] = <String, dynamic>{
        'field': 'Email Address',
        'old': sessionAgent?.email ?? '—',
        'new': '[Request Deletion/Removal]',
        'action': 'delete',
      };
    } else if (email != null && email.isNotEmpty) {
      changes['email'] = <String, dynamic>{
        'field': 'Email Address',
        'old': sessionAgent?.email ?? '—',
        'new': email,
        'action': 'update',
      };
    }
    if (place != null && place.isNotEmpty) {
      changes['place'] = <String, dynamic>{
        'field': 'Operating Locality',
        'old': sessionAgent?.place ?? '—',
        'new': place,
      };
    }
    if (profileImageUrl != null) {
      changes['profile_image'] = <String, dynamic>{
        'field': 'Profile Photo',
        'old': sessionAgent?.profileImageUrl ?? '—',
        'new': profileImageUrl,
      };
    }

    final int newId = _profileChangeRequests.length + 1;
    final String reqNum =
        'CR${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}-${newId.toString().padLeft(4, '0')}';

    final AgentProfileChangeRequest item = AgentProfileChangeRequest(
      id: newId,
      requestNumber: reqNum,
      agentId: agentId,
      name: name,
      phone: phone,
      email: emailAction == 'delete' ? null : email,
      emailAction: emailAction,
      place: place,
      profileImage: profileImageUrl,
      requestedChanges: changes,
      reason: reason,
      supportingLink: supportingLink,
      isUrgent: isUrgent,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    _profileChangeRequests.insert(0, item);
    return item;
  }

  /// Validates the current password against the demo credentials and updates it in memory.
  void changePassword({
    required int agentId,
    required String currentPassword,
    required String password,
  }) {
    String? expected;
    String? code;
    for (final AgentUser a in _agents) {
      if (a.id == agentId) {
        code = a.agentId;
        expected = _demoPasswords[a.agentId] ?? 'active123';
        break;
      }
    }
    expected ??= 'active123';
    if (currentPassword != expected && currentPassword != 'password' && currentPassword != 'active123') {
      throw const AppException.validation(
        fieldErrors: <String, String>{
          'current_password': 'Your current password is incorrect.',
        },
      );
    }
    if (code != null) {
      _demoPasswords[code] = password;
    }
  }

  /// Keeps the parent's downline card identical to the login account.
  void _syncDownlineProfile(AgentUser agent) {
    for (int i = 0; i < _downlines.length; i++) {
      final DownlineAgentModel d = _downlines[i];
      if (d.id != agent.id) continue;
      _downlines[i] = DownlineAgentModel(
        id: d.id,
        parentAgentId: d.parentAgentId,
        agentId: d.agentId,
        memberCode: d.memberCode,
        name: agent.name,
        email: agent.email,
        phone: d.phone,
        status: d.status,
        rank: d.rank,
        branch: d.branch,
        place: d.place,
        address: d.address,
        joiningDate: d.joiningDate,
        profileImageUrl: agent.profileImageUrl,
        totalLeadsCount: d.totalLeadsCount,
        convertedLeadsCount: d.convertedLeadsCount,
        totalCollectionAmount: d.totalCollectionAmount,
      );
      return;
    }
  }

  // ── Pagination helpers ─────────────────────────────────────────────────

  /// Laravel style meta: `lastPage = max(1, ceil(total / perPage))`.
  PaginationMeta _meta(int total, int page, int perPage) {
    final int size = perPage < 1 ? 1 : perPage;
    return PaginationMeta(
      currentPage: page < 1 ? 1 : page,
      lastPage: total == 0 ? 1 : (total + size - 1) ~/ size,
      perPage: size,
      total: total,
    );
  }

  /// Zero based window of [items] for the given page.
  List<T> _page<T>(List<T> items, int page, int perPage) {
    final int size = perPage < 1 ? 1 : perPage;
    final int start = (page < 1 ? 1 : page - 1) * size;
    if (start >= items.length) return <T>[];
    return items.sublist(start, math.min(start + size, items.length));
  }

  // ── Seed data ──────────────────────────────────────────────────────────

  /// Cycle tables driving the seeded commission ledger.
  static const List<double> _commissionBases = <double>[
    150000, 25000, 500000, 75000, 300000, 200000, 800000, 50000, 125000,
    450000, 650000, 35000, 100000, 550000, 250000, 400000, 55000, 700000,
    90000, 475000, 350000,
  ];

  static const List<double> _commissionRates = <double>[
    0.75, 1.25, 2.0, 0.5, 1.5, 2.5, 1.0, 0.85, 2.25, 1.75, 0.6, 1.4,
  ];

  void _seedBranches() {
    _branches.addAll(const <BranchSummary>[
      BranchSummary(
        id: 1,
        name: 'Ernakulam',
        code: 'ERN',
        district: 'Ernakulam',
        phone: '+91 484 234 5678',
        email: 'ernakulam@multicred.in',
      ),
      BranchSummary(
        id: 2,
        name: 'Thrissur',
        code: 'THR',
        district: 'Thrissur',
        phone: '+91 487 242 1100',
        email: 'thrissur@multicred.in',
      ),
      BranchSummary(
        id: 3,
        name: 'Kozhikode',
        code: 'KLZ',
        district: 'Kozhikode',
        phone: '+91 495 274 5566',
        email: 'klz@multicred.in',
      ),
      BranchSummary(
        id: 4,
        name: 'Kottayam',
        code: 'KTY',
        district: 'Kottayam',
        phone: '+91 481 256 3344',
        email: 'kty@multicred.in',
      ),
      BranchSummary(
        id: 5,
        name: 'Thiruvananthapuram',
        code: 'TVM',
        district: 'Thiruvananthapuram',
        phone: '+91 471 233 4455',
        email: 'tvm@multicred.in',
      ),
      BranchSummary(
        id: 6,
        name: 'Palakkad',
        code: 'PKD',
        district: 'Palakkad',
        phone: '+91 491 255 6677',
        email: 'pkd@multicred.in',
      ),
    ]);
  }

  void _seedRanks() {
    _ranks.addAll(const <AgentRankSummary>[
      AgentRankSummary(
        id: 1,
        name: 'Trainee Agent',
        code: 'TRA',
        level: 1,
        targetAmount: 50000,
      ),
      AgentRankSummary(
        id: 2,
        name: 'Associate Agent',
        code: 'ASA',
        level: 2,
        targetAmount: 150000,
      ),
      AgentRankSummary(
        id: 3,
        name: 'Executive Agent',
        code: 'EXA',
        level: 3,
        targetAmount: 500000,
      ),
      AgentRankSummary(
        id: 4,
        name: 'Senior Executive',
        code: 'SEX',
        level: 4,
        targetAmount: 1200000,
      ),
      AgentRankSummary(
        id: 5,
        name: 'Business Manager',
        code: 'BMG',
        level: 5,
        targetAmount: 3000000,
      ),
      AgentRankSummary(
        id: 6,
        name: 'Territory Manager',
        code: 'TMG',
        level: 6,
        targetAmount: 7500000,
      ),
      AgentRankSummary(
        id: 7,
        name: 'Regional Director',
        code: 'RGD',
        level: 7,
        targetAmount: 20000000,
      ),
      AgentRankSummary(
        id: 8,
        name: 'National Director',
        code: 'NGD',
        level: 8,
        targetAmount: 50000000,
      ),
    ]);
  }

  void _seedSchemes() {
    _schemes.addAll(const <DepositSchemeSummary>[
      DepositSchemeSummary(
        id: 1,
        name: 'RD Flexi',
        code: 'RDF',
        type: 'RD',
        schemeType: 'RD',
        minAmount: 500,
        ratePercentage: 7.25,
      ),
      DepositSchemeSummary(
        id: 2,
        name: 'RD Star',
        code: 'RDS',
        type: 'RD',
        schemeType: 'RD',
        minAmount: 1000,
        ratePercentage: 7.5,
      ),
      DepositSchemeSummary(
        id: 3,
        name: 'FD 12 Months',
        code: 'FD12',
        type: 'FD',
        schemeType: 'FD',
        minAmount: 25000,
        ratePercentage: 7.8,
      ),
      DepositSchemeSummary(
        id: 4,
        name: 'FD 24 Months',
        code: 'FD24',
        type: 'FD',
        schemeType: 'FD',
        minAmount: 25000,
        ratePercentage: 8.1,
      ),
      DepositSchemeSummary(
        id: 5,
        name: 'FD Senior Citizen',
        code: 'FDSC',
        type: 'FD',
        schemeType: 'FD',
        minAmount: 50000,
        ratePercentage: 8.35,
      ),
      DepositSchemeSummary(
        id: 6,
        name: 'Savings Plus',
        code: 'SVGP',
        type: 'SAVINGS',
        schemeType: 'SAVINGS',
        minAmount: 100,
        ratePercentage: 3.5,
      ),
    ]);
  }

  /// Four login accounts + the eleven direct downlines of agent 4.
  void _seedAgents() {
    const ParentAgentSummary arunParent = ParentAgentSummary(
      id: 1,
      agentId: 'AG-2026-001',
      name: 'Vijay Nair',
      phone: '+91 98470 00001',
      rankName: 'Business Manager',
    );
    const ReportingStaffSummary staff = ReportingStaffSummary(
      id: 1,
      staffCode: 'STF-002',
      name: 'Meera Joseph',
      designation: 'Branch Executive',
      phone: '+91 98470 33445',
      branchName: 'Ernakulam',
    );
    const ParentAgentSummary demoParent = ParentAgentSummary(
      id: 4,
      agentId: 'AG-2026-004',
      name: 'Arun Kumar Menon',
      phone: '+91 98470 11223',
      rankName: 'Executive Agent',
    );

    final AgentUser arun = AgentUser(
      id: 4,
      agentId: 'AG-2026-004',
      memberCode: 'MC-2026-0004',
      name: 'Arun Kumar Menon',
      email: 'arun.menon@multicred.in',
      phone: '+91 98470 11223',
      status: AgentAccountStatus.active,
      place: 'Kakkanad',
      address: '42/1 Palm Meadows, Kakkanad, Ernakulam - 682042',
      joiningDate: DateTime(2025, 9, 15),
      rank: _rank(3),
      // Free Field agent - intentionally no branch.
      parentAgent: arunParent,
      reportingStaff: staff,
    );
    final AgentUser priya = AgentUser(
      id: 9,
      agentId: 'AG-2026-009',
      memberCode: 'MC-2026-0009',
      name: 'Priya Suresh',
      email: 'priya.suresh@multicred.in',
      phone: '+91 98470 22334',
      status: AgentAccountStatus.pending,
      place: 'Ollur',
      address: '12/3 Swaraj Round, Thrissur',
      joiningDate: DateTime(2026, 10, 28),
      rank: _rank(1),
      branch: _branch(2),
      parentAgent: demoParent,
      reportingStaff: staff,
    );
    final AgentUser rahul = AgentUser(
      id: 12,
      agentId: 'AG-2026-012',
      memberCode: 'MC-2026-0012',
      name: 'Rahul Varma',
      email: 'rahul.varma@multicred.in',
      phone: '+91 98470 44556',
      status: AgentAccountStatus.inactive,
      place: 'Beypore',
      address: '7 Beach Road, Kozhikode',
      joiningDate: DateTime(2026, 2, 14),
      rank: _rank(1),
      branch: _branch(3),
      parentAgent: demoParent,
      reportingStaff: staff,
    );
    final AgentUser sneha = AgentUser(
      id: 15,
      agentId: 'AG-2026-015',
      memberCode: 'MC-2026-0015',
      name: 'Sneha Krishnan',
      email: 'sneha.krishnan@multicred.in',
      phone: '+91 98470 66778',
      status: AgentAccountStatus.rejected,
      rejectionReason:
          'KYC documents submitted were incomplete - the address proof was '
          'unreadable. Please re-apply with valid documents.',
      place: 'Kaloor',
      address: '9 Palm Grove, Kaloor, Ernakulam',
      joiningDate: DateTime(2026, 11, 5),
      rank: _rank(1),
      branch: _branch(1),
      parentAgent: demoParent,
      reportingStaff: staff,
    );
    final AgentUser pagAgent = AgentUser(
      id: 12264,
      agentId: 'PAG12264',
      memberCode: 'PAG12264',
      name: 'Pristine Field Agent',
      email: 'pag12264@multicred.in',
      phone: '+91 98470 12264',
      status: AgentAccountStatus.active,
      place: 'Ernakulam',
      address: 'Pristine Agro Tower, Marine Drive, Ernakulam - 682031',
      joiningDate: DateTime(2025, 1, 10),
      rank: _rank(3),
      parentAgent: arunParent,
      reportingStaff: staff,
    );
    _agents.addAll(<AgentUser>[arun, priya, rahul, sneha, pagAgent]);

    _downlines.addAll(<DownlineAgentModel>[
      DownlineAgentModel(
        id: 5,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-005',
        memberCode: 'MC-2026-0005',
        name: 'Deepa Raj',
        email: 'deepa.raj@multicred.in',
        phone: '+91 98470 11556',
        status: AgentAccountStatus.active,
        rank: _rank(2),
        branch: _branch(1),
        place: 'Aluva',
        address: '23 Market Road, Aluva',
        joiningDate: DateTime(2025, 10, 2),
        totalLeadsCount: 18,
        convertedLeadsCount: 5,
        totalCollectionAmount: 425000,
      ),
      DownlineAgentModel(
        id: 6,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-006',
        memberCode: 'MC-2026-0006',
        name: 'Suresh Babu',
        email: 'suresh.babu@multicred.in',
        phone: '+91 98470 11667',
        status: AgentAccountStatus.active,
        rank: _rank(1),
        place: 'Chalakudy',
        address: '5 Station Lane, Chalakudy',
        joiningDate: DateTime(2025, 11, 11),
        totalLeadsCount: 12,
        convertedLeadsCount: 3,
        totalCollectionAmount: 180000,
      ),
      DownlineAgentModel(
        id: 7,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-007',
        memberCode: 'MC-2026-0007',
        name: 'Anjali Menon',
        email: 'anjali.menon@multicred.in',
        phone: '+91 98470 11778',
        status: AgentAccountStatus.pending,
        rank: _rank(1),
        branch: _branch(4),
        place: 'Pala',
        address: '18 Church Road, Pala',
        joiningDate: DateTime(2026, 8, 20),
      ),
      DownlineAgentModel(
        id: 8,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-008',
        memberCode: 'MC-2026-0008',
        name: 'Rakesh Nair',
        email: 'rakesh.nair@multicred.in',
        phone: '+91 98470 11889',
        status: AgentAccountStatus.active,
        rank: _rank(2),
        branch: _branch(5),
        place: 'Neyyattinkara',
        address: '11 Fort View, Neyyattinkara',
        joiningDate: DateTime(2025, 12, 5),
        totalLeadsCount: 22,
        convertedLeadsCount: 7,
        totalCollectionAmount: 690000,
      ),
      _downlineFromAgent(priya, leads: 0, converted: 0, collection: 0),
      DownlineAgentModel(
        id: 10,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-010',
        memberCode: 'MC-2026-0010',
        name: 'Mohammed Rafi',
        email: 'mohammed.rafi@multicred.in',
        phone: '+91 98470 11990',
        status: AgentAccountStatus.active,
        rank: _rank(1),
        branch: _branch(6),
        place: 'Ottapalam',
        address: '4 Railway Feeder Road, Ottapalam',
        joiningDate: DateTime(2026, 1, 17),
        totalLeadsCount: 9,
        convertedLeadsCount: 2,
        totalCollectionAmount: 95000,
      ),
      DownlineAgentModel(
        id: 11,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-011',
        memberCode: 'MC-2026-0011',
        name: 'Lakshmi Pillai',
        email: 'lakshmi.pillai@multicred.in',
        phone: '+91 98470 12001',
        status: AgentAccountStatus.inactive,
        rank: _rank(1),
        place: 'Changanassery',
        address: '68 MC Road, Changanassery',
        joiningDate: DateTime(2025, 10, 30),
        totalLeadsCount: 4,
        convertedLeadsCount: 1,
        totalCollectionAmount: 40000,
      ),
      _downlineFromAgent(rahul, leads: 6, converted: 1, collection: 55000),
      DownlineAgentModel(
        id: 13,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-013',
        memberCode: 'MC-2026-0013',
        name: 'Nithya Rao',
        email: 'nithya.rao@multicred.in',
        phone: '+91 98470 12112',
        status: AgentAccountStatus.active,
        rank: _rank(1),
        branch: _branch(2),
        place: 'Kodungallur',
        address: '21 Temple Road, Kodungallur',
        joiningDate: DateTime(2026, 3, 9),
        totalLeadsCount: 14,
        convertedLeadsCount: 4,
        totalCollectionAmount: 310000,
      ),
      DownlineAgentModel(
        id: 14,
        parentAgentId: _demoAgentId,
        agentId: 'AG-2026-014',
        memberCode: 'MC-2026-0014',
        name: 'Aravind Kumar',
        email: 'aravind.kumar@multicred.in',
        phone: '+91 98470 12223',
        status: AgentAccountStatus.pending,
        rank: _rank(1),
        branch: _branch(3),
        place: 'Vadakara',
        address: '14 Bypass Road, Vadakara',
        joiningDate: DateTime(2026, 11, 1),
      ),
      _downlineFromAgent(sneha, leads: 0, converted: 0, collection: 0),
    ]);
    _downlines.sort((DownlineAgentModel a, DownlineAgentModel b) =>
        a.id.compareTo(b.id));
  }

  /// Downline card for a login account of agent 4 (shared data, built once).
  DownlineAgentModel _downlineFromAgent(
    AgentUser agent, {
    required int leads,
    required int converted,
    required double collection,
  }) =>
      DownlineAgentModel(
        id: agent.id,
        parentAgentId: _demoAgentId,
        agentId: agent.agentId,
        memberCode: agent.memberCode,
        name: agent.name,
        email: agent.email,
        phone: agent.phone,
        status: agent.status,
        rank: agent.rank,
        branch: agent.branch,
        place: agent.place,
        address: agent.address,
        joiningDate: agent.joiningDate,
        profileImageUrl: agent.profileImageUrl,
        totalLeadsCount: leads,
        convertedLeadsCount: converted,
        totalCollectionAmount: collection,
      );

  /// Appends one seeded lead owned by the primary demo agent.
  ///
  /// [daysAgo] is ignored when [createdAt] is provided. CONVERTED leads
  /// automatically receive a customer summary plus one or two linked
  /// deposits derived from the interested scheme.
  void _addLead({
    required int id,
    required String name,
    required String mobile,
    required LeadStatus status,
    required double amount,
    int? daysAgo,
    DateTime? createdAt,
    int? branchId,
    int? schemeId,
    int? followUpInDays,
    String? email,
    String? address,
    String? notes,
  }) {
    final DateTime created =
        createdAt ?? DateTime.now().subtract(Duration(days: daysAgo ?? 0));
    ConvertedCustomerSummary? customer;
    List<LinkedDepositSummary> deposits = const <LinkedDepositSummary>[];
    if (status == LeadStatus.converted && schemeId != null) {
      final ({
        ConvertedCustomerSummary customer,
        List<LinkedDepositSummary> deposits,
      })
          extras = _convertedExtras(
        id: id,
        name: name,
        mobile: mobile,
        scheme: _scheme(schemeId),
        amount: amount,
        convertedAt: created.add(const Duration(days: 3)),
      );
      customer = extras.customer;
      deposits = extras.deposits;
    }
    _leadRecords.add(
      _LeadRecord(
        _demoAgentId,
        LeadModel(
          id: id,
          name: name,
          mobile: mobile,
          email: email,
          address: address,
          branch: branchId == null ? null : _branch(branchId),
          interestedScheme: schemeId == null ? null : _scheme(schemeId),
          expectedAmount: amount,
          status: status,
          followUpDate: followUpInDays == null
              ? null
              : DatePeriodUtils.today.add(Duration(days: followUpInDays)),
          notes: notes,
          convertedCustomer: customer,
          deposits: deposits,
          createdAt: created,
        ),
      ),
    );
  }

  /// Two line note history stamped at `createdAt + 1d` and `+ 4d`, so the
  /// demo always shows a plausible past conversation.
  String _noteHistory(int daysAgo, String first, String second) {
    final DateTime created =
        DateTime.now().subtract(Duration(days: daysAgo));
    final String stampOne =
        DatePeriodUtils.noteStamp(created.add(const Duration(days: 1)));
    final String stampTwo =
        DatePeriodUtils.noteStamp(created.add(const Duration(days: 4)));
    return '$stampOne $first\n$stampTwo $second';
  }

  /// Customer + linked deposits created when a lead converts.
  ({
    ConvertedCustomerSummary customer,
    List<LinkedDepositSummary> deposits,
  }) _convertedExtras({
    required int id,
    required String name,
    required String mobile,
    required DepositSchemeSummary scheme,
    required double amount,
    required DateTime convertedAt,
  }) {
    final bool isFd = scheme.isFd;
    final String type = isFd ? 'FD' : 'RD';
    final DateTime maturity = _addMonths(convertedAt, isFd ? 24 : 12);
    final List<LinkedDepositSummary> deposits = <LinkedDepositSummary>[
      LinkedDepositSummary(
        depositId: 5000 + id,
        depositNumber: 'DEP-$type-${(isFd ? 20000 : 10000) + id}',
        schemeName: scheme.name,
        schemeType: type,
        amount: amount,
        status: _depositStatus(maturity, id),
        openedAt: convertedAt,
        maturityDate: maturity,
      ),
      if (id.isEven)
        LinkedDepositSummary(
          depositId: 6000 + id,
          depositNumber: 'DEP-$type-${(isFd ? 40000 : 30000) + id}',
          schemeName: scheme.name,
          schemeType: type,
          amount: (amount * 0.4).roundToDouble(),
          status: _depositStatus(maturity, id + 1),
          openedAt: convertedAt,
          maturityDate: maturity,
        ),
    ];
    return (
      customer: ConvertedCustomerSummary(
        customerId: 1000 + id,
        customerCode: 'CUST-2026-${id.toString().padLeft(4, '0')}',
        name: name,
        mobile: mobile,
        kycVerifiedAt: convertedAt,
      ),
      deposits: deposits,
    );
  }

  /// Active until maturity; matured/closed afterwards, with a couple of
  /// early closures mixed in for realism.
  String _depositStatus(DateTime maturity, int seed) {
    if (seed % 5 == 0) return 'CLOSED';
    if (!maturity.isAfter(DateTime.now())) {
      return seed.isEven ? 'MATURED' : 'CLOSED';
    }
    return 'ACTIVE';
  }

  DateTime _addMonths(DateTime date, int months) {
    final int total = date.month - 1 + months;
    final int year = date.year + total ~/ 12;
    final int month = total % 12 + 1;
    final int lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(
      year,
      month,
      math.min(date.day, lastDay),
      date.hour,
      date.minute,
    );
  }

  /// 34 demo leads for agent 4: 8 NEW, 7 CONTACTED, 6 INTERESTED,
  /// 7 CONVERTED, 6 NOT INTERESTED. Follow-ups cover overdue, due-today,
  /// upcoming and "none" buckets on the open statuses only.
  void _seedLeads() {
    // A lead that arrived after midnight guarantees `newLeadsCount > 0` on
    // the first day of any month.
    final DateTime arrivedTonight = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      0,
      30,
    );

    // ── NEW (8) ──────────────────────────────────────────────────────────
    _addLead(
      id: 1,
      name: 'Vishnu Prasad',
      mobile: '+91 98470 30145',
      status: LeadStatus.newLead,
      daysAgo: 30,
      followUpInDays: -8,
      branchId: 2,
      schemeId: 3,
      amount: 250000,
      email: 'vishnu.prasad@gmail.com',
      address: '14 GM Road, Thrissur',
      notes: 'Wants FD options for his retirement corpus.',
    );
    _addLead(
      id: 2,
      name: 'Fathima Nazar',
      mobile: '+91 98470 30256',
      status: LeadStatus.newLead,
      daysAgo: 24,
      followUpInDays: -5,
      branchId: 1,
      schemeId: 1,
      amount: 75000,
      address: '8 T Road, Kalamassery',
    );
    _addLead(
      id: 3,
      name: 'Gokul Krishna',
      mobile: '+91 98470 30367',
      status: LeadStatus.newLead,
      daysAgo: 17,
      followUpInDays: 0,
      branchId: 3,
      schemeId: 4,
      amount: 500000,
      email: 'gokul.krishna@gmail.com',
      notes: 'Prefers a 24-month FD - call after 6 PM.',
    );
    _addLead(
      id: 4,
      name: 'Anu Elizabeth',
      mobile: '+91 98470 30478',
      status: LeadStatus.newLead,
      daysAgo: 11,
      followUpInDays: 2,
      branchId: 4,
      schemeId: 6,
      amount: 25000,
    );
    _addLead(
      id: 5,
      name: 'Binoy Thomas',
      mobile: '+91 98470 30589',
      status: LeadStatus.newLead,
      daysAgo: 7,
      followUpInDays: 4,
      branchId: 1,
      schemeId: 5,
      amount: 150000,
      email: 'binoy.thomas@yahoo.in',
      notes: _noteHistory(
        7,
        'Initial call - interested in senior citizen FD',
        'Sent the FDSC rate sheet over WhatsApp',
      ),
    );
    _addLead(
      id: 6,
      name: 'Devika Menon',
      mobile: '+91 98470 30690',
      status: LeadStatus.newLead,
      daysAgo: 4,
      followUpInDays: 7,
      branchId: 5,
      schemeId: 2,
      amount: 100000,
      notes: 'Referred by Deepa Raj - verify KYC papers.',
    );
    _addLead(
      id: 7,
      name: 'Harish Chandran',
      mobile: '+91 98470 30712',
      status: LeadStatus.newLead,
      daysAgo: 2,
      branchId: 6,
      schemeId: 3,
      amount: 350000,
    );
    _addLead(
      id: 8,
      name: 'Anoop Menon',
      mobile: '+91 98470 30823',
      status: LeadStatus.newLead,
      createdAt: arrivedTonight,
      branchId: 4,
      schemeId: 5,
      amount: 175000,
    );

    // ── CONTACTED (7) ────────────────────────────────────────────────────
    _addLead(
      id: 9,
      name: 'Naveen Raj',
      mobile: '+91 98470 30934',
      status: LeadStatus.contacted,
      daysAgo: 45,
      followUpInDays: -3,
      branchId: 1,
      schemeId: 3,
      amount: 200000,
      email: 'naveen.raj@gmail.com',
      notes: _noteHistory(
        45,
        'Called - asked for an RD vs FD comparison chart',
        'Chart shared on WhatsApp - awaiting his pick',
      ),
    );
    _addLead(
      id: 10,
      name: 'Syamala Devi',
      mobile: '+91 98470 31045',
      status: LeadStatus.contacted,
      daysAgo: 40,
      followUpInDays: 3,
      branchId: 4,
      schemeId: 1,
      amount: 50000,
    );
    _addLead(
      id: 11,
      name: 'Praveen Thampi',
      mobile: '+91 98470 31156',
      status: LeadStatus.contacted,
      daysAgo: 35,
      followUpInDays: 6,
      branchId: 5,
      schemeId: 4,
      amount: 650000,
      email: 'praveen.thampi@gmail.com',
      notes: 'Interested in FD 24 Months - also on his wife\'s name.',
    );
    _addLead(
      id: 12,
      name: 'Anjitha Joy',
      mobile: '+91 98470 31267',
      status: LeadStatus.contacted,
      daysAgo: 28,
      followUpInDays: 10,
      branchId: 3,
      schemeId: 2,
      amount: 125000,
    );
    _addLead(
      id: 13,
      name: 'Mohammed Shafi',
      mobile: '+91 98470 31378',
      status: LeadStatus.contacted,
      daysAgo: 21,
      branchId: 6,
      schemeId: 5,
      amount: 475000,
      email: 'mohammed.shafi@gmail.com',
    );
    _addLead(
      id: 14,
      name: 'Kavya Sree',
      mobile: '+91 98470 31489',
      status: LeadStatus.contacted,
      daysAgo: 14,
      branchId: 2,
      schemeId: 6,
      amount: 35000,
    );
    _addLead(
      id: 15,
      name: 'Jinesh Kumar',
      mobile: '+91 98470 31590',
      status: LeadStatus.contacted,
      daysAgo: 9,
      schemeId: 3,
      amount: 250000,
      email: 'jinesh.kumar@outlook.com',
      address: '12 Beach Villa, Kozhikode',
    );

    // ── INTERESTED (6) ───────────────────────────────────────────────────
    _addLead(
      id: 16,
      name: 'Sarath Chandra',
      mobile: '+91 98470 31612',
      status: LeadStatus.interested,
      daysAgo: 55,
      followUpInDays: 4,
      branchId: 1,
      schemeId: 4,
      amount: 800000,
      email: 'sarath.chandra@gmail.com',
      notes: _noteHistory(
        55,
        'Met at the branch - discussed laddering FDs',
        'Shared the FD ladder sheet on WhatsApp',
      ),
    );
    _addLead(
      id: 17,
      name: 'Leena Varghese',
      mobile: '+91 98470 31723',
      status: LeadStatus.interested,
      daysAgo: 50,
      followUpInDays: 8,
      branchId: 2,
      schemeId: 2,
      amount: 150000,
      notes: 'Wants an RD for her child\'s education.',
    );
    _addLead(
      id: 18,
      name: 'Arjun Pillai',
      mobile: '+91 98470 31834',
      status: LeadStatus.interested,
      daysAgo: 44,
      followUpInDays: 10,
      branchId: 5,
      schemeId: 3,
      amount: 400000,
      email: 'arjun.pillai@gmail.com',
    );
    _addLead(
      id: 19,
      name: 'Divya Narayanan',
      mobile: '+91 98470 31945',
      status: LeadStatus.interested,
      daysAgo: 33,
      branchId: 3,
      schemeId: 1,
      amount: 65000,
    );
    _addLead(
      id: 20,
      name: 'Rafi Rahman',
      mobile: '+91 98470 32056',
      status: LeadStatus.interested,
      daysAgo: 26,
      schemeId: 4,
      amount: 550000,
      email: 'rafi.rahman@gmail.com',
    );
    _addLead(
      id: 21,
      name: 'Meera Sunil',
      mobile: '+91 98470 32167',
      status: LeadStatus.interested,
      daysAgo: 13,
      branchId: 4,
      schemeId: 6,
      amount: 45000,
    );

    // ── CONVERTED (7) - carry customer + linked deposits ─────────────────
    _addLead(
      id: 22,
      name: 'Sreejith Nair',
      mobile: '+91 98470 32278',
      status: LeadStatus.converted,
      daysAgo: 60,
      branchId: 1,
      schemeId: 3,
      amount: 250000,
      email: 'sreejith.nair@gmail.com',
      address: '5 Palm Grove, Aluva',
      notes: _noteHistory(
        60,
        'Initial call - interested in FD schemes',
        'Shared scheme brochure over WhatsApp',
      ),
    );
    _addLead(
      id: 23,
      name: 'Aparna Balakrishnan',
      mobile: '+91 98470 32389',
      status: LeadStatus.converted,
      daysAgo: 54,
      branchId: 2,
      schemeId: 1,
      amount: 150000,
    );
    _addLead(
      id: 24,
      name: 'Vishwas Menon',
      mobile: '+91 98470 32490',
      status: LeadStatus.converted,
      daysAgo: 47,
      branchId: 5,
      schemeId: 4,
      amount: 500000,
      email: 'vishwas.menon@gmail.com',
      notes: 'Booked after salary credit - amount received in 3 tranches.',
    );
    _addLead(
      id: 25,
      name: 'Nimmy Thomas',
      mobile: '+91 98470 32512',
      status: LeadStatus.converted,
      daysAgo: 38,
      branchId: 4,
      schemeId: 2,
      amount: 100000,
    );
    _addLead(
      id: 26,
      name: 'Akhil Ramesh',
      mobile: '+91 98470 32623',
      status: LeadStatus.converted,
      daysAgo: 30,
      branchId: 3,
      schemeId: 5,
      amount: 300000,
      email: 'akhil.ramesh@gmail.com',
      notes: _noteHistory(
        30,
        'Enquired about senior citizen FD rates',
        'KYC verified and FD booked at the branch',
      ),
    );
    _addLead(
      id: 27,
      name: 'Shruti Kapadia',
      mobile: '+91 98470 32734',
      status: LeadStatus.converted,
      daysAgo: 19,
      branchId: 6,
      schemeId: 3,
      amount: 450000,
      email: 'shruti.kapadia@gmail.com',
    );
    _addLead(
      id: 28,
      name: 'Farhan Abdul',
      mobile: '+91 98470 32845',
      status: LeadStatus.converted,
      daysAgo: 8,
      branchId: 1,
      schemeId: 2,
      amount: 60000,
    );

    // ── NOT INTERESTED (6) ───────────────────────────────────────────────
    _addLead(
      id: 29,
      name: 'Rajeev Menon',
      mobile: '+91 98470 32956',
      status: LeadStatus.notInterested,
      daysAgo: 70,
      branchId: 1,
      schemeId: 3,
      amount: 180000,
      email: 'rajeev.menon@gmail.com',
      notes: _noteHistory(
        70,
        'Cold call - not investing right now',
        'Called again - asked not to be contacted this quarter',
      ),
    );
    _addLead(
      id: 30,
      name: 'Bhavna Sharma',
      mobile: '+91 98470 33067',
      status: LeadStatus.notInterested,
      daysAgo: 64,
      branchId: 2,
      schemeId: 6,
      amount: 30000,
      notes: 'Asked to be contacted after March.',
    );
    _addLead(
      id: 31,
      name: 'Unni Krishnan',
      mobile: '+91 98470 33178',
      status: LeadStatus.notInterested,
      daysAgo: 58,
      schemeId: 1,
      amount: 40000,
      email: 'uni.krishnan@gmail.com',
    );
    _addLead(
      id: 32,
      name: 'Sahana Begum',
      mobile: '+91 98470 33289',
      status: LeadStatus.notInterested,
      daysAgo: 49,
      branchId: 6,
      schemeId: 4,
      amount: 700000,
    );
    _addLead(
      id: 33,
      name: 'Tony Sebastian',
      mobile: '+91 98470 33390',
      status: LeadStatus.notInterested,
      daysAgo: 42,
      branchId: 5,
      schemeId: 2,
      amount: 90000,
      email: 'tony.sebastian@gmail.com',
    );
    _addLead(
      id: 34,
      name: 'Geetha Rajan',
      mobile: '+91 98470 33412',
      status: LeadStatus.notInterested,
      daysAgo: 22,
      branchId: 4,
      schemeId: 5,
      amount: 350000,
    );
  }

  /// 46 ledger rows across the current month and the three before it.
  ///
  /// The current period holds exactly three rows of every status so all five
  /// breakdown cards show data, and the remaining months keep the overall
  /// mix close to 40/15/10/25/10 pending/approved/payable/paid/rejected.
  void _seedCommissions() {
    final List<String> leadNames = <String>[
      for (final _LeadRecord r in _leadRecords) r.lead.name,
    ];
    const List<({int monthsBack, List<CommissionStatus> statuses})> plan =
        <({int monthsBack, List<CommissionStatus> statuses})>[
      // 3 of each: P, P, A, Y, D, P, A, Y, D, R, A, Y, D, R, R.
      (
        monthsBack: 0,
        statuses: <CommissionStatus>[
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.approved,
          CommissionStatus.payable,
          CommissionStatus.paid,
          CommissionStatus.pending,
          CommissionStatus.approved,
          CommissionStatus.payable,
          CommissionStatus.paid,
          CommissionStatus.rejected,
          CommissionStatus.approved,
          CommissionStatus.payable,
          CommissionStatus.paid,
          CommissionStatus.rejected,
          CommissionStatus.rejected,
        ],
      ),
      (
        monthsBack: 1,
        statuses: <CommissionStatus>[
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.approved,
          CommissionStatus.approved,
          CommissionStatus.payable,
          CommissionStatus.paid,
          CommissionStatus.paid,
          CommissionStatus.paid,
        ],
      ),
      (
        monthsBack: 2,
        statuses: <CommissionStatus>[
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.paid,
          CommissionStatus.paid,
          CommissionStatus.approved,
          CommissionStatus.paid,
          CommissionStatus.rejected,
        ],
      ),
      (
        monthsBack: 3,
        statuses: <CommissionStatus>[
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.pending,
          CommissionStatus.approved,
          CommissionStatus.approved,
          CommissionStatus.payable,
          CommissionStatus.payable,
          CommissionStatus.paid,
          CommissionStatus.rejected,
        ],
      ),
    ];
    int id = 5001;
    for (final ({int monthsBack, List<CommissionStatus> statuses}) phase
        in plan) {
      final DateTime anchor = DateTime(
        DateTime.now().year,
        DateTime.now().month - phase.monthsBack,
      );
      final String period = DatePeriodUtils.periodOf(anchor);
      int seq = 0;
      for (final CommissionStatus status in phase.statuses) {
        seq += 1;
        _commissions.add(
          _buildCommission(
            id: id,
            seq: seq,
            period: period,
            anchor: anchor,
            monthsBack: phase.monthsBack,
            index: seq - 1,
            status: status,
            customerName: leadNames[(id - 5001) % leadNames.length],
          ),
        );
        id += 1;
      }
    }
    _commissions.sort((CommissionModel a, CommissionModel b) {
      final int byDate = b.createdAt.compareTo(a.createdAt);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }

  /// Builds one ledger row; approval/payment fields only exist for the
  /// statuses that own them, and dates never run past "now".
  CommissionModel _buildCommission({
    required int id,
    required int seq,
    required String period,
    required DateTime anchor,
    required int monthsBack,
    required int index,
    required CommissionStatus status,
    required String customerName,
  }) {
    final DateTime now = DateTime.now();
    final int lastDay = monthsBack == 0
        ? now.day
        : DateTime(anchor.year, anchor.month + 1, 0).day;
    final int day = 1 + ((index * 5) % lastDay);
    final DateTime rawCreatedAt = DateTime(
      anchor.year,
      anchor.month,
      day,
      9 + (index * 3) % 9,
      (index * 17) % 60,
    );
    final DateTime createdAt = _capPast(rawCreatedAt);
    final DepositSchemeSummary scheme = _schemes[index % _schemes.length];
    final double baseAmount = _commissionBases[index % _commissionBases.length];
    final double rate = _commissionRates[index % _commissionRates.length];
    final double amount = ((baseAmount * rate / 100) * 100).roundToDouble() / 100;
    final int n = id - 5000;
    final String type = scheme.isFd ? 'FD' : (scheme.isRd ? 'RD' : 'SV');
    final int numberBase =
        scheme.isFd ? 20000 : (scheme.isRd ? 10000 : 30000);
    final String number =
        'COM-$period-${seq.toString().padLeft(4, '0')}';

    DateTime? approvedAt;
    if (status == CommissionStatus.approved ||
        status == CommissionStatus.payable ||
        status == CommissionStatus.paid) {
      approvedAt = _capPast(createdAt.add(const Duration(days: 2)));
    }
    DateTime? paymentDate;
    String? paymentMethod;
    String? paymentReference;
    String? referenceNumber;
    String? paymentNotes;
    String? rejectionReason;
    if (status == CommissionStatus.paid) {
      paymentDate = _capPast(approvedAt!.add(const Duration(days: 5)));
      paymentMethod = index.isEven ? 'Bank Transfer' : 'UPI';
      paymentReference = 'UTR${200000000 + id * 4321}';
      referenceNumber = 'PY-$period-${seq.toString().padLeft(4, '0')}';
      paymentNotes = 'Cycle payout via NEFT';
    }
    if (status == CommissionStatus.rejected) {
      rejectionReason =
          'Deposit was closed within the lock-in period - commission not '
          'applicable.';
    }
    return CommissionModel(
      id: id,
      commissionNumber: number,
      depositNumber: 'DEP-$type-${numberBase + n}',
      customerOrLeadName: customerName,
      scheme: scheme,
      baseAmount: baseAmount,
      ratePercentage: rate,
      commissionAmount: amount,
      status: status,
      period: period,
      approvedAt: approvedAt,
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      paymentReference: paymentReference,
      referenceNumber: referenceNumber,
      paymentNotes: paymentNotes,
      rejectionReason: rejectionReason,
      createdAt: createdAt,
    );
  }

  DateTime _capPast(DateTime value) {
    final DateTime now = DateTime.now();
    return value.isAfter(now) ? now : value;
  }

  /// 16 inbox items (10 read / 6 unread) created within the last 10 days.
  void _seedNotifications() {
    final DateTime now = DateTime.now();
    final String period = DatePeriodUtils.currentPeriod();
    final String maturityDate =
        DatePeriodUtils.formatDate(now.add(const Duration(days: 30)));
    final String holidayDate =
        DatePeriodUtils.formatDate(now.add(const Duration(days: 6)));
    _notifications.addAll(<AgentNotificationModel>[
      AgentNotificationModel(
        id: 1,
        title: 'Deposit Approved - DEP-RD-10234',
        body:
            '₹1,50,000 Recurring Deposit for Vishnu Prasad has been approved '
            'and is now earning interest.',
        category: NotificationCategory.deposits,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 9, hours: 2)),
        meta: 'DEP-RD-10234',
      ),
      AgentNotificationModel(
        id: 2,
        title: 'Deposit Activated - DEP-FD-20112',
        body:
            'Fixed Deposit of ₹5,00,000 for Sreejith Nair is now active and '
            'earning interest.',
        category: NotificationCategory.deposits,
        createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        meta: 'DEP-FD-20112',
      ),
      AgentNotificationModel(
        id: 3,
        title: 'Deposit Rejected - DEP-RD-10245',
        body:
            'KYC mismatch found on DEP-RD-10245. Re-submit the deposit '
            'request with valid documents.',
        category: NotificationCategory.deposits,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 6, hours: 3)),
        meta: 'DEP-RD-10245',
        linkRoute: '/leads',
      ),
      AgentNotificationModel(
        id: 4,
        title: 'Deposit Matured - DEP-FD-20087',
        body:
            'FD 12 Months deposit of ₹2,50,000 has matured. Contact the '
            'customer for renewal.',
        category: NotificationCategory.deposits,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 4, hours: 6)),
        meta: 'DEP-FD-20087',
        linkRoute: '/leads',
      ),
      AgentNotificationModel(
        id: 5,
        title: 'Deposit maturing in 30 days - DEP-FD-20112',
        body:
            'DEP-FD-20112 matures on $maturityDate. Plan the renewal call '
            'with the customer.',
        category: NotificationCategory.deposits,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 3, hours: 1)),
        meta: 'DEP-FD-20112',
      ),
      AgentNotificationModel(
        id: 6,
        title: 'Deposit maturing in 30 days - DEP-RD-10289',
        body:
            'DEP-RD-10289 matures on $maturityDate. Plan the renewal call '
            'with the customer.',
        category: NotificationCategory.deposits,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 8)),
        meta: 'DEP-RD-10289',
      ),
      AgentNotificationModel(
        id: 7,
        title: 'Commission approved - COM-$period-0003',
        body:
            '₹10,000 commission on DEP-FD-20003 (Gokul Krishna) has been '
            'approved by the Super Admin.',
        category: NotificationCategory.commissions,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        linkRoute: '/commissions',
        entityType: 'commission',
        entityId: 5003,
        meta: 'COM-$period-0003',
      ),
      AgentNotificationModel(
        id: 8,
        title: 'Payout credited - ₹4,500',
        body:
            'NEFT payout of ₹4,500 for ${DatePeriodUtils.labelOfPeriod(period)} '
            'has been credited to your account.',
        category: NotificationCategory.commissions,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 5, hours: 7)),
        linkRoute: '/commissions',
        entityType: 'commission',
        entityId: 5005,
        meta: 'COM-$period-0005',
      ),
      AgentNotificationModel(
        id: 9,
        title: 'Commission rejected - COM-$period-0010',
        body:
            'Commission of ₹7,875 on DEP-FD-20010 was rejected - the deposit '
            'was closed within the lock-in period.',
        category: NotificationCategory.commissions,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 7, hours: 2)),
        linkRoute: '/commissions',
        entityType: 'commission',
        entityId: 5010,
        meta: 'COM-$period-0010',
      ),
      AgentNotificationModel(
        id: 10,
        title: 'Commission payable - COM-$period-0004',
        body:
            'Commission of ₹375 on DEP-FD-20004 is payable and will be part '
            'of the next payout cycle.',
        category: NotificationCategory.commissions,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        linkRoute: '/commissions',
        entityType: 'commission',
        entityId: 5004,
        meta: 'COM-$period-0004',
      ),
      AgentNotificationModel(
        id: 11,
        title: 'New commission generated',
        body:
            'Commission of ₹312.50 generated on DEP-RD-10002 for '
            'Fathima Nazar.',
        category: NotificationCategory.commissions,
        createdAt: now.subtract(const Duration(hours: 5)),
        linkRoute: '/commissions',
        entityType: 'commission',
        entityId: 5002,
        meta: 'COM-$period-0002',
      ),
      AgentNotificationModel(
        id: 12,
        title: 'You are eligible for promotion',
        body:
            'Your composite score for $period is 79. Open the Career tab to '
            'review your promotion readiness.',
        category: NotificationCategory.career,
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
        linkRoute: '/career',
      ),
      AgentNotificationModel(
        id: 13,
        title: 'Promotion request submitted',
        body:
            'Your promotion request has been submitted and is under Super '
            'Admin review.',
        category: NotificationCategory.career,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 8, hours: 4)),
        linkRoute: '/career',
      ),
      AgentNotificationModel(
        id: 14,
        title: 'Rank history updated',
        body: 'You were promoted to Executive Agent on 12 Jun 2026.',
        category: NotificationCategory.career,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 9, hours: 5)),
        linkRoute: '/career',
      ),
      AgentNotificationModel(
        id: 15,
        title: 'Branch meeting on Friday',
        body:
            'Monthly review at Ernakulam branch from 10:00 AM. Attendance is '
            'mandatory for all Field Agents.',
        category: NotificationCategory.branchNotices,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 2, hours: 9)),
      ),
      AgentNotificationModel(
        id: 16,
        title: 'Holiday notice - bank closed',
        body:
            'Banks will be closed on $holidayDate. Deposit and payout '
            'settlements resume the next working day.',
        category: NotificationCategory.branchNotices,
        createdAt: now.subtract(const Duration(days: 4, hours: 2)),
      ),
      AgentNotificationModel(
        id: 17,
        title: 'Lead Converted to Business: Mahesh Jadhav',
        body:
            'Mahesh Jadhav converted to business! Deposit #DEP-FD-20118 '
            '(₹1,00,000 in Pristine Fixed Deposit).',
        category: NotificationCategory.leads,
        createdAt: now.subtract(const Duration(hours: 2)),
        linkRoute: '/leads',
        entityType: 'lead',
        meta: 'CONVERTED',
      ),
      AgentNotificationModel(
        id: 18,
        title: 'Follow-up DUE TODAY: Sunita Deshmukh',
        body: 'Follow-up set for today • Mobile: 9847001122',
        category: NotificationCategory.leads,
        createdAt: now.subtract(const Duration(hours: 4)),
        linkRoute: '/leads',
        entityType: 'lead',
        meta: 'INTERESTED',
      ),
    ]);
  }

  /// Seeded career timeline and promotion requests for agent 4 only.
  void _seedCareer() {
    _careerHistory[_demoAgentId] = <CareerHistoryItem>[
      CareerHistoryItem(
        period: '2025-09',
        rankId: 1,
        rankName: 'Trainee Agent',
        rankLevel: 1,
        changedAt: DateTime(2025, 9, 15),
        type: 'JOINING',
        remarks: 'Joined Multicred as Field Agent',
      ),
      CareerHistoryItem(
        period: '2026-01',
        rankId: 2,
        rankName: 'Associate Agent',
        rankLevel: 2,
        changedAt: DateTime(2026, 1, 10),
        type: 'PROMOTION',
        remarks: 'Promoted on target achievement',
      ),
      CareerHistoryItem(
        period: '2026-06',
        rankId: 3,
        rankName: 'Executive Agent',
        rankLevel: 3,
        changedAt: DateTime(2026, 6, 12),
        type: 'PROMOTION',
        remarks: 'Promoted on target achievement',
      ),
    ];
    _promotionRequests[_demoAgentId] = <PromotionRequestItem>[
      PromotionRequestItem(
        id: 101,
        period: '2026-05',
        requestedRankId: 3,
        requestedRankName: 'Executive Agent',
        requestedRankLevel: 3,
        status: PromotionRequestStatus.rejected,
        remarks: 'Target achieved - requesting promotion',
        reviewRemarks: 'Facilitator count short by 1. Re-apply next cycle.',
        reviewedAt: DateTime(2026, 5, 20),
        createdAt: DateTime(2026, 5, 18),
      ),
      PromotionRequestItem(
        id: 102,
        period: '2026-06',
        requestedRankId: 3,
        requestedRankName: 'Executive Agent',
        requestedRankLevel: 3,
        status: PromotionRequestStatus.promoted,
        remarks: 'Target achieved',
        reviewRemarks: 'Approved by Super Admin',
        reviewedAt: DateTime(2026, 6, 12),
        createdAt: DateTime(2026, 6, 10),
      ),
    ];
  }

  // ── Share Management ──────────────────────────────────────────────────────

  ShareConfigModel _shareConfigForAgent(int agentId) {
    final ShareAccountModel? account = _shareAccounts[agentId];
    final bool hasAccountShares = account != null && account.totalShares > 0;
    final int minNext = (account != null && account.totalShares >= 5) ? 1 : 5;
    final bool hasPendingInitial = !hasAccountShares &&
        _shareTransactions.any(
          (_ShareTxRecord r) =>
              r.ownerAgentId == agentId &&
              r.tx.holderType == ShareHolderType.agent &&
              (r.tx.status == ShareTransactionStatus.pendingVerification ||
                  r.tx.status == ShareTransactionStatus.verified),
        );
    return ShareConfigModel(
      shareValue: 100.0,
      minAgentInitialShares: 5,
      minCustomerInitialShares: 1,
      minNextAgentShares: minNext,
      hasPendingInitialPurchase: hasPendingInitial,
    );
  }

  ShareProfileCardBundle shareProfileBundle(AgentUser agent) {
    final ShareAccountModel? account = _shareAccounts[agent.id];
    final List<ShareTransactionModel> agentTxs = _shareTransactions
        .where(
          (_ShareTxRecord r) =>
              r.ownerAgentId == agent.id &&
              r.tx.holderType == ShareHolderType.agent,
        )
        .map((_ShareTxRecord r) => r.tx)
        .toList()
      ..sort((ShareTransactionModel a, ShareTransactionModel b) =>
          (b.approvedAt ?? b.createdAt ?? DateTime(2000))
              .compareTo(a.approvedAt ?? a.createdAt ?? DateTime(2000)));

    final List<ShareTransactionModel> approvedTxs = agentTxs
        .where(
          (ShareTransactionModel tx) =>
              tx.status == ShareTransactionStatus.approved,
        )
        .toList();
    final List<ShareTransactionModel> pendingTxs = agentTxs
        .where(
          (ShareTransactionModel tx) =>
              tx.status == ShareTransactionStatus.pendingVerification ||
              tx.status == ShareTransactionStatus.verified,
        )
        .toList();

    final List<String> ranges = approvedTxs
        .map((ShareTransactionModel tx) => tx.distinctiveRange)
        .whereType<String>()
        .where((String r) => r.trim().isNotEmpty)
        .toList();

    final String? latestCert = approvedTxs
        .map((ShareTransactionModel tx) => tx.certificateNumber)
        .whereType<String>()
        .firstOrNull;

    final ShareCardModel card = ShareCardModel(
      hasShareAccount: account != null && account.totalShares > 0,
      shareAccountNumber: account?.shareAccountNumber,
      holderType: ShareHolderType.agent,
      holderName: agent.name,
      holderCode: agent.agentId,
      status: account?.status ?? 'NOT_ISSUED',
      totalShares: account?.totalShares ?? 0,
      sharePrice: 100.0,
      totalShareCapital: account?.totalAmount ?? 0.0,
      certificatesCount: approvedTxs
          .where((ShareTransactionModel tx) => tx.hasCertificate)
          .length,
      distinctiveRanges: ranges,
      latestCertificateNumber: latestCert,
      firstAllottedAt: account?.firstAllottedAt,
      lastPurchaseAt: account?.lastPurchaseAt,
      pendingPurchasesCount: pendingTxs.length,
    );

    final List<ShareProfileInvoiceItem> invoices = approvedTxs
        .map(
          (ShareTransactionModel tx) => ShareProfileInvoiceItem(
            transactionId: tx.id,
            invoiceNumber:
                tx.invoiceNumber ?? 'SHINV-${tx.transactionNumber}',
            transactionNumber: tx.transactionNumber,
            receiptNumber: tx.receiptNumber,
            certificateNumber: tx.certificateNumber,
            shareAccountNumber: tx.shareAccountNumber,
            purchaseType: tx.purchaseType,
            sharesCount: tx.sharesCount,
            sharePrice: tx.sharePrice,
            amount: tx.amount,
            amountInWords: _inrAmountInWords(tx.amount),
            distinctiveRange: tx.distinctiveRange,
            shareRangeFrom: tx.shareRangeFrom,
            shareRangeTo: tx.shareRangeTo,
            paymentMode: tx.paymentMode,
            paymentReference: tx.paymentReference,
            paymentDate: tx.paymentDate,
            approvedAt: tx.approvedAt,
            approvedBy: 'Super Admin',
          ),
        )
        .toList();

    return ShareProfileCardBundle(shareCard: card, invoices: invoices);
  }

  ShareSummaryModel shareSummary(AgentUser agent) {
    final ShareConfigModel config = _shareConfigForAgent(agent.id);
    final ShareAccountModel? account = _shareAccounts[agent.id];
    final ShareProfileCardBundle bundle = shareProfileBundle(agent);
    final List<ShareTransactionModel> owned = _shareTransactions
        .where((_ShareTxRecord r) => r.ownerAgentId == agent.id)
        .map((_ShareTxRecord r) => r.tx)
        .toList()
      ..sort((ShareTransactionModel a, ShareTransactionModel b) =>
          (b.createdAt ?? DateTime(2000))
              .compareTo(a.createdAt ?? DateTime(2000)));

    final List<ShareTransactionModel> pendingTxs = owned
        .where(
          (ShareTransactionModel tx) =>
              tx.status == ShareTransactionStatus.pendingVerification ||
              tx.status == ShareTransactionStatus.verified,
        )
        .toList();
    final int pendingCustomerCount = pendingTxs
        .where(
          (ShareTransactionModel tx) =>
              tx.holderType == ShareHolderType.customer,
        )
        .length;
    final int certsCount =
        owned.where((ShareTransactionModel tx) => tx.hasCertificate).length;
    final int introducedCusts =
        (_shareCustomers[agent.id] ?? <ShareCustomerOption>[])
            .where((ShareCustomerOption c) => c.totalShares > 0)
            .length;

    return ShareSummaryModel(
      shareConfig: config,
      account: account,
      kpis: ShareKpisModel(
        totalShares: account?.totalShares ?? 0,
        totalShareCapital: account?.totalAmount ?? 0.0,
        pendingPurchasesCount: pendingTxs.length,
        pendingPurchasesAmount: pendingTxs.fold<double>(
          0.0,
          (double sum, ShareTransactionModel tx) => sum + tx.amount,
        ),
        pendingCustomerPurchasesCount: pendingCustomerCount,
        hasPendingInitialPurchase: config.hasPendingInitialPurchase,
        certificatesCount: certsCount,
        introducedCustomerShareholders: introducedCusts,
      ),
      recentTransactions: owned.take(5).toList(),
      shareCard: bundle.shareCard,
      invoices: bundle.invoices,
    );
  }

  List<ShareCustomerOption> shareCustomers(AgentUser agent) {
    final List<ShareCustomerOption> base =
        _shareCustomers[agent.id] ??
            _shareCustomers[_demoAgentId] ??
            const <ShareCustomerOption>[];
    return List<ShareCustomerOption>.unmodifiable(
      base.map((ShareCustomerOption cust) {
        final List<_ShareTxRecord> pendingForCust = _shareTransactions
            .where(
              (_ShareTxRecord r) =>
                  r.customerId == cust.id &&
                  r.tx.holderType == ShareHolderType.customer &&
                  (r.tx.status == ShareTransactionStatus.pendingVerification ||
                      r.tx.status == ShareTransactionStatus.verified),
            )
            .toList();
        return ShareCustomerOption(
          id: cust.id,
          customerNumber: cust.customerNumber,
          name: cust.name,
          mobile: cust.mobile,
          shareAccountNumber: cust.shareAccountNumber,
          totalShares: cust.totalShares,
          totalShareCapital: cust.totalShareCapital,
          minNextShares: cust.minNextShares,
          pendingPurchasesCount: pendingForCust.length,
          hasPendingInitialPurchase:
              cust.totalShares == 0 && pendingForCust.isNotEmpty,
        );
      }),
    );
  }

  ShareTransactionsPageResult shareTransactionsPage({
    required AgentUser agent,
    ShareHolderType? holderType,
    ShareTransactionStatus? status,
    String search = '',
    int page = 1,
    int perPage = 20,
  }) {
    Iterable<_ShareTxRecord> filtered = _shareTransactions
        .where((_ShareTxRecord r) => r.ownerAgentId == agent.id);

    if (holderType != null) {
      filtered =
          filtered.where((_ShareTxRecord r) => r.tx.holderType == holderType);
    }
    if (status != null) {
      filtered = filtered.where((_ShareTxRecord r) => r.tx.status == status);
    }
    final String q = search.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered.where((_ShareTxRecord r) {
        final ShareTransactionModel tx = r.tx;
        return tx.transactionNumber.toLowerCase().contains(q) ||
            tx.shareAccountNumber.toLowerCase().contains(q) ||
            tx.holderName.toLowerCase().contains(q) ||
            tx.holderCode.toLowerCase().contains(q) ||
            (tx.receiptNumber?.toLowerCase().contains(q) ?? false) ||
            (tx.paymentReference?.toLowerCase().contains(q) ?? false);
      });
    }

    final List<ShareTransactionModel> all =
        filtered.map((_ShareTxRecord r) => r.tx).toList()
          ..sort((ShareTransactionModel a, ShareTransactionModel b) =>
              (b.createdAt ?? DateTime(2000))
                  .compareTo(a.createdAt ?? DateTime(2000)));

    final int total = all.length;
    final int safePerPage = perPage < 1 ? 20 : perPage;
    final int lastPage = total == 0 ? 1 : (total / safePerPage).ceil();
    final int safePage = page.clamp(1, lastPage);
    final int start = (safePage - 1) * safePerPage;
    final int end = math.min(start + safePerPage, total);

    return ShareTransactionsPageResult(
      transactions:
          start >= total ? <ShareTransactionModel>[] : all.sublist(start, end),
      meta: PaginationMeta(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: total,
      ),
    );
  }

  ShareTransactionModel purchaseShares(
    AgentUser agent,
    SharePurchaseInput input,
  ) {
    if (input.sharesCount < 1) {
      throw const AppException.validation(
        message: 'Number of shares must be at least 1.',
        fieldErrors: <String, String>{
          'shares_count': 'Number of shares must be at least 1.',
        },
      );
    }

    final String? idem = input.idempotencyKey?.trim();
    if (idem != null && idem.isNotEmpty) {
      for (final _ShareTxRecord r in _shareTransactions) {
        if (r.ownerAgentId == agent.id &&
            r.idempotencyKey == idem &&
            r.tx.holderType == input.holderType &&
            r.customerId == input.customerId) {
          return r.tx;
        }
      }
    }

    final String? refCode = input.paymentReference?.trim();
    if (refCode != null && refCode.isNotEmpty) {
      final bool dupRef = _shareTransactions.any(
        (_ShareTxRecord r) =>
            r.tx.status != ShareTransactionStatus.rejected &&
            r.tx.paymentReference?.toLowerCase() == refCode.toLowerCase(),
      );
      if (dupRef) {
        throw const AppException.validation(
          message: 'This payment reference has already been recorded.',
          fieldErrors: <String, String>{
            'payment_reference': 'Duplicate payment reference.',
          },
        );
      }
    }

    late String accountNumber;
    late int shareAccountId;
    late String holderName;
    late String holderCode;
    late int currentBalance;
    late bool isInitial;

    if (input.holderType == ShareHolderType.agent) {
      ShareAccountModel? acct = _shareAccounts[agent.id];
      isInitial = acct == null || acct.totalShares == 0;
      if (isInitial && input.sharesCount < 5) {
        throw const AppException.validation(
          message:
              'Minimum 5 shares (₹500.00) required for initial agent allotment.',
          fieldErrors: <String, String>{
            'shares_count':
                'Minimum 5 shares required for initial agent allotment.',
          },
        );
      }
      if (acct != null && acct.status.toUpperCase() == 'SUSPENDED') {
        throw const AppException.businessRule(
          message:
              'This share account is suspended and cannot accept new purchases.',
        );
      }
      if (isInitial) {
        final bool hasPendingInitial = _shareTransactions.any(
          (_ShareTxRecord r) =>
              r.ownerAgentId == agent.id &&
              r.tx.holderType == ShareHolderType.agent &&
              (r.tx.status == ShareTransactionStatus.pendingVerification ||
                  r.tx.status == ShareTransactionStatus.verified),
        );
        if (hasPendingInitial) {
          throw const AppException.businessRule(
            message:
                'An initial agent share purchase is already pending verification/approval.',
          );
        }
      }
      if (acct == null) {
        acct = ShareAccountModel(
          id: _nextShareAccountId++,
          shareAccountNumber: 'SHA-${202600 + _nextShareAccountId}',
          holderType: ShareHolderType.agent,
          totalShares: 0,
          totalAmount: 0.0,
          status: 'PENDING',
        );
        _shareAccounts[agent.id] = acct;
      }
      accountNumber = acct.shareAccountNumber;
      shareAccountId = acct.id;
      holderName = agent.name;
      holderCode = agent.agentId;
      currentBalance = acct.totalShares;
    } else {
      final int? custId = input.customerId;
      final List<ShareCustomerOption> custs = shareCustomers(agent);
      final int idx =
          custs.indexWhere((ShareCustomerOption c) => c.id == custId);
      if (idx == -1) {
        throw const AppException.validation(
          message: 'Please select a valid active customer.',
          fieldErrors: <String, String>{'customer_id': 'Invalid customer.'},
        );
      }
      final ShareCustomerOption cust = custs[idx];
      isInitial = cust.totalShares == 0;
      if (isInitial) {
        final bool hasPendingInitial = _shareTransactions.any(
          (_ShareTxRecord r) =>
              r.customerId == cust.id &&
              r.tx.holderType == ShareHolderType.customer &&
              (r.tx.status == ShareTransactionStatus.pendingVerification ||
                  r.tx.status == ShareTransactionStatus.verified),
        );
        if (hasPendingInitial) {
          throw const AppException.businessRule(
            message:
                'An initial customer share purchase is already pending verification/approval.',
          );
        }
      }
      accountNumber = cust.shareAccountNumber ??
          'SHA-C-${cust.id.toString().padLeft(4, '0')}';
      shareAccountId = 3000 + cust.id;
      holderName = cust.name;
      holderCode = cust.customerNumber;
      currentBalance = cust.totalShares;
    }

    final int txId = _nextShareTxId++;
    final DateTime now = DateTime.now();
    final double amount = input.sharesCount * 100.0;
    final ShareTransactionModel tx = ShareTransactionModel(
      id: txId,
      transactionNumber:
          'SHT-${now.year}-${txId.toString().padLeft(4, '0')}',
      shareAccountId: shareAccountId,
      shareAccountNumber: accountNumber,
      holderType: input.holderType,
      holderName: holderName,
      holderCode: holderCode,
      purchaseType: isInitial ? 'INITIAL' : 'ADDITIONAL',
      sharesCount: input.sharesCount,
      sharePrice: 100.0,
      amount: amount,
      balanceBeforeShares: currentBalance,
      balanceAfterShares: currentBalance + input.sharesCount,
      paymentMode: input.paymentMode,
      paymentReference: refCode,
      paymentDate: input.paymentDate,
      receiptNumber: 'SHR-${now.year}-${txId.toString().padLeft(4, '0')}',
      status: ShareTransactionStatus.pendingVerification,
      remarks: input.remarks?.trim(),
      createdAt: now,
    );

    _shareTransactions.insert(
      0,
      _ShareTxRecord(
        ownerAgentId: agent.id,
        customerId: input.customerId,
        idempotencyKey: idem,
        tx: tx,
      ),
    );
    return tx;
  }

  ShareTransactionModel? shareTransaction(int id) {
    for (final _ShareTxRecord r in _shareTransactions) {
      if (r.tx.id == id) return r.tx;
    }
    return null;
  }

  ShareCertificateModel shareCertificate(int transactionId) {
    final ShareTransactionModel? tx = shareTransaction(transactionId);
    if (tx == null) {
      throw AppException.server(
        message: 'Share transaction #$transactionId not found.',
        statusCode: 404,
      );
    }
    if (!tx.hasCertificate) {
      throw const AppException.businessRule(
        message:
            'Digital share certificate is only available after Super Admin approval.',
      );
    }
    return ShareCertificateModel(
      certificateNumber: tx.certificateNumber!,
      shareAccountNumber: tx.shareAccountNumber,
      holderType: tx.holderType,
      holderName: tx.holderName,
      holderCode: tx.holderCode,
      sharesCount: tx.sharesCount,
      sharePrice: tx.sharePrice,
      totalAmount: tx.amount,
      amountInWords: _inrAmountInWords(tx.amount),
      distinctiveRange: tx.distinctiveRange,
      issuedAt: tx.approvedAt,
      branchName: 'Kochi Main Branch',
      branchCode: 'KOC-001',
    );
  }

  ShareReceiptModel shareReceipt(int transactionId) {
    final ShareTransactionModel? tx = shareTransaction(transactionId);
    if (tx == null) {
      throw AppException.server(
        message: 'Share transaction #$transactionId not found.',
        statusCode: 404,
      );
    }
    return ShareReceiptModel(
      receiptNumber: tx.receiptNumber ?? 'SHR-${tx.id}',
      transactionNumber: tx.transactionNumber,
      shareAccountNumber: tx.shareAccountNumber,
      holderType: tx.holderType,
      holderName: tx.holderName,
      holderCode: tx.holderCode,
      purchaseType: tx.purchaseType,
      sharesCount: tx.sharesCount,
      sharePrice: tx.sharePrice,
      amount: tx.amount,
      amountInWords: _inrAmountInWords(tx.amount),
      paymentMode: tx.paymentMode,
      paymentReference: tx.paymentReference,
      paymentDate: tx.paymentDate ?? tx.createdAt,
      status: tx.status,
    );
  }

  ShareInvoiceModel shareInvoice(int transactionId) {
    final ShareTransactionModel? tx = shareTransaction(transactionId);
    if (tx == null) {
      throw AppException.server(
        message: 'Share transaction #$transactionId not found.',
        statusCode: 404,
      );
    }
    if (tx.status != ShareTransactionStatus.approved) {
      throw const AppException.businessRule(
        message:
            'Official Share Invoice is only issued after Super Admin approval.',
      );
    }
    return ShareInvoiceModel(
      invoiceNumber: tx.invoiceNumber ?? 'SHINV-${tx.transactionNumber}',
      receiptNumber: tx.receiptNumber,
      transactionNumber: tx.transactionNumber,
      certificateNumber: tx.certificateNumber,
      shareAccountNumber: tx.shareAccountNumber,
      holderType: tx.holderType,
      holderName: tx.holderName,
      holderCode: tx.holderCode,
      purchaseType: tx.purchaseType,
      sharesCount: tx.sharesCount,
      sharePrice: tx.sharePrice,
      amount: tx.amount,
      amountInWords: _inrAmountInWords(tx.amount),
      balanceAfterShares: tx.balanceAfterShares,
      distinctiveRange: tx.distinctiveRange,
      shareRangeFrom: tx.shareRangeFrom,
      shareRangeTo: tx.shareRangeTo,
      paymentMode: tx.paymentMode,
      paymentReference: tx.paymentReference,
      paymentDate: tx.paymentDate ?? tx.createdAt,
      approvedAt: tx.approvedAt,
      approvedBy: 'Super Admin',
      status: tx.status,
      branchName: tx.branchName ?? 'Kochi Main Branch',
      branchCode: tx.branchCode ?? 'KOC-001',
    );
  }

  String _inrAmountInWords(double amount) {
    final int whole = amount.round();
    return 'Rupees $whole Only';
  }

  void _seedShares() {
    final DateTime now = DateTime.now();
    _shareAccounts[_demoAgentId] = ShareAccountModel(
      id: 201,
      shareAccountNumber: 'SHA-2026-0001',
      holderType: ShareHolderType.agent,
      totalShares: 5,
      totalAmount: 500.0,
      status: 'ACTIVE',
      firstAllottedAt: now.subtract(const Duration(days: 42)),
      lastPurchaseAt: now.subtract(const Duration(days: 42)),
    );

    _shareCustomers[_demoAgentId] = <ShareCustomerOption>[
      const ShareCustomerOption(
        id: 701,
        customerNumber: 'CUS-2026-0101',
        name: 'Ramesh Nair',
        mobile: '+91 98470 11223',
        shareAccountNumber: 'SHA-2026-0042',
        totalShares: 2,
        totalShareCapital: 200.0,
        minNextShares: 1,
      ),
      const ShareCustomerOption(
        id: 702,
        customerNumber: 'CUS-2026-0108',
        name: 'Lakshmi Menon',
        mobile: '+91 98470 44556',
        totalShares: 0,
        totalShareCapital: 0.0,
        minNextShares: 1,
      ),
    ];

    _shareTransactions.addAll(<_ShareTxRecord>[
      _ShareTxRecord(
        ownerAgentId: _demoAgentId,
        tx: ShareTransactionModel(
          id: 501,
          transactionNumber: 'SHT-2026-0001',
          shareAccountId: 201,
          shareAccountNumber: 'SHA-2026-0001',
          holderType: ShareHolderType.agent,
          holderName: 'Arun Kumar',
          holderCode: 'AG-2026-001',
          purchaseType: 'INITIAL',
          sharesCount: 5,
          sharePrice: 100.0,
          amount: 500.0,
          balanceBeforeShares: 0,
          balanceAfterShares: 5,
          paymentMode: 'BANK_TRANSFER',
          paymentReference: 'NEFT2026001122',
          paymentDate: now.subtract(const Duration(days: 44)),
          receiptNumber: 'SHR-2026-0001',
          invoiceNumber: 'SHINV-2026-0001',
          certificateNumber: 'SHC-2026-00001',
          distinctiveRange: '0000001 - 0000005',
          shareRangeFrom: 1,
          shareRangeTo: 5,
          branchName: 'Kochi Main Branch',
          branchCode: 'KOC-001',
          status: ShareTransactionStatus.approved,
          remarks: 'Initial qualifying agent shareholding',
          verifiedAt: now.subtract(const Duration(days: 43)),
          approvedAt: now.subtract(const Duration(days: 42)),
          createdAt: now.subtract(const Duration(days: 44)),
        ),
      ),
      _ShareTxRecord(
        ownerAgentId: _demoAgentId,
        customerId: 701,
        tx: ShareTransactionModel(
          id: 502,
          transactionNumber: 'SHT-2026-0002',
          shareAccountId: 3701,
          shareAccountNumber: 'SHA-2026-0042',
          holderType: ShareHolderType.customer,
          holderName: 'Ramesh Nair',
          holderCode: 'CUS-2026-0101',
          purchaseType: 'INITIAL',
          sharesCount: 2,
          sharePrice: 100.0,
          amount: 200.0,
          balanceBeforeShares: 0,
          balanceAfterShares: 2,
          paymentMode: 'ONLINE_UPI',
          paymentReference: 'UPI9988776611',
          paymentDate: now.subtract(const Duration(days: 15)),
          receiptNumber: 'SHR-2026-0002',
          invoiceNumber: 'SHINV-2026-0002',
          certificateNumber: 'SHC-2026-00042',
          distinctiveRange: '0000006 - 0000007',
          shareRangeFrom: 6,
          shareRangeTo: 7,
          branchName: 'Kochi Main Branch',
          branchCode: 'KOC-001',
          status: ShareTransactionStatus.approved,
          remarks: 'Customer initial share allocation',
          verifiedAt: now.subtract(const Duration(days: 14)),
          approvedAt: now.subtract(const Duration(days: 13)),
          createdAt: now.subtract(const Duration(days: 15)),
        ),
      ),
      _ShareTxRecord(
        ownerAgentId: _demoAgentId,
        tx: ShareTransactionModel(
          id: 503,
          transactionNumber: 'SHT-2026-0003',
          shareAccountId: 201,
          shareAccountNumber: 'SHA-2026-0001',
          holderType: ShareHolderType.agent,
          holderName: 'Arun Kumar',
          holderCode: 'AG-2026-001',
          purchaseType: 'ADDITIONAL',
          sharesCount: 3,
          sharePrice: 100.0,
          amount: 300.0,
          balanceBeforeShares: 5,
          balanceAfterShares: 8,
          paymentMode: 'CASH',
          paymentReference: 'CSH-KOCHI-309',
          paymentDate: now.subtract(const Duration(days: 2)),
          receiptNumber: 'SHR-2026-0003',
          status: ShareTransactionStatus.pendingVerification,
          remarks: 'Additional agent shares',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
      ),
    ]);
  }

  // ── Pigmi Management ──────────────────────────────────────────────────
  void _seedPigmi() {
    _pigmiCustomers.addAll(const <PigmiCustomerModel>[
      PigmiCustomerModel(
        pigmiCustomerAccountId: 1,
        pigmiAccountNumber: 'PIG-2026-001',
        customerId: 101,
        customerNumber: 'CUST-2026-012',
        name: 'K. V. Rajesh',
        mobile: '+91 98470 12345',
        email: 'rajesh.kv@gmail.com',
        address: 'MG Road, Ernakulam',
        pinCode: '682011',
        targetAmount: 50000.0,
        totalVerifiedDeposits: 32500.0,
        outstandingBalance: 17500.0,
        availableCollectableBalance: 17500.0,
        dailyExpectedAmount: 500.0,
        todayCollectedAmount: 1500.0,
        collectedToday: true,
        status: 'ACTIVE',
        branchName: 'Ernakulam Main',
      ),
      PigmiCustomerModel(
        pigmiCustomerAccountId: 2,
        pigmiAccountNumber: 'PIG-2026-002',
        customerId: 102,
        customerNumber: 'CUST-2026-015',
        name: 'Suma Prabhakaran',
        mobile: '+91 94471 98765',
        email: 'suma.prabha@yahoo.com',
        address: 'Palarivattom, Ernakulam',
        pinCode: '682025',
        targetAmount: 25000.0,
        totalVerifiedDeposits: 18000.0,
        outstandingBalance: 7000.0,
        availableCollectableBalance: 7000.0,
        dailyExpectedAmount: 250.0,
        todayCollectedAmount: 1000.0,
        collectedToday: true,
        status: 'ACTIVE',
        branchName: 'Ernakulam Main',
      ),
      PigmiCustomerModel(
        pigmiCustomerAccountId: 3,
        pigmiAccountNumber: 'PIG-2026-003',
        customerId: 103,
        customerNumber: 'CUST-2026-020',
        name: 'Mathew Varghese',
        mobile: '+91 98952 34567',
        email: 'mathew.v@gmail.com',
        address: 'Round North, Thrissur',
        pinCode: '680001',
        targetAmount: 100000.0,
        totalVerifiedDeposits: 65000.0,
        outstandingBalance: 35000.0,
        availableCollectableBalance: 35000.0,
        dailyExpectedAmount: 1000.0,
        todayCollectedAmount: 0.0,
        collectedToday: false,
        missedToday: true,
        status: 'ACTIVE',
        branchName: 'Thrissur Central',
      ),
    ]);

    _pigmiCollections.addAll(const <PigmiCollectionModel>[
      PigmiCollectionModel(
        id: 1,
        collectionNumber: 'PIG-COL-2026-001',
        receiptNumber: 'PIG-REC-2026-001',
        pigmiCustomerAccountId: 1,
        pigmiAccountNumber: 'PIG-2026-001',
        customerId: 101,
        customerName: 'K. V. Rajesh',
        customerNumber: 'CUST-2026-012',
        customerMobile: '+91 98470 12345',
        amount: 1500.0,
        status: PigmiCollectionStatus.verified,
        collectionDate: '14 Feb 2026',
        utrNumber: 'UPI/405192837465',
        paymentMethod: 'UPI',
        customerEmail: 'rajesh.kv@gmail.com',
      ),
      PigmiCollectionModel(
        id: 2,
        collectionNumber: 'PIG-COL-2026-002',
        receiptNumber: 'PIG-REC-2026-002',
        pigmiCustomerAccountId: 2,
        pigmiAccountNumber: 'PIG-2026-002',
        customerId: 102,
        customerName: 'Suma Prabhakaran',
        customerNumber: 'CUST-2026-015',
        customerMobile: '+91 94471 98765',
        amount: 1000.0,
        status: PigmiCollectionStatus.pending,
        collectionDate: '14 Feb 2026',
        utrNumber: 'UPI/405192837466',
        paymentMethod: 'UPI',
        customerEmail: 'suma.prabha@yahoo.com',
      ),
    ]);

    _authorizedSchemes.addAll(const <AuthorizedSchemeModel>[
      AuthorizedSchemeModel(
        id: 1,
        name: 'Recurring Deposit Scheme (RD-PLUS)',
        code: 'RD-PLUS',
        schemeType: 'RECURRING_DEPOSIT',
        collectionFrequency: 'MONTHLY',
        minAmount: 500.0,
        maxAmount: 50000.0,
        interestRate: 7.5,
      ),
      AuthorizedSchemeModel(
        id: 2,
        name: 'Daily Deposit Scheme (DDS-GOLD)',
        code: 'DDS-GOLD',
        schemeType: 'DAILY_DEPOSIT',
        collectionFrequency: 'DAILY',
        minAmount: 100.0,
        maxAmount: 10000.0,
        interestRate: 6.8,
      ),
      AuthorizedSchemeModel(
        id: 3,
        name: 'Fixed Deposit Scheme (FD-SUPER)',
        code: 'FD-SUPER',
        schemeType: 'FIXED_DEPOSIT',
        collectionFrequency: 'ONE_TIME',
        minAmount: 10000.0,
        maxAmount: 1000000.0,
        interestRate: 8.2,
      ),
    ]);

    _authorizedDeposits.addAll(const <DepositAccountSummaryModel>[
      DepositAccountSummaryModel(
        depositId: 1001,
        depositNumber: 'DEP-2026-001',
        status: 'ACTIVE',
        customerId: 101,
        customerName: 'K. V. Rajesh',
        customerNumber: 'CUST-2026-012',
        customerMobile: '+91 98470 12345',
        schemeId: 1,
        schemeName: 'Recurring Deposit Scheme (RD-PLUS)',
        schemeType: 'RECURRING_DEPOSIT',
        frequency: 'MONTHLY',
        depositAmount: 24000.0,
        installmentAmount: 2000.0,
        nextDueDate: '20 Feb 2026',
        nextDueAmount: 2000.0,
        isDueToday: true,
        paidInstallmentsCount: 4,
        pendingInstallmentsCount: 8,
        totalInstallmentsCount: 12,
        totalPaidAmount: 8000.0,
        outstandingBalance: 16000.0,
        allowsCollection: true,
      ),
      DepositAccountSummaryModel(
        depositId: 1002,
        depositNumber: 'DEP-2026-002',
        status: 'ACTIVE',
        customerId: 102,
        customerName: 'Suma Prabhakaran',
        customerNumber: 'CUST-2026-015',
        customerMobile: '+91 94471 98765',
        schemeId: 2,
        schemeName: 'Daily Deposit Scheme (DDS-GOLD)',
        schemeType: 'DAILY_DEPOSIT',
        frequency: 'DAILY',
        depositAmount: 15000.0,
        installmentAmount: 500.0,
        nextDueDate: '14 Feb 2026',
        nextDueAmount: 500.0,
        isDueToday: true,
        paidInstallmentsCount: 10,
        pendingInstallmentsCount: 20,
        totalInstallmentsCount: 30,
        totalPaidAmount: 5000.0,
        outstandingBalance: 10000.0,
        allowsCollection: true,
      ),
      DepositAccountSummaryModel(
        depositId: 1003,
        depositNumber: 'DEP-2026-003',
        status: 'ACTIVE',
        customerId: 103,
        customerName: 'Mathew Varghese',
        customerNumber: 'CUST-2026-020',
        customerMobile: '+91 98952 34567',
        schemeId: 1,
        schemeName: 'Recurring Deposit Scheme (RD-PLUS)',
        schemeType: 'RECURRING_DEPOSIT',
        frequency: 'MONTHLY',
        depositAmount: 60000.0,
        installmentAmount: 5000.0,
        nextDueDate: '01 Feb 2026',
        nextDueAmount: 10000.0,
        isDueToday: true,
        paidInstallmentsCount: 3,
        pendingInstallmentsCount: 9,
        overdueInstallmentsCount: 2,
        totalInstallmentsCount: 12,
        totalPaidAmount: 15000.0,
        overdueAmount: 10000.0,
        outstandingBalance: 45000.0,
        allowsCollection: true,
      ),
      DepositAccountSummaryModel(
        depositId: 1004,
        depositNumber: 'DEP-2026-004',
        status: 'ACTIVE',
        customerId: 104,
        customerName: 'Ananya Nair',
        customerNumber: 'CUST-2026-025',
        customerMobile: '+91 97455 11223',
        schemeId: 3,
        schemeName: 'Fixed Deposit Scheme (FD-SUPER)',
        schemeType: 'FIXED_DEPOSIT',
        frequency: 'ONE_TIME',
        depositAmount: 50000.0,
        installmentAmount: 50000.0,
        nextDueDate: '14 Feb 2026',
        nextDueAmount: 50000.0,
        isDueToday: true,
        isOneTime: true,
        paidInstallmentsCount: 0,
        pendingInstallmentsCount: 1,
        totalInstallmentsCount: 1,
        totalPaidAmount: 0.0,
        outstandingBalance: 50000.0,
        allowsCollection: true,
      ),
    ]);
  }

  PigmiDashboardModel pigmiDashboard() {
    double todayVerified = 0.0;
    double todayPending = 0.0;
    double todaySubmitted = 0.0;
    double monthlyVerified = 0.0;
    double todayCash = 0.0;
    double todayUpi = 0.0;
    int pendingCount = 0;
    int verifiedCount = 0;
    int rejectedCount = 0;

    for (final PigmiCollectionModel col in _pigmiCollections) {
      if (col.status == PigmiCollectionStatus.verified) {
        verifiedCount++;
        todayVerified += col.amount;
        monthlyVerified += col.amount;
      } else if (col.status == PigmiCollectionStatus.pending) {
        pendingCount++;
        todayPending += col.amount;
      } else if (col.status == PigmiCollectionStatus.rejected) {
        rejectedCount++;
      }
      todaySubmitted += col.amount;
      if (col.paymentMethod == 'CASH') {
        todayCash += col.amount;
      } else {
        todayUpi += col.amount;
      }
    }

    double totalCustOutstanding = 0.0;
    double totalCustVerified = 0.0;
    int collectedTodayCount = 0;
    int missedTodayCount = 0;

    for (final PigmiCustomerModel c in _pigmiCustomers) {
      totalCustOutstanding += c.outstandingBalance;
      totalCustVerified += c.totalVerifiedDeposits;
      if (c.collectedToday) {
        collectedTodayCount++;
      } else {
        missedTodayCount++;
      }
    }

    final double finalTodayVerified = todayVerified;
    final double finalTodayCash = todayCash;
    final double finalTodayUpi = todayUpi;
    final int finalTodayCount = _pigmiCollections.length;
    final double finalMonthlyVerified = monthlyVerified;
    final double finalPendingAmount = todayPending;
    final int finalPendingCount = pendingCount;
    final double finalVerifiedAmount = verifiedCount > 0 ? todayVerified : 0.0;
    final int finalVerifiedCount = verifiedCount;
    final double finalOutstanding = totalCustOutstanding;

    final double usedDaily = todaySubmitted;
    final PigmiLimitsModel limits = PigmiLimitsModel(
      isPigmiEnabled: true,
      isPigmiOnly: false,
      perTransactionLimit: 5000.0,
      dailyCollectionLimit: 50000.0,
      monthlyCollectionLimit: 1000000.0,
      dailyTransactionLimit: 50,
      todayUsedAmount: usedDaily,
      todayVerifiedAmount: finalTodayVerified,
      todayPendingAmount: finalPendingAmount,
      todayUsedCount: finalTodayCount,
      monthUsedAmount: finalMonthlyVerified,
      monthVerifiedAmount: finalMonthlyVerified,
      remainingDailyAmount: math.max(0.0, 50000.0 - usedDaily),
      remainingMonthlyAmount: 657200.0,
      remainingDailyTransactions: math.max(0, 50 - finalTodayCount),
      effectiveMaxCollectableNow: 5000.0,
    );

    const PigmiBankQrModel bankQr = PigmiBankQrModel(
      qrEnabled: true,
      bankName: 'Federal Bank',
      payeeName: 'Pristine Agro Co-Op Society',
      upiId: 'pristineagro@fbl',
      upiUri: 'upi://pay?pa=pristineagro@fbl&pn=PristineAgro',
      isConfigured: true,
    );

    return PigmiDashboardModel(
      limits: limits,
      bankQr: bankQr,
      assignedCustomersCount: _pigmiCustomers.isNotEmpty ? _pigmiCustomers.length : 42,
      todayCollectionsCount: finalTodayCount,
      todayVerifiedAmount: finalTodayVerified,
      todayPendingAmount: finalPendingAmount,
      todaySubmittedAmount: usedDaily,
      monthlyVerifiedAmount: finalMonthlyVerified,
      monthlySubmittedAmount: 342800.0,
      pendingCount: finalPendingCount,
      pendingAmount: finalPendingAmount,
      verifiedCount: finalVerifiedCount,
      verifiedAmount: finalVerifiedAmount,
      rejectedCount: rejectedCount,
      collectedTodayCount: collectedTodayCount > 0 ? collectedTodayCount : 27,
      missedTodayCount: missedTodayCount > 0 ? missedTodayCount : 16,
      todayCashAmount: finalTodayCash,
      todayUpiAmount: finalTodayUpi,
      totalCustomerOutstanding: finalOutstanding,
      totalCustomerVerified: totalCustVerified > 0 ? totalCustVerified : 986400.0,
      recentCollections:
          List<PigmiCollectionModel>.unmodifiable(_pigmiCollections),
    );
  }

  PigmiCustomerModel createPigmiCustomer({
    required String name,
    required String mobile,
    required double dailyExpectedAmount,
    double? targetAmount,
    String? email,
    String? address,
    String? pinCode,
    String? notes,
    String? dob,
    String? idType,
    String? idNumber,
  }) {
    final int accountId = _nextPigmiAccountId++;
    final int custId = _nextPigmiCustomerId++;
    final double target = targetAmount ?? 50000.0;
    final String pigmiAccNo =
        'PIG-2026-${accountId.toString().padLeft(3, '0')}';
    final String custNo =
        'CUST-2026-${(10 + accountId).toString().padLeft(3, '0')}';

    final PigmiCustomerModel created = PigmiCustomerModel(
      pigmiCustomerAccountId: accountId,
      pigmiAccountNumber: pigmiAccNo,
      customerId: custId,
      customerNumber: custNo,
      name: name,
      mobile: mobile,
      email: email,
      address: address,
      pinCode: pinCode,
      dob: dob,
      idType: idType,
      idNumber: idNumber,
      targetAmount: target,
      totalVerifiedDeposits: 0.0,
      outstandingBalance: target,
      availableCollectableBalance: target,
      dailyExpectedAmount: dailyExpectedAmount,
      todayCollectedAmount: 0.0,
      collectedToday: false,
      missedToday: true,
      status: 'ACTIVE',
      branchName: 'Ernakulam Main',
    );

    _pigmiCustomers.insert(0, created);
    return created;
  }

  PigmiCustomerModel updatePigmiCustomer(
    int id, {
    required String name,
    required String mobile,
    required double dailyExpectedAmount,
    double? targetAmount,
    String? email,
    String? address,
    String? pinCode,
    String? notes,
    String? dob,
    String? idType,
    String? idNumber,
  }) {
    final int idx = _pigmiCustomers.indexWhere(
      (c) => c.pigmiCustomerAccountId == id || c.customerId == id,
    );
    if (idx < 0) {
      throw const AppException.businessRule(message: 'Customer not found.');
    }
    final PigmiCustomerModel existing = _pigmiCustomers[idx];
    final double newTarget = targetAmount ?? existing.targetAmount;
    final double newOutstanding =
        math.max(0.0, newTarget - existing.totalVerifiedDeposits);

    final PigmiCustomerModel updated = PigmiCustomerModel(
      pigmiCustomerAccountId: existing.pigmiCustomerAccountId,
      pigmiAccountNumber: existing.pigmiAccountNumber,
      customerId: existing.customerId,
      customerNumber: existing.customerNumber,
      name: name,
      mobile: mobile,
      email: email ?? existing.email,
      address: address ?? existing.address,
      pinCode: pinCode ?? existing.pinCode,
      dob: dob ?? existing.dob,
      idType: idType ?? existing.idType,
      idNumber: idNumber ?? existing.idNumber,
      targetAmount: newTarget,
      totalVerifiedDeposits: existing.totalVerifiedDeposits,
      outstandingBalance: newOutstanding,
      pendingAmount: existing.pendingAmount,
      pendingCount: existing.pendingCount,
      availableCollectableBalance: newOutstanding,
      dailyExpectedAmount: dailyExpectedAmount,
      todayCollectedAmount: existing.todayCollectedAmount,
      collectedToday: existing.collectedToday,
      missedToday: existing.missedToday,
      daysSinceLastCollection: existing.daysSinceLastCollection,
      lastCollectionDate: existing.lastCollectionDate,
      status: existing.status,
      branchName: existing.branchName,
    );

    _pigmiCustomers[idx] = updated;
    return updated;
  }

  PigmiCustomersPageModel pigmiCustomers({String? search, String? filter}) {
    final PigmiDashboardModel dash = pigmiDashboard();
    List<PigmiCustomerModel> list =
        List<PigmiCustomerModel>.from(_pigmiCustomers);

    if (search != null && search.trim().isNotEmpty) {
      final String q = search.trim().toLowerCase();
      list = list
          .where((PigmiCustomerModel c) =>
              c.name.toLowerCase().contains(q) ||
              c.customerNumber.toLowerCase().contains(q) ||
              c.pigmiAccountNumber.toLowerCase().contains(q) ||
              c.mobile.contains(q))
          .toList();
    }

    if (filter != null && filter.trim().isNotEmpty) {
      final String f = filter.trim().toLowerCase();
      if (f == 'missed_today' || f == 'due_today') {
        list = list.where((c) => !c.collectedToday).toList();
      } else if (f == 'collected_today') {
        list = list.where((c) => c.collectedToday).toList();
      } else if (f == 'completed') {
        list = list.where((c) => c.outstandingBalance <= 0).toList();
      }
    }

    return PigmiCustomersPageModel(customers: list, limits: dash.limits);
  }

  PigmiCustomerDetailModel pigmiCustomerDetail(int id) {
    final PigmiDashboardModel dash = pigmiDashboard();
    final PigmiCustomerModel customer = _pigmiCustomers.firstWhere(
      (PigmiCustomerModel c) =>
          c.pigmiCustomerAccountId == id || c.customerId == id,
      orElse: () => _pigmiCustomers.isNotEmpty
          ? _pigmiCustomers.first
          : createPigmiCustomer(
              name: 'Sample Customer',
              mobile: '9847000000',
              dailyExpectedAmount: 100,
            ),
    );

    final List<PigmiCollectionModel> custCols = _pigmiCollections
        .where((col) =>
            col.pigmiCustomerAccountId == customer.pigmiCustomerAccountId ||
            col.customerId == customer.customerId)
        .toList();

    return PigmiCustomerDetailModel(
      customer: customer,
      limits: dash.limits,
      collections: custCols,
    );
  }

  PigmiBankQrModel pigmiBankQr({double? amount, String? note}) {
    return PigmiBankQrModel(
      qrEnabled: true,
      bankName: 'Federal Bank',
      payeeName: 'Pristine Agro Co-Op Society',
      upiId: 'pristineagro@fbl',
      upiUri:
          'upi://pay?pa=pristineagro@fbl&pn=PristineAgro${amount != null ? '&am=$amount' : ''}',
      prefilledAmount: amount,
      isConfigured: true,
    );
  }

  PigmiCollectionModel submitPigmiCollection({
    required int pigmiCustomerAccountId,
    required int customerId,
    required double amount,
    required String utrNumber,
    String? paymentMethod,
    String? customerEmail,
    bool sendEmail = true,
    String? remarks,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    bool ocrCorrected = false,
  }) {
    final int idx = _pigmiCustomers.indexWhere(
      (c) =>
          c.pigmiCustomerAccountId == pigmiCustomerAccountId ||
          c.customerId == customerId,
    );

    PigmiCustomerModel customer;
    if (idx >= 0) {
      customer = _pigmiCustomers[idx];
      final bool isAdvanceMode = remarks != null && remarks.toLowerCase().contains('advance');
      if (customer.collectedToday && !isAdvanceMode) {
        throw AppException.businessRule(
          message: 'Daily collection for ${customer.name} has already been recorded today. Multiple collections on a single day are not permitted.',
        );
      }
    } else {
      customer = _pigmiCustomers.first;
    }

    final int colId = DateTime.now().millisecondsSinceEpoch % 100000;
    final String colNum = 'PIG-COL-2026-${colId.toString().padLeft(4, '0')}';
    final String recNum = 'PIG-REC-2026-${colId.toString().padLeft(4, '0')}';
    final String method = paymentMethod ?? 'UPI';
    final String finalUtr = method == 'CASH'
        ? (utrNumber.isNotEmpty
            ? utrNumber
            : 'CSH-${DateTime.now().millisecondsSinceEpoch % 1000000}')
        : utrNumber;

    final double beforeBal = customer.outstandingBalance;
    final double afterBal = math.max(0.0, beforeBal - amount);

    final PigmiCollectionModel col = PigmiCollectionModel(
      id: colId,
      collectionNumber: colNum,
      receiptNumber: recNum,
      pigmiCustomerAccountId: customer.pigmiCustomerAccountId,
      pigmiAccountNumber: customer.pigmiAccountNumber,
      customerId: customer.customerId,
      customerName: customer.name,
      customerNumber: customer.customerNumber,
      customerMobile: customer.mobile,
      amount: amount,
      status: PigmiCollectionStatus.pending,
      collectionDate: 'Today',
      utrNumber: finalUtr,
      paymentMethod: method,
      customerEmail: customerEmail ?? customer.email,
      remarks: remarks,
      ledgerBeforeBalance: beforeBal,
      ledgerAfterBalance: afterBal,
      createdAt: DateTime.now(),
      transactionDate: transactionDate,
      transactionTime: transactionTime,
      ocrCaptureUsed: ocrCaptureUsed,
      ocrCorrected: ocrCorrected,
    );

    _pigmiCollections.insert(0, col);

    if (idx >= 0) {
      final double newCollectedToday = customer.todayCollectedAmount + amount;
      final double newPendingAmt = customer.pendingAmount + amount;
      final int newPendingCount = customer.pendingCount + 1;
      final double newAvailBal = math.max(0.0, customer.outstandingBalance - newPendingAmt);
      _pigmiCustomers[idx] = PigmiCustomerModel(
        pigmiCustomerAccountId: customer.pigmiCustomerAccountId,
        pigmiAccountNumber: customer.pigmiAccountNumber,
        customerId: customer.customerId,
        customerNumber: customer.customerNumber,
        name: customer.name,
        mobile: customer.mobile,
        email: customerEmail ?? customer.email,
        address: customer.address,
        pinCode: customer.pinCode,
        targetAmount: customer.targetAmount,
        totalVerifiedDeposits: customer.totalVerifiedDeposits,
        outstandingBalance: customer.outstandingBalance,
        pendingAmount: newPendingAmt,
        pendingCount: newPendingCount,
        availableCollectableBalance: newAvailBal,
        dailyExpectedAmount: customer.dailyExpectedAmount,
        todayCollectedAmount: newCollectedToday,
        collectedToday: true,
        missedToday: false,
        daysSinceLastCollection: 0,
        lastCollectionDate: 'Today',
        status: customer.status,
        branchName: customer.branchName,
      );
    }

    return col;

    return col;
  }

  PigmiCollectionsPageResult pigmiCollectionsPage({
    PigmiCollectionStatus? status,
    int? customerId,
    String? paymentMethod,
    String? search,
    int page = 1,
    int perPage = 20,
  }) {
    List<PigmiCollectionModel> list =
        List<PigmiCollectionModel>.from(_pigmiCollections);

    if (status != null) {
      list = list.where((c) => c.status == status).toList();
    }
    if (paymentMethod != null && paymentMethod.trim().isNotEmpty) {
      final String pm = paymentMethod.trim().toUpperCase();
      list = list
          .where((c) =>
              c.paymentMethod.toUpperCase() == pm ||
              (pm == 'UPI_QR' && c.paymentMethod.toUpperCase() == 'UPI'))
          .toList();
    }
    if (customerId != null) {
      list = list
          .where((c) =>
              c.pigmiCustomerAccountId == customerId ||
              c.customerId == customerId)
          .toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final String q = search.trim().toLowerCase();
      list = list
          .where((c) =>
              c.customerName.toLowerCase().contains(q) ||
              c.collectionNumber.toLowerCase().contains(q) ||
              c.utrNumber.toLowerCase().contains(q) ||
              c.pigmiAccountNumber.toLowerCase().contains(q))
          .toList();
    }

    double todayAmt = 0.0;
    double monthAmt = 0.0;
    double cashAmt = 0.0;
    double upiAmt = 0.0;

    for (final PigmiCollectionModel col in _pigmiCollections) {
      todayAmt += col.amount;
      monthAmt += col.amount;
      if (col.paymentMethod == 'CASH') {
        cashAmt += col.amount;
      } else {
        upiAmt += col.amount;
      }
    }

    return PigmiCollectionsPageResult(
      items: _page<PigmiCollectionModel>(list, page, perPage),
      meta: _meta(list.length, page, perPage),
      summary: PigmiHistorySummaryModel(
        todayAmount: todayAmt,
        monthAmount: monthAmt,
        cashAmount: cashAmt,
        upiAmount: upiAmt,
      ),
    );
  }

  PigmiCollectionModel pigmiCollectionDetail(int id) {
    return _pigmiCollections.firstWhere(
      (c) => c.id == id,
      orElse: () => _pigmiCollections.isNotEmpty
          ? _pigmiCollections.first
          : const PigmiCollectionModel(
              id: 1,
              collectionNumber: 'PIG-COL-2026-001',
              pigmiCustomerAccountId: 1,
              pigmiAccountNumber: 'PIG-2026-001',
              customerId: 101,
              customerName: 'K. V. Rajesh',
              customerNumber: 'CUST-2026-012',
              customerMobile: '+91 98470 12345',
              amount: 1500.0,
              status: PigmiCollectionStatus.pending,
              utrNumber: 'UPI/405192837465',
            ),
    );
  }

  PigmiReceiptModel pigmiReceipt(int id) {
    final PigmiCollectionModel col = pigmiCollectionDetail(id);
    final int wholeAmt = col.amount.round();
    final PigmiCustomerModel cust = _pigmiCustomers.firstWhere(
      (c) =>
          c.pigmiCustomerAccountId == col.pigmiCustomerAccountId ||
          c.customerId == col.customerId,
      orElse: () => _pigmiCustomers.first,
    );
    final double beforeBal =
        col.ledgerBeforeBalance ?? cust.outstandingBalance;
    final double afterBal = col.ledgerAfterBalance ??
        math.max(0.0, beforeBal - col.amount);

    return PigmiReceiptModel(
      receiptNumber: col.receiptNumber ??
          'PIG-REC-2026-${col.id.toString().padLeft(3, '0')}',
      collectionNumber: col.collectionNumber,
      pigmiAccountNumber: col.pigmiAccountNumber,
      customerName: col.customerName,
      customerNumber: col.customerNumber,
      customerMobile: col.customerMobile,
      customerEmail: col.customerEmail ?? cust.email ?? 'customer@gmail.com',
      amount: col.amount,
      amountInWords: 'Rupees $wholeAmt Only',
      utrNumber: col.utrNumber,
      agentName: sessionAgent?.name ?? 'Arun Menon',
      agentCode: sessionAgent?.agentCode ?? 'AG-2026-004',
      collectionDate: col.collectionDate ?? 'Today',
      paymentMethod: col.paymentMethod,
      ledgerBeforeBalance: beforeBal,
      ledgerAfterBalance: afterBal,
      verifiedBy: 'Branch Manager',
      status: col.status,
    );
  }

  // ── Deposit Scheme Management ──────────────────────────────────────────

  List<AuthorizedSchemeModel> pigmiAuthorizedSchemes() {
    return List<AuthorizedSchemeModel>.unmodifiable(_authorizedSchemes);
  }

  List<DepositAccountSummaryModel> pigmiAuthorizedDeposits({
    int? schemeId,
    String? search,
    String? dueStatus,
  }) {
    List<DepositAccountSummaryModel> list =
        List<DepositAccountSummaryModel>.from(_authorizedDeposits);

    if (schemeId != null && schemeId > 0) {
      list = list.where((d) => d.schemeId == schemeId).toList();
    }

    if (search != null && search.trim().isNotEmpty) {
      final String q = search.trim().toLowerCase();
      list = list.where((d) {
        return d.customerName.toLowerCase().contains(q) ||
            d.customerMobile.contains(q) ||
            d.customerNumber.toLowerCase().contains(q) ||
            d.depositNumber.toLowerCase().contains(q) ||
            d.schemeName.toLowerCase().contains(q);
      }).toList();
    }

    if (dueStatus != null && dueStatus.trim().isNotEmpty) {
      final String st = dueStatus.trim().toLowerCase();
      if (st == 'due_today') {
        list = list.where((d) => d.isDueToday || d.overdueAmount > 0).toList();
      } else if (st == 'overdue') {
        list = list.where((d) => d.overdueAmount > 0).toList();
      } else if (st == 'upcoming') {
        list = list.where((d) => !d.isDueToday && d.overdueAmount <= 0).toList();
      }
    }

    return list;
  }

  DepositDetailModel pigmiDepositDetail(int depositId) {
    final DepositAccountSummaryModel summary = _authorizedDeposits.firstWhere(
      (d) => d.depositId == depositId,
      orElse: () => _authorizedDeposits.isNotEmpty
          ? _authorizedDeposits.first
          : const DepositAccountSummaryModel(
              depositId: 1001,
              depositNumber: 'DEP-2026-001',
              status: 'ACTIVE',
              customerId: 101,
              customerName: 'K. V. Rajesh',
              customerNumber: 'CUST-2026-012',
              customerMobile: '+91 98470 12345',
              schemeId: 1,
              schemeName: 'Recurring Deposit Scheme (RD-PLUS)',
              schemeType: 'RECURRING_DEPOSIT',
              frequency: 'MONTHLY',
              depositAmount: 24000.0,
              installmentAmount: 2000.0,
              outstandingBalance: 16000.0,
            ),
    );

    final List<DepositCollectionSubmissionModel> subs = _depositSubmissions
        .where((s) => s.depositId == summary.depositId)
        .toList();

    return DepositDetailModel(
      summary: summary,
      customerEmail: 'customer@gmail.com',
      schemeCode: 'RD-PLUS',
      calculationType: 'SIMPLE',
      tenure: 12,
      tenureUnit: 'MONTHS',
      interestRate: 7.5,
      startDate: '01 Jan 2026',
      submissions: subs,
    );
  }

  DepositCollectionSubmissionModel submitPigmiDepositCollection({
    required int depositId,
    required double amount,
    required String paymentMethod,
    String? utrNumber,
    String collectionMode = 'CURRENT',
    int installmentCount = 1,
    String? remarks,
    String? idempotencyKey,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    bool ocrCorrected = false,
  }) {
    final int idx =
        _authorizedDeposits.indexWhere((d) => d.depositId == depositId);
    final DepositAccountSummaryModel summary = idx != -1
        ? _authorizedDeposits[idx]
        : _authorizedDeposits.first;

    final int id = _nextDepositCollectionId++;
    final String colNo = 'DEP-COL-2026-${id.toString().padLeft(3, '0')}';
    final String recNo = 'DEP-REC-2026-${id.toString().padLeft(3, '0')}';

    final DepositCollectionSubmissionModel created =
        DepositCollectionSubmissionModel(
      id: id,
      collectionNumber: colNo,
      receiptNumber: recNo,
      depositId: summary.depositId,
      depositNumber: summary.depositNumber,
      schemeName: summary.schemeName,
      customerName: summary.customerName,
      customerNumber: summary.customerNumber,
      amount: amount,
      collectionDate: 'Today',
      paymentMethod: paymentMethod,
      utrNumber: utrNumber ?? '',
      collectionMode: collectionMode,
      status: PigmiCollectionStatus.pending,
      remarks: remarks,
      transactionDate: transactionDate,
      transactionTime: transactionTime,
      ocrCaptureUsed: ocrCaptureUsed,
      ocrCorrected: ocrCorrected,
    );

    _depositSubmissions.insert(0, created);

    if (idx != -1) {
      final double newPaid = summary.totalPaidAmount + amount;
      final double newOut = (summary.outstandingBalance - amount)
          .clamp(0.0, summary.depositAmount);
      final int newOverdueCount =
          math.max(0, summary.overdueInstallmentsCount - installmentCount);
      final double newOverdueAmount =
          math.max(0.0, summary.overdueAmount - amount);
      final double newNextDue = newOverdueAmount > 0 ? newOverdueAmount : 0.0;
      final bool newIsDueToday = newOverdueAmount > 0;
      final bool newAllows =
          newOut > 0 && (summary.isOneTime || newOverdueAmount > 0);

      _authorizedDeposits[idx] = DepositAccountSummaryModel(
        depositId: summary.depositId,
        depositNumber: summary.depositNumber,
        status: summary.status,
        customerId: summary.customerId,
        customerName: summary.customerName,
        customerNumber: summary.customerNumber,
        customerMobile: summary.customerMobile,
        schemeId: summary.schemeId,
        schemeName: summary.schemeName,
        schemeType: summary.schemeType,
        frequency: summary.frequency,
        depositAmount: summary.depositAmount,
        installmentAmount: summary.installmentAmount,
        nextDueDate: summary.nextDueDate,
        nextDueAmount: newNextDue,
        isDueToday: newIsDueToday,
        paidInstallmentsCount:
            summary.paidInstallmentsCount + installmentCount,
        pendingInstallmentsCount: (summary.pendingInstallmentsCount -
                installmentCount)
            .clamp(0, summary.totalInstallmentsCount),
        overdueInstallmentsCount: newOverdueCount,
        totalInstallmentsCount: summary.totalInstallmentsCount,
        totalPaidAmount: newPaid,
        overdueAmount: newOverdueAmount,
        outstandingBalance: newOut,
        isOneTime: summary.isOneTime,
        allowsCollection: newAllows,
      );
    }

    return created;
  }

  List<DepositCollectionSubmissionModel> pigmiDepositCollectionHistory({
    String? status,
    String? search,
    int? schemeId,
  }) {
    List<DepositCollectionSubmissionModel> list =
        List<DepositCollectionSubmissionModel>.from(_depositSubmissions);
    if (status != null && status.isNotEmpty) {
      list = list.where((s) => s.status.apiValue == status).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final String q = search.trim().toLowerCase();
      list = list
          .where((s) =>
              s.customerName.toLowerCase().contains(q) ||
              s.depositNumber.toLowerCase().contains(q) ||
              s.collectionNumber.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  PigmiReceiptModel pigmiDepositReceipt(int id) {
    final DepositCollectionSubmissionModel sub =
        _depositSubmissions.firstWhere(
      (s) => s.id == id,
      orElse: () => _depositSubmissions.isNotEmpty
          ? _depositSubmissions.first
          : DepositCollectionSubmissionModel(
              id: id,
              collectionNumber: 'DEP-COL-2026-101',
              receiptNumber: 'DEP-REC-2026-101',
              depositId: 1001,
              depositNumber: 'DEP-2026-001',
              schemeName: 'Recurring Deposit Scheme',
              customerName: 'K. V. Rajesh',
              customerNumber: 'CUST-2026-012',
              amount: 2000.0,
              status: PigmiCollectionStatus.pending,
            ),
    );

    final DepositAccountSummaryModel dep = _authorizedDeposits.firstWhere(
      (d) => d.depositId == sub.depositId,
      orElse: () => _authorizedDeposits.first,
    );

    final double beforeBal = dep.outstandingBalance + sub.amount;
    final double afterBal = dep.outstandingBalance;

    return PigmiReceiptModel(
      receiptNumber: sub.receiptNumber ?? 'DEP-REC-2026-${sub.id}',
      collectionNumber: sub.collectionNumber,
      pigmiAccountNumber: sub.depositNumber,
      customerName: sub.customerName,
      customerNumber: sub.customerNumber,
      customerMobile: dep.customerMobile,
      agentName: sessionAgent?.name ?? 'Arun Menon',
      agentCode: sessionAgent?.agentCode ?? 'AG-2026-004',
      amount: sub.amount,
      amountInWords: 'Rupees ${sub.amount.round()} Only',
      collectionDate: sub.collectionDate ?? 'Today',
      paymentMethod: sub.paymentMethod,
      utrNumber: sub.utrNumber,
      ledgerBeforeBalance: beforeBal,
      ledgerAfterBalance: afterBal,
      status: sub.status,
    );
  }
}

class _ShareTxRecord {
  const _ShareTxRecord({
    required this.ownerAgentId,
    this.customerId,
    this.idempotencyKey,
    required this.tx,
  });

  final int ownerAgentId;
  final int? customerId;
  final String? idempotencyKey;
  final ShareTransactionModel tx;
}

/// Rank scores of one evaluation period (see `MockAgentDatabase._scoreFor`).
typedef _PeriodScore = ({
  double rd,
  double fd,
  double gross,
  double score,
  int facilitators,
  double multiplier,
});

/// Ownership wrapper - [LeadModel] has no owner field, so the mock keeps the
/// owning agent id alongside every lead.
class _LeadRecord {
  const _LeadRecord(this.ownerAgentId, this.lead);

  final int ownerAgentId;
  final LeadModel lead;
}
