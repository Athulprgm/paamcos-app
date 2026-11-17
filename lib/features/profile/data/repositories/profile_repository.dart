import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';

/// Profile & security endpoints.
///
/// * `POST /api/v1/agent/profile` (multipart)
/// * `PUT  /api/v1/agent/profile/password`
class ProfileRepository {
  const ProfileRepository({required this.dio});

  final Dio dio;

  /// Updates name / email / profile photo (1:1, <= 5MB, already validated by
  /// `ImageUploadHelper` before reaching this layer).
  Future<AgentUser> updateProfile({
    required int agentId,
    required String name,
    required String email,
    XFile? profileImage,
    bool removeProfileImage = false,
  }) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      // Mock mode swaps in a deterministic avatar URL so the change is
      // visible without a real upload endpoint.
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

  /// `PUT /api/v1/agent/profile/password`
  Future<void> changePassword({
    required int agentId,
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (kUseMockApi) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      MockAgentDatabase.instance.changePassword(
        agentId: agentId,
        currentPassword: currentPassword,
        password: password,
      );
      return;
    }

    try {
      await dio.put<dynamic>(
        ApiEndpoints.profilePassword,
        data: <String, dynamic>{
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

/// Profile repository singleton.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(dio: ref.watch(dioProvider));
});
