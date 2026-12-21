import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/support/data/models/support_ticket_model.dart';
import 'package:multicred_agent/features/support/data/repositories/support_repository.dart';

/// Currently selected status filter on the Help & Support screen.
final supportStatusFilterProvider = StateProvider.autoDispose<String>((ref) {
  return 'all';
});

/// Fetches the agent's support tickets for the active status filter.
final supportTicketsProvider =
    FutureProvider.autoDispose<SupportTicketListResponse>((ref) async {
  final String status = ref.watch(supportStatusFilterProvider);
  return ref.watch(supportRepositoryProvider).listTickets(status: status);
});

/// Fetches a single support ticket with its full message conversation.
final supportTicketDetailProvider =
    FutureProvider.autoDispose.family<SupportTicket, int>((ref, int id) async {
  return ref.watch(supportRepositoryProvider).getTicket(id);
});
