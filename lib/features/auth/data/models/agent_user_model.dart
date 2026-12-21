import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import '../../../lookups/data/models/agent_rank_model.dart';
import '../../../lookups/data/models/branch_model.dart';

part 'agent_user_model.freezed.dart';
part 'agent_user_model.g.dart';

/// Canonical account status of a Field Agent.
enum AgentAccountStatus {
  active,
  pending,
  inactive,
  rejected,
}

/// Tolerant parser used by the 403 status-trap interceptor.
AgentAccountStatus parseAgentAccountStatus(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'active':
      return AgentAccountStatus.active;
    case 'pending':
      return AgentAccountStatus.pending;
    case 'rejected':
      return AgentAccountStatus.rejected;
    case 'inactive':
    default:
      return AgentAccountStatus.inactive;
  }
}

/// The single user model of the application (Field Agent only).
@freezed
class AgentUser with _$AgentUser {
  const AgentUser._();

  const factory AgentUser({
    required int id,
    required String agentId,
    required String memberCode,
    required String name,
    required String email,
    required String phone,
    @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
    required AgentAccountStatus status,
    String? rejectionReason,
    String? profileImageUrl,
    String? place,
    String? address,
    required DateTime joiningDate,
    required AgentRankSummary rank,
    /// `null` -> the agent is a **Free Field** (cross branch) agent.
    BranchSummary? branch,
    ParentAgentSummary? parentAgent,
    ReportingStaffSummary? reportingStaff,
    @Default(0) int unreadNotificationsCount,
    @Default(false) bool pigmiEnabled,
    @Default(false) bool isPigmiOnly,
  }) = _AgentUser;

  factory AgentUser.fromJson(Map<String, dynamic> json) =>
      _$AgentUserFromJson(_normalizeAgentUserJson(json));

  /// Cross branch agent when no branch is assigned.
  bool get isFreeField => branch == null;

  /// Only `active` agents may enter the application shell.
  bool get isActive => status == AgentAccountStatus.active;

  /// Full name alias.
  String get fullName => name;

  /// Agent code alias.
  String get agentCode => agentId;

  /// Rank name convenience.
  String get rankName => rank.name;

  /// Branch name convenience.
  String? get branchName => branch?.name;

  /// Formatted profile image URL resolved against `AppEnv.apiHost` if relative.
  String? get formattedProfileImageUrl {
    if (profileImageUrl == null || profileImageUrl!.trim().isEmpty) {
      return null;
    }
    final String url = profileImageUrl!.trim();
    if (url.startsWith('http://') ||
        url.startsWith('https://') ||
        url.startsWith('data:') ||
        url.startsWith('file://') ||
        url.startsWith('assets/')) {
      return url;
    }
    final String host = AppEnv.apiHost;
    if (url.startsWith('/')) {
      return '$host$url';
    }
    return '$host/$url';
  }

  /// `AK` from `Arun Kumar`.
  String get initials {
    final List<String> parts =
        name.trim().split(RegExp(r'\s+')).where((String p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    String firstRuneOf(String input) {
      final String trimmed = input.trim();
      return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first);
    }

    if (parts.length == 1) {
      final String first = firstRuneOf(parts.first);
      return first.isEmpty ? '?' : first.toUpperCase();
    }
    final String head = firstRuneOf(parts.first);
    final String tail = firstRuneOf(parts.last);
    if (head.isEmpty || tail.isEmpty) return '?';
    return (head + tail).toUpperCase();
  }
}

/// Reference to the agent that recruited this agent.
@freezed
class ParentAgentSummary with _$ParentAgentSummary {
  const factory ParentAgentSummary({
    required int id,
    required String agentId,
    required String name,
    String? phone,
    String? rankName,
  }) = _ParentAgentSummary;

  factory ParentAgentSummary.fromJson(Map<String, dynamic> json) =>
      _$ParentAgentSummaryFromJson(json);
}

/// Reporting staff assigned to the agent (branch contact for status gates).
@freezed
class ReportingStaffSummary with _$ReportingStaffSummary {
  const factory ReportingStaffSummary({
    required int id,
    required String staffCode,
    required String name,
    String? designation,
    String? phone,
    String? branchName,
  }) = _ReportingStaffSummary;

