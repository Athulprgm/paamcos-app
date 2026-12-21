import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/profile/data/models/agent_profile_change_request_model.dart';
import 'package:multicred_agent/features/profile/data/repositories/profile_repository.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

/// UI state of the profile mutations.
class ProfileMutationState {
  const ProfileMutationState({
    this.isUpdatingProfile = false,
    this.isUpdatingAddress = false,
    this.isSubmittingRequest = false,
    this.isChangingPassword = false,
    this.successMessage,
  });

  final bool isUpdatingProfile;
  final bool isUpdatingAddress;
  final bool isSubmittingRequest;
  final bool isChangingPassword;
  final String? successMessage;

  bool get isBusy =>
      isUpdatingProfile ||
      isUpdatingAddress ||
      isSubmittingRequest ||
      isChangingPassword;

  ProfileMutationState copyWith({
    bool? isUpdatingProfile,
    bool? isUpdatingAddress,
    bool? isSubmittingRequest,
    bool? isChangingPassword,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return ProfileMutationState(
      isUpdatingProfile: isUpdatingProfile ?? this.isUpdatingProfile,
      isUpdatingAddress: isUpdatingAddress ?? this.isUpdatingAddress,
      isSubmittingRequest: isSubmittingRequest ?? this.isSubmittingRequest,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

/// Fetches the profile change requests submitted by the logged-in agent.
final profileChangeRequestsProvider =
    FutureProvider.autoDispose<List<AgentProfileChangeRequest>>((ref) async {
  final AgentUser? agent = ref.watch(authNotifierProvider).valueOrNull;
  if (agent == null) return <AgentProfileChangeRequest>[];
  return ref.watch(profileRepositoryProvider).getChangeRequests(agentId: agent.id);
});

/// Fetches the agent's digital equity share card and approved invoices.
final profileShareCardProvider =
    FutureProvider.autoDispose<ShareProfileCardBundle?>((ref) async {
  final AgentUser? agent = ref.watch(authNotifierProvider).valueOrNull;
  if (agent == null) return null;
  return ref.watch(profileRepositoryProvider).fetchShareCard(agent: agent);
});

/// Orchestrates address updates, change requests, and password changes.
class ProfileMutationNotifier extends AsyncNotifier<ProfileMutationState> {
  @override
  Future<ProfileMutationState> build() async => const ProfileMutationState();

  /// Directly updates the residential address.
  Future<bool> updateAddress(String address) async {
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (agent == null) return false;

    state = AsyncData<ProfileMutationState>(
      (state.valueOrNull ?? const ProfileMutationState())
          .copyWith(isUpdatingAddress: true, clearSuccess: true),
    );

    try {
      final AgentUser updated = await ref
          .read(profileRepositoryProvider)
          .updateAddress(agentId: agent.id, address: address);

      ref.read(authNotifierProvider.notifier).updateLocalUser(updated);
      ref.invalidate(dashboardSummaryProvider);

      state = const AsyncData<ProfileMutationState>(
        ProfileMutationState(
          successMessage: 'Residential address saved successfully.',
        ),
      );
      return true;
    } catch (_) {
      state = const AsyncData<ProfileMutationState>(ProfileMutationState());
      rethrow;
    }
  }

  /// Submits a change request to Superadmin for locked credentials.
  Future<bool> submitChangeRequest({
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
    final AgentUser? agent = ref.read(authNotifierProvider).valueOrNull;
    if (agent == null) return false;

    state = AsyncData<ProfileMutationState>(
      (state.valueOrNull ?? const ProfileMutationState())
          .copyWith(isSubmittingRequest: true, clearSuccess: true),
    );

    try {
      await ref.read(profileRepositoryProvider).submitChangeRequest(
            agentId: agent.id,
            name: name,
            phone: phone,
            email: email,
            emailAction: emailAction,
            place: place,
            reason: reason,
            supportingLink: supportingLink,
            isUrgent: isUrgent,
            profileImage: profileImage,
          );

      ref.invalidate(profileChangeRequestsProvider);

      state = const AsyncData<ProfileMutationState>(
        ProfileMutationState(
          successMessage: 'Change request submitted to Superadmin for approval.',
        ),
      );
      return true;
    } catch (_) {
      state = const AsyncData<ProfileMutationState>(ProfileMutationState());
      rethrow;
    }
  }

  /// Legacy profile updater.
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
        ProfileMutationState(successMessage: 'Password updated successfully.'),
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
