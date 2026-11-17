import 'package:freezed_annotation/freezed_annotation.dart';

part 'recruit_agent_request.freezed.dart';
part 'recruit_agent_request.g.dart';

/// Multipart payload for `POST /api/v1/agent/downlines`.
///
/// `profileImagePath` is a local file path consumed by `FormData.fromFile`.
/// The created agent always lands in `pending` status.
@freezed
class RecruitAgentRequest with _$RecruitAgentRequest {
  const factory RecruitAgentRequest({
    required String agentId,
    required String name,
    required String email,
    required String phone,
    /// Optional - minimum 6 characters when provided.
    String? password,
    required int rankId,
    /// `null` -> Free Field downline.
    int? branchId,
    String? place,
    String? address,
    required DateTime joiningDate,
    /// Local path of the cropped 1:1 profile image (optional).
    String? profileImagePath,
    @Default(true) bool sendWelcomeEmail,
  }) = _RecruitAgentRequest;

  factory RecruitAgentRequest.fromJson(Map<String, dynamic> json) =>
      _$RecruitAgentRequestFromJson(json);
}
