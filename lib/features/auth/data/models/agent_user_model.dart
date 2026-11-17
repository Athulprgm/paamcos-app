import 'package:freezed_annotation/freezed_annotation.dart';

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
  }) = _AgentUser;

  factory AgentUser.fromJson(Map<String, dynamic> json) =>
      _$AgentUserFromJson(json);

  /// Cross branch agent when no branch is assigned.
  bool get isFreeField => branch == null;

  /// Only `active` agents may enter the application shell.
  bool get isActive => status == AgentAccountStatus.active;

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
