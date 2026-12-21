import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/mock/mock_agent_database.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';

class PigmiRepository {
  const PigmiRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  Future<PigmiDashboardModel> fetchDashboard() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.pigmiDashboard();
    }

    try {
      final Response<dynamic> response =
          await dio.get<dynamic>(ApiEndpoints.pigmiDashboard);
      return PigmiDashboardModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCustomersPageModel> fetchCustomers({
    String? search,
    String? filter,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiCustomers(
        search: search,
        filter: filter,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiCustomers,
        queryParameters: <String, dynamic>{
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (filter != null && filter.trim().isNotEmpty)
            'filter': filter.trim(),
        },
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final List<dynamic> rawList =
          map['data'] as List<dynamic>? ?? const <dynamic>[];
      return PigmiCustomersPageModel(
        customers: rawList
            .map(
              (dynamic e) => PigmiCustomerModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        limits: PigmiLimitsModel.fromJson(
          map['limits'] is Map
              ? Map<String, dynamic>.from(map['limits'] as Map)
              : <String, dynamic>{},
        ),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCustomerDetailModel> fetchCustomerDetail(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiCustomerDetail(id);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiCustomerById(id),
      );
      return PigmiCustomerDetailModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCustomerModel> createCustomer({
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
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.createPigmiCustomer(
        name: name,
        mobile: mobile,
        dailyExpectedAmount: dailyExpectedAmount ?? 0.0,
        targetAmount: targetAmount,
        email: email,
        address: address,
        pinCode: pinCode,
        notes: notes,
        dob: dob,
        idType: idType,
        idNumber: idNumber,
      );
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.pigmiCustomers,
        data: <String, dynamic>{
          'name': name.trim(),
          'mobile': mobile.trim(),
          if (dailyExpectedAmount != null && dailyExpectedAmount > 0)
            'daily_expected_amount': dailyExpectedAmount,
          if (targetAmount != null) 'target_amount': targetAmount,
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          if (address != null && address.trim().isNotEmpty)
            'address': address.trim(),
          if (pinCode != null && pinCode.trim().isNotEmpty)
            'pin_code': pinCode.trim(),
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
          if (dob != null && dob.trim().isNotEmpty) 'dob': dob.trim(),
          if (age != null) 'age': age,
          if (idType != null && idType.trim().isNotEmpty)
            'id_type': idType.trim(),
          if (idNumber != null && idNumber.trim().isNotEmpty) ...<String, dynamic>{
            'id_number': idNumber.trim(),
            if (idType == 'AADHAAR') 'aadhaar_number': idNumber.trim(),
          },
        },
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> item = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;
      return PigmiCustomerModel.fromJson(item);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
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
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.updatePigmiCustomer(
        id,
        name: name,
        mobile: mobile,
        dailyExpectedAmount: dailyExpectedAmount ?? 0.0,
        targetAmount: targetAmount,
        email: email,
        address: address,
        pinCode: pinCode,
        notes: notes,
        dob: dob,
        idType: idType,
        idNumber: idNumber,
      );
    }

    try {
      final Response<dynamic> response = await dio.put<dynamic>(
        ApiEndpoints.pigmiCustomerById(id),
        data: <String, dynamic>{
          'name': name.trim(),
          'mobile': mobile.trim(),
          'daily_expected_amount':
              (dailyExpectedAmount != null && dailyExpectedAmount > 0)
                  ? dailyExpectedAmount
                  : null,
          if (targetAmount != null) 'target_amount': targetAmount,
          'email': email?.trim(),
          'address': address?.trim(),
          'pin_code': pinCode?.trim(),
          'notes': notes?.trim(),
          if (dob != null && dob.trim().isNotEmpty) 'dob': dob.trim(),
          if (age != null) 'age': age,
          if (idType != null && idType.trim().isNotEmpty)
            'id_type': idType.trim(),
          if (idNumber != null && idNumber.trim().isNotEmpty) ...<String, dynamic>{
            'id_number': idNumber.trim(),
            if (idType == 'AADHAAR') 'aadhaar_number': idNumber.trim(),
          },
        },
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> item = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;
      return PigmiCustomerModel.fromJson(item);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiBankQrModel> fetchBankQr({double? amount, String? note}) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiBankQr(amount: amount, note: note);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiBankQr,
        queryParameters: <String, dynamic>{
          if (amount != null && amount > 0) 'amount': amount.toStringAsFixed(2),
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        },
      );
      return PigmiBankQrModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCollectionModel> submitCollection({
    required int pigmiCustomerAccountId,
    required int customerId,
    required double amount,
    String? utrNumber,
    String? paymentMethod,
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
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MockAgentDatabase.instance.submitPigmiCollection(
        pigmiCustomerAccountId: pigmiCustomerAccountId,
        customerId: customerId,
        amount: amount,
        utrNumber: utrNumber ?? '',
        paymentMethod: paymentMethod,
        customerEmail: customerEmail,
        sendEmail: sendEmail,
        remarks: remarks,
        transactionDate: transactionDate,
        transactionTime: transactionTime,
        ocrCaptureUsed: ocrCaptureUsed,
        ocrCorrected: ocrCorrected,
      );
    }

    try {
      final String effectiveUtr = (utrNumber != null && utrNumber.trim().isNotEmpty)
          ? utrNumber.trim()
          : _deterministicUtrFallback(
              paymentMethod: paymentMethod,
              idempotencyKey: idempotencyKey,
            );

      final bool isMultipart = screenshot != null;
      final Map<String, dynamic> payload = <String, dynamic>{
        'pigmi_customer_account_id': pigmiCustomerAccountId,
        'customer_id': customerId,
        'amount': amount.toStringAsFixed(2),
        'utr_number': effectiveUtr,
        if (paymentMethod != null && paymentMethod.trim().isNotEmpty)
          'payment_method': paymentMethod.trim(),
        if (allowAdvance) 'allow_advance': isMultipart ? 1 : true,
        if (customerEmail != null && customerEmail.trim().isNotEmpty)
          'customer_email': customerEmail.trim(),
        'send_email': isMultipart ? (sendEmail ? 1 : 0) : sendEmail,
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
        if (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
          'idempotency_key': idempotencyKey.trim(),
        ..._ocrPayloadFields(
          isMultipart: isMultipart,
          transactionDate: transactionDate,
          transactionTime: transactionTime,
          ocrCaptureUsed: ocrCaptureUsed,
          ocrRawUtr: ocrRawUtr,
          ocrRawDate: ocrRawDate,
          ocrRawTime: ocrRawTime,
          ocrCorrected: ocrCorrected,
          ocrCorrectionFields: ocrCorrectionFields,
          ocrWarnings: ocrWarnings,
        ),
      };

      final dynamic body;
      if (screenshot != null) {
        payload['screenshot'] = await MultipartFile.fromFile(
          screenshot.path,
          filename: screenshot.name,
        );
        body = FormData.fromMap(payload);
      } else {
        body = payload;
      }

      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.pigmiCollections,
        data: body,
        options: screenshot != null
            ? Options(contentType: 'multipart/form-data')
            : null,
      );

      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> item = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : map;
      return PigmiCollectionModel.fromJson(item);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCollectionsPageResult> fetchCollections({
    PigmiCollectionStatus? status,
    String? paymentMethod,
    int? customerId,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return MockAgentDatabase.instance.pigmiCollectionsPage(
        status: status,
        customerId: customerId,
        search: search,
        page: page,
        perPage: perPage,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiCollections,
        queryParameters: <String, dynamic>{
          if (status != null) 'status': status.apiValue,
          if (paymentMethod != null && paymentMethod.trim().isNotEmpty)
            'payment_method': paymentMethod.trim(),
          if (customerId != null) 'customer_id': customerId,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          'page': page,
          'per_page': perPage,
        },
      );
      return PigmiCollectionsPageResult.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiCollectionModel> fetchCollectionDetail(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiCollectionDetail(id);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiCollectionById(id),
      );
      return PigmiCollectionModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiReceiptModel> fetchReceipt(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiReceipt(id);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiCollectionReceipt(id),
      );
      return PigmiReceiptModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<bool> sendReceiptEmail({
    required int collectionId,
    String? email,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return true;
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.pigmiSendReceiptEmail(collectionId),
        data: <String, dynamic>{
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // ── Unified Deposit Scheme Collections ──────────────────────────────────

  Future<List<AuthorizedSchemeModel>> fetchAuthorizedSchemes() async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiAuthorizedSchemes();
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiSchemes,
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final List<dynamic> list = map['data'] as List<dynamic>? ?? <dynamic>[];
      return list
          .map(
            (dynamic e) => AuthorizedSchemeModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<List<DepositAccountSummaryModel>> fetchAuthorizedDeposits({
    int? schemeId,
    String? search,
    String? dueStatus,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiAuthorizedDeposits(
        schemeId: schemeId,
        search: search,
        dueStatus: dueStatus,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiDeposits,
        queryParameters: <String, dynamic>{
          if (schemeId != null && schemeId > 0) 'scheme_id': schemeId,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (dueStatus != null && dueStatus.trim().isNotEmpty)
            'due_status': dueStatus.trim(),
        },
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final List<dynamic> list = map['data'] as List<dynamic>? ?? <dynamic>[];
      return list
          .map(
            (dynamic e) => DepositAccountSummaryModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<DepositDetailModel> fetchDepositDetail(int depositId) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiDepositDetail(depositId);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiDepositById(depositId),
      );
      return DepositDetailModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<DepositCollectionSubmissionModel> submitDepositCollection({
    required int depositId,
    required double amount,
    required String paymentMethod,
    String? utrNumber,
    String collectionMode = 'CURRENT',
    int installmentCount = 1,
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
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return MockAgentDatabase.instance.submitPigmiDepositCollection(
        depositId: depositId,
        amount: amount,
        paymentMethod: paymentMethod,
        utrNumber: utrNumber,
        collectionMode: collectionMode,
        installmentCount: installmentCount,
        remarks: remarks,
        idempotencyKey: idempotencyKey,
        transactionDate: transactionDate,
        transactionTime: transactionTime,
        ocrCaptureUsed: ocrCaptureUsed,
        ocrCorrected: ocrCorrected,
      );
    }

    try {
      final bool isMultipart = screenshot != null;
      final Map<String, dynamic> payload = <String, dynamic>{
        'amount': amount.toStringAsFixed(2),
        'payment_method': paymentMethod,
        'collection_mode': collectionMode,
        'installment_count': installmentCount,
        if (utrNumber != null && utrNumber.trim().isNotEmpty)
          'utr_number': utrNumber.trim(),
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
        if (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
          'idempotency_key': idempotencyKey.trim(),
        ..._ocrPayloadFields(
          isMultipart: isMultipart,
          transactionDate: transactionDate,
          transactionTime: transactionTime,
          ocrCaptureUsed: ocrCaptureUsed,
          ocrRawUtr: ocrRawUtr,
          ocrRawDate: ocrRawDate,
          ocrRawTime: ocrRawTime,
          ocrCorrected: ocrCorrected,
          ocrCorrectionFields: ocrCorrectionFields,
          ocrWarnings: ocrWarnings,
        ),
      };

      final dynamic body;
      if (screenshot != null) {
        payload['screenshot'] = await MultipartFile.fromFile(
          screenshot.path,
          filename: screenshot.name,
        );
        body = FormData.fromMap(payload);
      } else {
        body = payload;
      }

      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.pigmiDepositCollect(depositId),
        data: body,
        options: screenshot != null
            ? Options(contentType: 'multipart/form-data')
            : null,
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      return DepositCollectionSubmissionModel.fromJson(
        Map<String, dynamic>.from(map['data'] as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  static Map<String, dynamic> _ocrPayloadFields({
    required bool isMultipart,
    String? transactionDate,
    String? transactionTime,
    bool ocrCaptureUsed = false,
    String? ocrRawUtr,
    String? ocrRawDate,
    String? ocrRawTime,
    bool ocrCorrected = false,
    List<String>? ocrCorrectionFields,
    List<String>? ocrWarnings,
  }) {
    return <String, dynamic>{
      if (transactionDate != null && transactionDate.trim().isNotEmpty)
        'transaction_date': transactionDate.trim(),
      if (transactionTime != null && transactionTime.trim().isNotEmpty)
        'transaction_time': transactionTime.trim(),
      if (ocrCaptureUsed) ...<String, dynamic>{
        'ocr_capture_used': isMultipart ? 1 : true,
        if (ocrRawUtr != null && ocrRawUtr.trim().isNotEmpty)
          'ocr_raw_utr': ocrRawUtr.trim(),
        if (ocrRawDate != null && ocrRawDate.trim().isNotEmpty)
          'ocr_raw_date': ocrRawDate.trim(),
        if (ocrRawTime != null && ocrRawTime.trim().isNotEmpty)
          'ocr_raw_time': ocrRawTime.trim(),
        'ocr_corrected': isMultipart ? (ocrCorrected ? 1 : 0) : ocrCorrected,
        if (ocrCorrectionFields != null && ocrCorrectionFields.isNotEmpty)
          'ocr_correction_fields': isMultipart
              ? jsonEncode(ocrCorrectionFields)
              : ocrCorrectionFields,
        if (ocrWarnings != null && ocrWarnings.isNotEmpty)
          'ocr_warnings': isMultipart ? jsonEncode(ocrWarnings) : ocrWarnings,
      },
    };
  }

  Future<List<DepositCollectionSubmissionModel>> fetchDepositCollectionHistory({
    String? status,
    String? search,
    int? schemeId,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiDepositCollectionHistory(
        status: status,
        search: search,
        schemeId: schemeId,
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiDepositCollections,
        queryParameters: <String, dynamic>{
          if (status != null && status.isNotEmpty) 'status': status,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (schemeId != null && schemeId > 0) 'scheme_id': schemeId,
        },
      );
      final Map<String, dynamic> map =
          Map<String, dynamic>.from(response.data as Map);
      final List<dynamic> list = map['data'] as List<dynamic>? ?? <dynamic>[];
      return list
          .map(
            (dynamic e) => DepositCollectionSubmissionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<PigmiReceiptModel> fetchDepositReceipt(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MockAgentDatabase.instance.pigmiDepositReceipt(id);
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.pigmiDepositCollectionReceipt(id),
      );
      return PigmiReceiptModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  String _deterministicUtrFallback({
    String? paymentMethod,
    String? idempotencyKey,
  }) {
    final String prefix =
        (paymentMethod?.toUpperCase() == 'CASH') ? 'CSH' : 'UPI';
    final String cleanKey = (idempotencyKey ?? '').trim();
    if (cleanKey.isNotEmpty) {
      final String digitsOnly = cleanKey.replaceAll(RegExp(r'[^0-9]'), '');
      if (digitsOnly.isNotEmpty) {
        final String suffix = digitsOnly.length > 13
            ? digitsOnly.substring(digitsOnly.length - 13)
            : digitsOnly;
        return '$prefix$suffix';
      }
      final String alnum =
          cleanKey.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
      if (alnum.isNotEmpty) {
        final String suffix =
            alnum.length > 13 ? alnum.substring(alnum.length - 13) : alnum;
        return '$prefix$suffix';
      }
    }
    return '$prefix${DateTime.now().millisecondsSinceEpoch}';
  }
}
