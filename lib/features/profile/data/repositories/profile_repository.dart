import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

/// Profile & security endpoints.
///
/// * `PUT  /api/v1/agent/profile` (direct address edit)
/// * `PUT  /api/v1/agent/profile/password` (change password)
/// * `GET  /api/v1/agent/profile/requests` (change requests history)
/// * `POST /api/v1/agent/profile/requests` (submit change request)
class ProfileRepository {
  const ProfileRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  /// Directly updates residential address (`PUT /api/v1/agent/profile`).
  Future<AgentUser> updateAddress({
    required int agentId,
    required String address,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return MockAgentDatabase.instance.updateAddress(
        agentId: agentId,
        address: address,
      );
    }

    try {
      final Response<dynamic> response = await dio.put<dynamic>(
        ApiEndpoints.profile,
        data: <String, dynamic>{
          'address': address,
        },
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return AgentUser.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  /// Lists all profile change requests submitted by this agent.
  Future<List<AgentProfileChangeRequest>> getChangeRequests({
    required int agentId,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MockAgentDatabase.instance.getProfileChangeRequests(agentId);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.profileRequests,
      );
      final dynamic data = response.data;
      final dynamic list = data is Map ? (data['data'] ?? <dynamic>[]) : data;
      if (list is List) {
        return list
            .map((dynamic item) => AgentProfileChangeRequest.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList();
      }
      return <AgentProfileChangeRequest>[];
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  /// Submits a change request to Superadmin for locked credentials.
  Future<AgentProfileChangeRequest> submitChangeRequest({
    required int agentId,
    String? name,
    String? phone,
    String? email,
    String? emailAction,
    String? place,
    String? reason,
    String? supportingLink,
    bool isUrgent = false,
    XFile? profileImage,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return MockAgentDatabase.instance.submitProfileChangeRequest(
        agentId: agentId,
        name: name,
        phone: phone,
        email: email,
        emailAction: emailAction,
        place: place,
        profileImageUrl: profileImage?.path,
        reason: reason,
        supportingLink: supportingLink,
        isUrgent: isUrgent,
      );
    }

    try {
      final Map<String, dynamic> fields = <String, dynamic>{
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (emailAction != null && emailAction.isNotEmpty) 'email_action': emailAction,
        if (place != null && place.trim().isNotEmpty) 'place': place.trim(),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        if (supportingLink != null && supportingLink.trim().isNotEmpty)
          'supporting_link': supportingLink.trim(),
        'is_urgent': isUrgent ? '1' : '0',
      };

      if (profileImage != null) {
        fields['profile_image'] = await MultipartFile.fromFile(
          profileImage.path,
          filename: profileImage.path.split(RegExp(r'[\\/]')).last,
        );
      }

      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.profileRequests,
        data: FormData.fromMap(fields),
      );

      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return AgentProfileChangeRequest.fromJson(
          Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  /// Updates name / email / profile photo (deprecated institutional legacy).
  Future<AgentUser> updateProfile({
    required int agentId,
    required String name,
    required String email,
    XFile? profileImage,
    bool removeProfileImage = false,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      final String? avatarUrl = removeProfileImage
          ? null
          : (profileImage != null
              ? 'https://i.pravatar.cc/300?u=${Uri.encodeComponent(email)}'
              : null);
      return MockAgentDatabase.instance.updateProfile(
        agentId: agentId,
        name: name,
        email: email,
        profileImageUrl: avatarUrl,
        removeProfileImage: removeProfileImage,
      );
    }

    try {
      final Map<String, dynamic> fields = <String, dynamic>{
        'name': name,
        'email': email,
        if (removeProfileImage) 'remove_profile_image': '1',
      };
      if (profileImage != null) {
        fields['profile_image'] = await MultipartFile.fromFile(
          profileImage.path,
          filename: profileImage.path.split(RegExp(r'[\\/]')).last,
        );
      }

      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.profile,
        data: FormData.fromMap(fields),
      );
      final dynamic data = response.data;
      final dynamic payload = data is Map ? (data['data'] ?? data) : data;
      return AgentUser.fromJson(Map<String, dynamic>.from(payload as Map));
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  /// `POST /api/v1/agent/profile/password`
  Future<void> changePassword({
    required int agentId,
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      MockAgentDatabase.instance.changePassword(
        agentId: agentId,
        currentPassword: currentPassword,
        password: password,
      );
      return;
    }

    try {
      await dio.post<dynamic>(
        ApiEndpoints.profilePassword,
        data: <String, dynamic>{
          'current_password': currentPassword,
          'new_password': password,
          'new_password_confirmation': passwordConfirmation,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  /// Fetches the agent's digital Share Card and approved Share Invoices
  /// (`GET /api/v1/agent/profile/share-card`).
  Future<ShareProfileCardBundle> fetchShareCard({
    required AgentUser agent,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.shareProfileBundle(agent);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.profileShareCard,
      );
      final Map<String, dynamic> raw =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> payload = raw['data'] is Map
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : raw;
      return ShareProfileCardBundle.fromJson(payload);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

/// Profile repository singleton.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(dio: ref.watch(dioProvider), ref: ref);
});
