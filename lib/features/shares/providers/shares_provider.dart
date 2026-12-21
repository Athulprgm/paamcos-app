import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/data/repositories/shares_repository.dart';

final shareHolderTypeFilterProvider =
    StateProvider<ShareHolderType?>((ref) => null);

final shareStatusFilterProvider =
    StateProvider<ShareTransactionStatus?>((ref) => null);

final shareSearchQueryProvider = StateProvider<String>((ref) => '');

final shareSummaryProvider =
    FutureProvider.autoDispose<ShareSummaryModel>((ref) {
  return ref.watch(sharesRepositoryProvider).fetchSummary();
});

final shareCustomersProvider =
    FutureProvider.autoDispose<List<ShareCustomerOption>>((ref) {
  return ref.watch(sharesRepositoryProvider).fetchCustomers();
});

final shareTransactionsProvider =
    FutureProvider.autoDispose<ShareTransactionsPageResult>((ref) {
  final ShareHolderType? holderType = ref.watch(shareHolderTypeFilterProvider);
  final ShareTransactionStatus? status = ref.watch(shareStatusFilterProvider);
  final String search = ref.watch(shareSearchQueryProvider);

  return ref.watch(sharesRepositoryProvider).fetchTransactions(
        ShareFilterParams(
          holderType: holderType,
          status: status,
          search: search,
        ),
      );
});

final shareTransactionDetailProvider =
    FutureProvider.autoDispose.family<ShareTransactionModel, int>((ref, int id) {
  return ref.watch(sharesRepositoryProvider).fetchTransaction(id);
});

final shareCertificateProvider =
    FutureProvider.autoDispose.family<ShareCertificateModel, int>((ref, int id) {
  return ref.watch(sharesRepositoryProvider).fetchCertificate(id);
});

final shareReceiptProvider =
    FutureProvider.autoDispose.family<ShareReceiptModel, int>((ref, int id) {
  return ref.watch(sharesRepositoryProvider).fetchReceipt(id);
});

final shareInvoiceProvider =
    FutureProvider.autoDispose.family<ShareInvoiceModel, int>((ref, int id) {
  return ref.watch(sharesRepositoryProvider).fetchInvoice(id);
});

class SharePurchaseNotifier extends AutoDisposeAsyncNotifier<ShareTransactionModel?> {
  @override
  Future<ShareTransactionModel?> build() async => null;

  Future<ShareTransactionModel> submit(SharePurchaseInput input) async {
    state = const AsyncValue<ShareTransactionModel?>.loading();
    try {
      final ShareTransactionModel tx =
          await ref.read(sharesRepositoryProvider).purchaseShares(input);
      state = AsyncValue<ShareTransactionModel?>.data(tx);
      ref.invalidate(shareSummaryProvider);
      ref.invalidate(shareTransactionsProvider);
      ref.invalidate(shareCustomersProvider);
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(profileShareCardProvider);
      return tx;
    } catch (e, st) {
      state = AsyncValue<ShareTransactionModel?>.error(e, st);
      rethrow;
    }
  }
}

final sharePurchaseNotifierProvider =
    AutoDisposeAsyncNotifierProvider<SharePurchaseNotifier, ShareTransactionModel?>(
  SharePurchaseNotifier.new,
);