  factory ReportingStaffSummary.fromJson(Map<String, dynamic> json) =>
      _$ReportingStaffSummaryFromJson(json);
}

Map<String, dynamic> _normalizeAgentUserJson(Map<String, dynamic> json) {
  final Map<String, dynamic> normalized = Map<String, dynamic>.from(json);

  // Normalize id
  final dynamic idVal = normalized['id'] ?? normalized['agent_db_id'];
  normalized['id'] =
      idVal is num ? idVal.toInt() : int.tryParse(idVal?.toString() ?? '1') ?? 1;

  // Normalize agentId
  final dynamic agentIdVal = normalized['agent_id'] ??
      normalized['code'] ??
      normalized['agent_code'] ??
      normalized['id'];
  normalized['agent_id'] = agentIdVal?.toString() ?? 'AG-2026-000';

  // Normalize memberCode
  final dynamic memberCodeVal = normalized['member_code'] ??
      normalized['member_id'] ??
      normalized['agent_id'];
  normalized['member_code'] = memberCodeVal?.toString() ?? 'MC-2026-000';

  // Normalize name, email, phone
  normalized['name'] = normalized['name']?.toString() ?? 'Agent';
  normalized['email'] = normalized['email']?.toString() ?? '';
  normalized['phone'] = normalized['phone']?.toString() ??
      normalized['mobile']?.toString() ??
      '';

  // Normalize profileImageUrl across all common backend keys
  final dynamic profileImageVal = normalized['profile_image_url'] ??
      normalized['profile_image'] ??
      normalized['profile_photo'] ??
      normalized['avatar_url'] ??
      normalized['avatar'] ??
      normalized['photo'] ??
      normalized['image'];
  if (profileImageVal != null && profileImageVal.toString().trim().isNotEmpty) {
    normalized['profile_image_url'] = profileImageVal.toString().trim();
  }

  // Normalize status
  final dynamic statusVal = normalized['status'];
  if (statusVal is String) {
    normalized['status'] = statusVal.toLowerCase();
  } else if (statusVal == null) {
    normalized['status'] = 'active';
  }

  normalized['pigmi_enabled'] = normalized['pigmi_enabled'] == true ||
      normalized['pigmi_enabled'] == 1 ||
      normalized['pigmi_enabled'] == '1';
  normalized['is_pigmi_only'] = normalized['is_pigmi_only'] == true ||
      normalized['is_pigmi_only'] == 1 ||
      normalized['is_pigmi_only'] == '1';

  // Normalize joiningDate
  final dynamic joiningVal =
      normalized['joining_date'] ?? normalized['created_at'];
  if (joiningVal is String && joiningVal.isNotEmpty) {
    try {
      DateTime.parse(joiningVal);
      normalized['joining_date'] = joiningVal;
    } catch (_) {
      normalized['joining_date'] = DateTime.now().toIso8601String();
    }
  } else {
    normalized['joining_date'] = DateTime.now().toIso8601String();
  }

  // Normalize rank
  if (normalized['rank'] is! Map) {
    normalized['rank'] = <String, dynamic>{
      'id': normalized['rank_id'] ?? 1,
      'name': normalized['rank_name'] ?? 'Agent',
      'code': normalized['rank_code'] ?? 'AGT',
      'level': normalized['rank_level'] ?? 1,
      'target_amount': normalized['target_amount'] ?? 0.0,
    };
  } else {
    final Map<String, dynamic> rankMap =
        Map<String, dynamic>.from(normalized['rank'] as Map);
    rankMap['id'] = (rankMap['id'] as num?)?.toInt() ?? 1;
    rankMap['name'] = rankMap['name']?.toString() ?? 'Agent';
    rankMap['code'] = rankMap['code']?.toString() ?? 'AGT';
    rankMap['level'] = (rankMap['level'] as num?)?.toInt() ?? 1;
    rankMap['target_amount'] =
        (rankMap['target_amount'] as num?)?.toDouble() ?? 0.0;
    normalized['rank'] = rankMap;
  }

  // Normalize nested branch, parent_agent, and reporting_staff safely
  if (normalized['branch'] is Map) {
    final Map<String, dynamic> branchMap =
        Map<String, dynamic>.from(normalized['branch'] as Map);
    branchMap['id'] = (branchMap['id'] as num?)?.toInt() ?? 0;
    branchMap['name'] = branchMap['name']?.toString() ?? 'Branch';
    normalized['branch'] = branchMap;
  } else {
    normalized['branch'] = null;
  }

  if (normalized['parent_agent'] is Map) {
    final Map<String, dynamic> parentMap =
        Map<String, dynamic>.from(normalized['parent_agent'] as Map);
    parentMap['id'] = (parentMap['id'] as num?)?.toInt() ?? 0;
    parentMap['agent_id'] = parentMap['agent_id']?.toString() ?? '';
    parentMap['name'] = parentMap['name']?.toString() ?? 'Agent';
    normalized['parent_agent'] = parentMap;
  } else {
    normalized['parent_agent'] = null;
  }

  if (normalized['reporting_staff'] is Map) {
    final Map<String, dynamic> staffMap =
        Map<String, dynamic>.from(normalized['reporting_staff'] as Map);
    staffMap['id'] = (staffMap['id'] as num?)?.toInt() ?? 0;
    staffMap['staff_code'] = staffMap['staff_code']?.toString() ?? '';
    staffMap['name'] = staffMap['name']?.toString() ?? 'Staff';
    normalized['reporting_staff'] = staffMap;
  } else {
    normalized['reporting_staff'] = null;
  }

  return normalized;
}
