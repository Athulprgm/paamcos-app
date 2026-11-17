import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/profile/data/repositories/profile_repository.dart';

/// UI state of the profile mutations.
class ProfileMutationState {
  const ProfileMutationState({
    this.isUpdatingProfile = false,
    this.isChangingPassword = false,
    this.successMessage,
  });

  final bool isUpdatingProfile;
  final bool isChangingPassword;
  final String? successMessage;

  bool get isBusy => isUpdatingProfile || isChangingPassword;

  ProfileMutationState copyWith({
    bool? isUpdatingProfile,
    bool? isChangingPassword,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return ProfileMutationState(
      isUpdatingProfile: isUpdatingProfile ?? this.isUpdatingProfile,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

/// Orchestrates `POST /profile` and `PUT /profile/password`.
///
/// Cross-feature invalidation (spec §7):
/// * profile updated -> `authNotifier.updateLocalUser()` + invalidate
///   `dashboardSummaryProvider`
class ProfileMutationNotifier extends AsyncNotifier<ProfileMutationState> {
  @override
  Future<ProfileMutationState> build() async => const ProfileMutationState();

  /// Returns `true` when the update succeeded (the caller pops the screen).
  Future<bool> updateProfile({
    required String name,
    required String email,
    XFile? profileImage,
    bool removeProfileImage = false,
  }) async {
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (agent == null) return false;

    state = AsyncData<ProfileMutationState>(
      (state.valueOrNull ?? const ProfileMutationState())
          .copyWith(isUpdatingProfile: true, clearSuccess: true),
    );

    try {
      final AgentUser updated = await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            agentId: agent.id,
            name: name,
            email: email,
            profileImage: profileImage,
            removeProfileImage: removeProfileImage,
          );

      // Spec §7 - update the session directly + refresh the dashboard.
      ref.read(authNotifierProvider.notifier).updateLocalUser(updated);
      ref.invalidate(dashboardSummaryProvider);

      state = const AsyncData<ProfileMutationState>(
        ProfileMutationState(successMessage: 'Profile updated successfully.'),
      );
      return true;
    } catch (_) {
      state = const AsyncData<ProfileMutationState>(ProfileMutationState());
      rethrow;
    }
  }

  /// Returns `true` when the password change succeeded.
  Future<bool> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (agent == null) return false;

    state = AsyncData<ProfileMutationState>(
      (state.valueOrNull ?? const ProfileMutationState())
          .copyWith(isChangingPassword: true, clearSuccess: true),
    );

    try {
      await ref.read(profileRepositoryProvider).changePassword(
            agentId: agent.id,
            currentPassword: currentPassword,
            password: password,
            passwordConfirmation: passwordConfirmation,
          );
      state = const AsyncData<ProfileMutationState>(
        ProfileMutationState(successMessage: 'Password changed successfully.'),
      );
      return true;
    } catch (_) {
      state = const AsyncData<ProfileMutationState>(ProfileMutationState());
      rethrow;
    }
  }

  /// Clears the transient success message.
  void clearSuccess() {
    final ProfileMutationState? current = state.valueOrNull;
    if (current == null || current.successMessage == null) return;
    state = AsyncData<ProfileMutationState>(current.copyWith(clearSuccess: true));
  }
}

/// Profile mutation provider.
final profileMutationNotifierProvider =
    AsyncNotifierProvider<ProfileMutationNotifier, ProfileMutationState>(
  ProfileMutationNotifier.new,
);
