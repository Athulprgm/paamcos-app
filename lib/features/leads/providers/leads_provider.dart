import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/leads/data/models/lead_filter_params.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/data/repositories/leads_repository.dart';

final leadFilterParamsProvider =
    StateProvider<LeadFilterParams>((ref) => LeadFilterParams.initial());

final leadsListProvider =
    FutureProvider.autoDispose<LeadPageResult>((ref) async {
  final LeadFilterParams params = ref.watch(leadFilterParamsProvider);
  return ref.watch(leadsRepositoryProvider).fetchLeads(params);
});

final leadDetailProvider =
    FutureProvider.autoDispose.family<LeadModel, int>((ref, id) async {
  return ref.watch(leadsRepositoryProvider).fetchLead(id);
});

class LeadMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<LeadModel> createLead(LeadFormInput input) async {
    state = const AsyncLoading<void>();
    try {
      final LeadModel result =
          await ref.read(leadsRepositoryProvider).createLead(input);
      ref.invalidate(leadsListProvider);
      ref.invalidate(dashboardSummaryProvider);
      state = const AsyncData<void>(null);
      return result;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  Future<LeadModel> updateLead(int id, LeadFormInput input) async {
    state = const AsyncLoading<void>();
    try {
      final LeadModel result =
          await ref.read(leadsRepositoryProvider).updateLead(id, input);
      ref.invalidate(leadsListProvider);
      ref.invalidate(leadDetailProvider(id));
      ref.invalidate(dashboardSummaryProvider);
      state = const AsyncData<void>(null);
      return result;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  Future<LeadModel> quickStatus(int id, LeadStatus status, {DateTime? followUpDate, String? note}) async {
    state = const AsyncLoading<void>();
    try {
      final LeadModel result = await ref
          .read(leadsRepositoryProvider)
          .quickStatus(id, status, followUpDate: followUpDate, note: note);
      ref.invalidate(leadsListProvider);
      ref.invalidate(leadDetailProvider(id));
      ref.invalidate(dashboardSummaryProvider);
      state = const AsyncData<void>(null);
      return result;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  Future<void> deleteLead(int id) async {
    state = const AsyncLoading<void>();
    try {
      await ref.read(leadsRepositoryProvider).deleteLead(id);
      ref.invalidate(leadsListProvider);
      ref.invalidate(dashboardSummaryProvider);
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }
}

final leadMutationNotifierProvider =
    AsyncNotifierProvider<LeadMutationNotifier, void>(
  LeadMutationNotifier.new,
);
