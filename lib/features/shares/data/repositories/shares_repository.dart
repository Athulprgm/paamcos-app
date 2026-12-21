import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

class SharesRepository {
  const SharesRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  AgentUser get _currentAgent =>
      ref.read(authNotifierProvider).valueOrNull ??
      MockAgentDatabase.instance.sessionAgent ??
      MockAgentDatabase.instance.primaryDemoAgent;

  Future<ShareSummaryModel> fetchSummary() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.shareSummary(_currentAgent);
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.sharesSummary);
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return ShareSummaryModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<List<ShareCustomerOption>> fetchCustomers() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.shareCustomers(_currentAgent);
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.sharesCustomers);
      final dynamic data = response.data;
      final dynamic list = data is Map ? data['data'] : data;
      if (list is! List) return const <ShareCustomerOption>[];
      return list
          .map(
            (dynamic e) => ShareCustomerOption.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareTransactionsPageResult> fetchTransactions(
    ShareFilterParams params,
  ) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.shareTransactionsPage(
        agent: _currentAgent,
        holderType: params.holderType,
        status: params.status,
        search: params.search,
        page: params.page,
        perPage: params.perPage,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.sharesTransactions,
        queryParameters: params.toQuery(),
      );
      return ShareTransactionsPageResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareTransactionModel> purchaseShares(
    SharePurchaseInput input,
  ) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.purchaseShares(_currentAgent, input);
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.sharesPurchase,
        data: input.toJson(),
      );
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return ShareTransactionModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareTransactionModel> fetchTransaction(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final ShareTransactionModel? item =
          MockAgentDatabase.instance.shareTransaction(id);
      if (item == null) throw Exception('Share transaction #$id not found');
      return item;
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.shareTransactionById(id));
      final dynamic data = response.data;
      final dynamic payload =
          (data is Map && data['data'] is Map) ? data['data'] : data;
      return ShareTransactionModel.fromJson(
        Map<String, dynamic>.from(payload as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareCertificateModel> fetchCertificate(int transactionId) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.shareCertificate(transactionId);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.shareTransactionCertificate(transactionId),
      );
      return ShareCertificateModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareReceiptModel> fetchReceipt(int transactionId) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.shareReceipt(transactionId);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.shareTransactionReceipt(transactionId),
      );
      return ShareReceiptModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<ShareInvoiceModel> fetchInvoice(int transactionId) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.shareInvoice(transactionId);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.shareTransactionInvoice(transactionId),
      );
      final Map<String, dynamic> raw =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> payload = raw['data'] is Map
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : raw;
      return ShareInvoiceModel.fromJson(payload);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<bool> sendInvoiceEmail({
    required int transactionId,
    String? email,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return true;
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.shareSendInvoiceEmail(transactionId),
        data: <String, dynamic>{
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final sharesRepositoryProvider = Provider<SharesRepository>((ref) {
  return SharesRepository(dio: ref.watch(dioProvider), ref: ref);
});
