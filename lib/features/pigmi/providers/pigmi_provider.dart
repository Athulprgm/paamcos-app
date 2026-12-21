import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/data/repositories/pigmi_repository.dart';

final pigmiRepositoryProvider = Provider<PigmiRepository>((ref) {
  return PigmiRepository(dio: ref.watch(dioProvider), ref: ref);
});

final pigmiDashboardProvider = FutureProvider.autoDispose<PigmiDashboardModel>(
  (ref) => ref.read(pigmiRepositoryProvider).fetchDashboard(),
);

final pigmiCustomerSearchProvider = StateProvider<String>((ref) => '');

final pigmiCustomerFilterProvider = StateProvider<String>((ref) => '');

final pigmiAllCustomersProvider =
    FutureProvider.autoDispose<PigmiCustomersPageModel>((ref) {
  return ref.read(pigmiRepositoryProvider).fetchCustomers();
});

final pigmiCustomersProvider =
    FutureProvider.autoDispose<PigmiCustomersPageModel>((ref) {
  final String search = ref.watch(pigmiCustomerSearchProvider);
  final String filter = ref.watch(pigmiCustomerFilterProvider);
  return ref.read(pigmiRepositoryProvider).fetchCustomers(
        search: search.isEmpty ? null : search,
        filter: filter.isEmpty ? null : filter,
      );
});

final pigmiCustomerDetailProvider = FutureProvider.autoDispose
    .family<PigmiCustomerDetailModel, int>((ref, int id) {
  return ref.read(pigmiRepositoryProvider).fetchCustomerDetail(id);
});

final pigmiHistoryStatusFilterProvider =
    StateProvider<PigmiCollectionStatus?>((ref) => null);

final pigmiHistoryPaymentMethodProvider = StateProvider<String?>((ref) => null);

final pigmiHistorySearchProvider = StateProvider<String>((ref) => '');

final pigmiCollectionsProvider =
    FutureProvider.autoDispose<PigmiCollectionsPageResult>((ref) {
  final PigmiCollectionStatus? status =
      ref.watch(pigmiHistoryStatusFilterProvider);
  final String? paymentMethod = ref.watch(pigmiHistoryPaymentMethodProvider);
  final String search = ref.watch(pigmiHistorySearchProvider);
  return ref.read(pigmiRepositoryProvider).fetchCollections(
        status: status,
        paymentMethod: paymentMethod,
        search: search.isEmpty ? null : search,
      );
});

final pigmiCollectionDetailProvider =
    FutureProvider.autoDispose.family<PigmiCollectionModel, int>((ref, int id) {
  return ref.read(pigmiRepositoryProvider).fetchCollectionDetail(id);
});

final pigmiReceiptProvider =
    FutureProvider.autoDispose.family<PigmiReceiptModel, int>((ref, int id) {
  return ref.read(pigmiRepositoryProvider).fetchReceipt(id);
});

class PigmiSubmitNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<PigmiCollectionModel> submit({
    required int pigmiCustomerAccountId,
    required int customerId,
    required double amount,
    String? utrNumber,
    String paymentMethod = 'UPI',
    bool allowAdvance = false,
    String? customerEmail,
    bool sendEmail = true,
    String? remarks,
    String? idempotencyKey,
    XFile? screenshot,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final PigmiCollectionModel created =
          await ref.read(pigmiRepositoryProvider).submitCollection(
                pigmiCustomerAccountId: pigmiCustomerAccountId,
                customerId: customerId,
                amount: amount,
                utrNumber: utrNumber,
                paymentMethod: paymentMethod,
                allowAdvance: allowAdvance,
                customerEmail: customerEmail,
                sendEmail: sendEmail,
                remarks: remarks,
                idempotencyKey: idempotencyKey,
                screenshot: screenshot,
                transactionDate: transactionDate,
                transactionTime: transactionTime,
                ocrCaptureUsed: ocrCaptureUsed,
                ocrRawUtr: ocrRawUtr,
                ocrRawDate: ocrRawDate,
                ocrRawTime: ocrRawTime,
                ocrCorrected: ocrCorrected,
                ocrCorrectionFields: ocrCorrectionFields,
                ocrWarnings: ocrWarnings,
              );
      ref.invalidate(pigmiDashboardProvider);
      ref.invalidate(pigmiCustomersProvider);
      ref.invalidate(pigmiAllCustomersProvider);
      ref.invalidate(pigmiCollectionsProvider);
      state = const AsyncData<void>(null);
      return created;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }
}

