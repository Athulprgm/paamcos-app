import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import '../../../auth/data/models/agent_user_model.dart';
import '../../../lookups/data/models/agent_rank_model.dart';
import '../../../lookups/data/models/branch_model.dart';

part 'downline_agent_model.freezed.dart';
part 'downline_agent_model.g.dart';

/// A direct downline agent (`parent_agent_id == currentAgent.id`).
///
/// Read-only everywhere except the recruit flow.
@freezed
class DownlineAgentModel with _$DownlineAgentModel {
  const DownlineAgentModel._();

  const factory DownlineAgentModel({
    required int id,
    required int parentAgentId,
    required String agentId,
    required String memberCode,
    required String name,
    required String email,
    required String phone,
    @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
    required AgentAccountStatus status,
    required AgentRankSummary rank,
    /// `null` -> the downline is a **Free Field** agent.
    BranchSummary? branch,
    String? place,
    String? address,
    required DateTime joiningDate,
    String? profileImageUrl,
    @Default(0) int totalLeadsCount,
    @Default(0) int convertedLeadsCount,
    @Default(0.0) double totalCollectionAmount,
  }) = _DownlineAgentModel;

  factory DownlineAgentModel.fromJson(Map<String, dynamic> json) =>
      _$DownlineAgentModelFromJson(_normalizeDownlineAgentJson(json));

  bool get isFreeField => branch == null;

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
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    String firstOf(String input) {
      final String trimmed = input.trim();
      return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first);
    }

    if (parts.length == 1) {
      final String head = firstOf(parts.first);
      return head.isEmpty ? '?' : head.toUpperCase();
    }
    final String head = firstOf(parts.first);
    final String tail = firstOf(parts.last);
    if (head.isEmpty || tail.isEmpty) return '?';
    return (head + tail).toUpperCase();
  }
}

Map<String, dynamic> _normalizeDownlineAgentJson(Map<String, dynamic> json) {
  final Map<String, dynamic> normalized = Map<String, dynamic>.from(json);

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

  return normalized;
}