final pigmiSubmitNotifierProvider =
    AutoDisposeAsyncNotifierProvider<PigmiSubmitNotifier, void>(
  PigmiSubmitNotifier.new,
);

class PigmiCustomerMutationNotifier extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<PigmiCustomerModel> create({
    required String name,
    required String mobile,
    double? dailyExpectedAmount,
    double? targetAmount,
    String? email,
    String? address,
    String? pinCode,
    String? notes,
    String? dob,
    int? age,
    String? idType,
    String? idNumber,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final PigmiCustomerModel created =
          await ref.read(pigmiRepositoryProvider).createCustomer(
                name: name,
                mobile: mobile,
                dailyExpectedAmount: dailyExpectedAmount,
                targetAmount: targetAmount,
                email: email,
                address: address,
                pinCode: pinCode,
                notes: notes,
                dob: dob,
                age: age,
                idType: idType,
                idNumber: idNumber,
              );
      ref.invalidate(pigmiDashboardProvider);
      ref.invalidate(pigmiCustomersProvider);
      ref.invalidate(pigmiAllCustomersProvider);
      state = const AsyncData<void>(null);
      return created;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  Future<PigmiCustomerModel> updateCustomer(
    int id, {
    required String name,
    required String mobile,
    double? dailyExpectedAmount,
    double? targetAmount,
    String? email,
    String? address,
    String? pinCode,
    String? notes,
    String? dob,
    int? age,
    String? idType,
    String? idNumber,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final PigmiCustomerModel updated =
          await ref.read(pigmiRepositoryProvider).updateCustomer(
                id,
                name: name,
                mobile: mobile,
                dailyExpectedAmount: dailyExpectedAmount,
                targetAmount: targetAmount,
                email: email,
                address: address,
                pinCode: pinCode,
                notes: notes,
                dob: dob,
                age: age,
                idType: idType,
                idNumber: idNumber,
              );
      ref.invalidate(pigmiDashboardProvider);
      ref.invalidate(pigmiCustomersProvider);
      ref.invalidate(pigmiAllCustomersProvider);
      ref.invalidate(pigmiCustomerDetailProvider(id));
      state = const AsyncData<void>(null);
      return updated;
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }
}

final pigmiCustomerMutationProvider =
    AutoDisposeAsyncNotifierProvider<PigmiCustomerMutationNotifier, void>(
  PigmiCustomerMutationNotifier.new,
);

// ── Deposit Schemes Collection Providers ────────────────────────────────────

final pigmiAuthorizedSchemesProvider =
    FutureProvider.autoDispose<List<AuthorizedSchemeModel>>(
  (ref) => ref.read(pigmiRepositoryProvider).fetchAuthorizedSchemes(),
);

final depositSchemeFilterProvider = StateProvider<int?>((ref) => null);
final depositDueStatusFilterProvider = StateProvider<String?>((ref) => null);
final depositSearchProvider = StateProvider<String>((ref) => '');

final pigmiAuthorizedDepositsProvider =
    FutureProvider.autoDispose<List<DepositAccountSummaryModel>>((ref) {
  final int? schemeId = ref.watch(depositSchemeFilterProvider);
  final String? dueStatus = ref.watch(depositDueStatusFilterProvider);
  final String search = ref.watch(depositSearchProvider);
  return ref.read(pigmiRepositoryProvider).fetchAuthorizedDeposits(
        schemeId: schemeId,
        dueStatus: dueStatus,
        search: search.isEmpty ? null : search,
      );
});

final depositCollectionHistoryProvider =
    FutureProvider.autoDispose<List<DepositCollectionSubmissionModel>>((ref) {
  return ref.read(pigmiRepositoryProvider).fetchDepositCollectionHistory();
});

final allAuthorizedDepositsProvider =
    FutureProvider.autoDispose<List<DepositAccountSummaryModel>>((ref) {
  return ref.read(pigmiRepositoryProvider).fetchAuthorizedDeposits();
});

final depositDetailProvider =
    FutureProvider.autoDispose.family<DepositDetailModel, int>((ref, int id) {
  return ref.read(pigmiRepositoryProvider).fetchDepositDetail(id);
});

final depositReceiptProvider =
    FutureProvider.autoDispose.family<PigmiReceiptModel, int>((ref, int id) {
  return ref.read(pigmiRepositoryProvider).fetchDepositReceipt(id);
});
