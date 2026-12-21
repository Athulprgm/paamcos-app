import 'package:flutter/material.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';

enum PigmiCollectionStatus {
  pending,
  verified,
  rejected;

  String get apiValue => switch (this) {
        PigmiCollectionStatus.pending => 'PENDING',
        PigmiCollectionStatus.verified => 'VERIFIED',
        PigmiCollectionStatus.rejected => 'REJECTED',
      };

  String get label => switch (this) {
        PigmiCollectionStatus.pending => 'Pending Verification',
        PigmiCollectionStatus.verified => 'Verified',
        PigmiCollectionStatus.rejected => 'Rejected',
      };

  Color get color => switch (this) {
        PigmiCollectionStatus.pending => AppColors.warning,
        PigmiCollectionStatus.verified => AppColors.success,
        PigmiCollectionStatus.rejected => AppColors.danger,
      };

  IconData get icon => switch (this) {
        PigmiCollectionStatus.pending => Icons.hourglass_top_rounded,
        PigmiCollectionStatus.verified => Icons.verified_rounded,
        PigmiCollectionStatus.rejected => Icons.cancel_outlined,
      };

  static PigmiCollectionStatus fromApi(String? value) {
    return switch ((value ?? '').trim().toUpperCase()) {
      'VERIFIED' => PigmiCollectionStatus.verified,
      'REJECTED' => PigmiCollectionStatus.rejected,
      _ => PigmiCollectionStatus.pending,
    };
  }
}

class PigmiLimitsModel {
  const PigmiLimitsModel({
    this.isPigmiEnabled = false,
    this.isPigmiOnly = false,
    this.allowCash = true,
    this.allowUpi = true,
    this.allowNewCustomerRegistration = true,
    this.autoAssignRegisteredCustomers = true,
    this.pigmiDailyEnabled = true,
    this.allowAllSchemes = true,
    this.perTransactionLimit,
    this.dailyCollectionLimit,
    this.monthlyCollectionLimit,
    this.dailyTransactionLimit,
    this.todayUsedAmount = 0.0,
    this.todayVerifiedAmount = 0.0,
    this.todayPendingAmount = 0.0,
    this.todayUsedCount = 0,
    this.monthUsedAmount = 0.0,
    this.monthVerifiedAmount = 0.0,
    this.remainingDailyAmount,
    this.remainingMonthlyAmount,
    this.remainingDailyTransactions,
    this.effectiveMaxCollectableNow,
  });

  factory PigmiLimitsModel.fromJson(Map<String, dynamic> json) {
    return PigmiLimitsModel(
      isPigmiEnabled: json['is_pigmi_enabled'] == true,
      isPigmiOnly: json['is_pigmi_only'] == true,
      allowCash: json['allow_cash'] != false,
      allowUpi: json['allow_upi'] != false,
      allowNewCustomerRegistration:
          json['allow_new_customer_registration'] != false,
      autoAssignRegisteredCustomers:
          json['auto_assign_registered_customers'] != false,
      pigmiDailyEnabled: json['pigmi_daily_enabled'] != false,
      allowAllSchemes: json['allow_all_schemes'] != false,
      perTransactionLimit: (json['per_transaction_limit'] as num?)?.toDouble(),
      dailyCollectionLimit:
          (json['daily_collection_limit'] as num?)?.toDouble(),
      monthlyCollectionLimit:
          (json['monthly_collection_limit'] as num?)?.toDouble(),
      dailyTransactionLimit: (json['daily_transaction_limit'] as num?)?.toInt(),
      todayUsedAmount:
          (json['today_used_amount'] as num?)?.toDouble() ?? 0.0,
      todayVerifiedAmount:
          (json['today_verified_amount'] as num?)?.toDouble() ?? 0.0,
      todayPendingAmount:
          (json['today_pending_amount'] as num?)?.toDouble() ?? 0.0,
      todayUsedCount: (json['today_used_count'] as num?)?.toInt() ?? 0,
      monthUsedAmount:
          (json['month_used_amount'] as num?)?.toDouble() ?? 0.0,
      monthVerifiedAmount:
          (json['month_verified_amount'] as num?)?.toDouble() ?? 0.0,
      remainingDailyAmount:
          (json['remaining_daily_amount'] as num?)?.toDouble(),
      remainingMonthlyAmount:
          (json['remaining_monthly_amount'] as num?)?.toDouble(),
      remainingDailyTransactions:
          (json['remaining_daily_transactions'] as num?)?.toInt(),
      effectiveMaxCollectableNow:
          (json['effective_max_collectable_now'] as num?)?.toDouble(),
    );
  }

  final bool isPigmiEnabled;
  final bool isPigmiOnly;
  final bool allowCash;
  final bool allowUpi;
  final bool allowNewCustomerRegistration;
  final bool autoAssignRegisteredCustomers;
  final bool pigmiDailyEnabled;
  final bool allowAllSchemes;
  final double? perTransactionLimit;
  final double? dailyCollectionLimit;
  final double? monthlyCollectionLimit;
  final int? dailyTransactionLimit;
  final double todayUsedAmount;
  final double todayVerifiedAmount;
  final double todayPendingAmount;
  final int todayUsedCount;
  final double monthUsedAmount;
  final double monthVerifiedAmount;
  final double? remainingDailyAmount;
  final double? remainingMonthlyAmount;
  final int? remainingDailyTransactions;
  final double? effectiveMaxCollectableNow;

  bool get hasPerTransactionLimit =>
      perTransactionLimit != null && perTransactionLimit! > 0;

  bool get hasDailyCollectionLimit =>
      dailyCollectionLimit != null && dailyCollectionLimit! > 0;

  bool get hasMonthlyCollectionLimit =>
      monthlyCollectionLimit != null && monthlyCollectionLimit! > 0;

  bool get hasDailyTransactionLimit =>
      dailyTransactionLimit != null && dailyTransactionLimit! > 0;

  /// True only when Super Admin has configured at least one collection limit.
  bool get hasAnyLimit =>
      hasPerTransactionLimit ||
      hasDailyCollectionLimit ||
      hasMonthlyCollectionLimit ||
      hasDailyTransactionLimit;
}

class PigmiBankQrModel {
  const PigmiBankQrModel({
    this.qrEnabled = true,
    this.bankName = '',
    this.payeeName = '',
    this.upiId = '',
    this.qrImageUrl,
    this.qrRawPayload,
    this.qrDecodedData,
    this.upiUri,
    this.prefilledUpiUri,
    this.prefilledAmount,
    this.qrMatrix,
    this.isConfigured = false,
  });

  factory PigmiBankQrModel.fromJson(Map<String, dynamic> json) {
    final List<List<int>>? parsedMatrix = json['qr_matrix'] is List
        ? (json['qr_matrix'] as List<dynamic>)
            .map(
              (dynamic row) => (row as List<dynamic>)
                  .map((dynamic cell) => (cell as num).toInt())
                  .toList(),
            )
            .toList()
        : null;

    final Map<String, String>? decodedData = json['qr_decoded_data'] is Map
        ? (json['qr_decoded_data'] as Map<dynamic, dynamic>).map(
            (dynamic k, dynamic v) =>
                MapEntry<String, String>(k.toString(), v?.toString() ?? ''),
          )
        : null;

    return PigmiBankQrModel(
      qrEnabled: json['qr_enabled'] != false,
      bankName: json['bank_name']?.toString() ?? '',
      payeeName: json['payee_name']?.toString() ?? '',
      upiId: json['upi_id']?.toString() ?? '',
      qrImageUrl: _resolveUrl(json['qr_image_url']?.toString()),
      qrRawPayload: json['qr_raw_payload']?.toString(),
      qrDecodedData: decodedData,
      upiUri: json['upi_uri']?.toString(),
      prefilledUpiUri: json['prefilled_upi_uri']?.toString(),
      prefilledAmount: (json['prefilled_amount'] as num?)?.toDouble(),
      qrMatrix: parsedMatrix,
      isConfigured: json['is_configured'] == true,
    );
  }

  final bool qrEnabled;
  final String bankName;
  final String payeeName;
  final String upiId;
  final String? qrImageUrl;
  final String? qrRawPayload;
  final Map<String, String>? qrDecodedData;
  final String? upiUri;
  final String? prefilledUpiUri;
  final double? prefilledAmount;
  final List<List<int>>? qrMatrix;
  final bool isConfigured;
}

class PigmiCustomerModel {
  const PigmiCustomerModel({
    required this.pigmiCustomerAccountId,
    required this.pigmiAccountNumber,
    required this.customerId,
    required this.customerNumber,
    required this.name,
    required this.mobile,
    this.address,
    this.pinCode,
    this.targetAmount = 0.0,
    this.totalVerifiedDeposits = 0.0,
    this.outstandingBalance = 0.0,
    this.pendingAmount = 0.0,
    this.pendingCount = 0,
    this.availableCollectableBalance = 0.0,
    this.dailyExpectedAmount,
    this.todayCollectedAmount = 0.0,
    this.collectedToday = false,
    this.missedToday = false,
    this.daysSinceLastCollection,
    this.lastCollectionDate,
    this.status = 'ACTIVE',
    this.branchName,
    this.email,
    this.dob,
    this.idType,
    this.idNumber,
  });

  factory PigmiCustomerModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? branch = json['branch'] is Map
        ? Map<String, dynamic>.from(json['branch'] as Map)
        : null;

    return PigmiCustomerModel(
      pigmiCustomerAccountId:
          (json['pigmi_customer_account_id'] as num?)?.toInt() ?? 0,
      pigmiAccountNumber: json['pigmi_account_number']?.toString() ?? '',
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      customerNumber: json['customer_number']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      address: json['address']?.toString(),
      pinCode: json['pin_code']?.toString(),
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0.0,
      totalVerifiedDeposits:
          (json['total_verified_deposits'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance:
          (json['outstanding_balance'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pending_amount'] as num?)?.toDouble() ?? 0.0,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      availableCollectableBalance:
          (json['available_collectable_balance'] as num?)?.toDouble() ?? 0.0,
      dailyExpectedAmount:
          (json['daily_expected_amount'] as num?)?.toDouble(),
      todayCollectedAmount:
          (json['today_collected_amount'] as num?)?.toDouble() ?? 0.0,
      collectedToday: json['collected_today'] == true,
      missedToday: json['missed_today'] == true,
      daysSinceLastCollection:
          (json['days_since_last_collection'] as num?)?.toInt(),
      lastCollectionDate: json['last_collection_date']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      branchName: branch?['name']?.toString(),
      email: json['email']?.toString(),
      dob: json['dob']?.toString(),
      idType: json['id_type']?.toString(),
      idNumber: (json['id_number'] ?? json['aadhaar_number'])?.toString(),
    );
  }

  final int pigmiCustomerAccountId;
  final String pigmiAccountNumber;
  final int customerId;
  final String customerNumber;
  final String name;
  final String mobile;
  final String? address;
  final String? pinCode;
  final double targetAmount;
  final double totalVerifiedDeposits;
  final double outstandingBalance;
  final double pendingAmount;
  final int pendingCount;
  final double availableCollectableBalance;
  final double? dailyExpectedAmount;
  final double todayCollectedAmount;
  final bool collectedToday;
  final bool missedToday;
  final int? daysSinceLastCollection;
  final String? lastCollectionDate;
  final String status;
  final String? branchName;
  final String? email;
  final String? dob;
  final String? idType;
  final String? idNumber;
}

class PigmiLedgerEntryModel {
  const PigmiLedgerEntryModel({
    required this.id,
    required this.pigmiCollectionId,
    required this.receiptNumber,
    required this.amount,
    required this.verifiedDepositsAfter,
    required this.outstandingAfter,
    this.collectionDate,
    this.paymentMethod = 'UPI_QR',
    required this.utrNumber,
    this.verifiedBy,
    this.verifiedAt,
  });

  factory PigmiLedgerEntryModel.fromJson(Map<String, dynamic> json) {
    return PigmiLedgerEntryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      pigmiCollectionId:
          (json['pigmi_collection_id'] as num?)?.toInt() ?? 0,
      receiptNumber: json['receipt_number']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      verifiedDepositsAfter:
          (json['verified_deposits_after'] as num?)?.toDouble() ?? 0.0,
      outstandingAfter:
          (json['outstanding_after'] as num?)?.toDouble() ?? 0.0,
      collectionDate: json['collection_date']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'UPI_QR',
      utrNumber: json['utr_number']?.toString() ?? '',
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
    );
  }

  final int id;
  final int pigmiCollectionId;
  final String receiptNumber;
  final double amount;
  final double verifiedDepositsAfter;
  final double outstandingAfter;
  final String? collectionDate;
  final String paymentMethod;
  final String utrNumber;
  final String? verifiedBy;
  final DateTime? verifiedAt;
}

class PigmiCollectionModel {
  const PigmiCollectionModel({
    required this.id,
    required this.collectionNumber,
    this.receiptNumber,
    required this.pigmiCustomerAccountId,
    required this.pigmiAccountNumber,
    required this.customerId,
    required this.customerName,
    required this.customerNumber,
    required this.customerMobile,
    required this.amount,
    this.collectionDate,
    this.paymentMethod = 'UPI_QR',
    required this.utrNumber,
    this.screenshotUrl,
    this.qrUpiId,
    this.qrBankName,
    required this.status,
    this.remarks,
    this.verificationRemarks,
    this.rejectionReason,
    this.ledgerBeforeBalance,
    this.ledgerAfterBalance,
    this.verifiedBy,
    this.verifiedAt,
    this.rejectedAt,
    this.createdAt,
    this.receiptUrl,
    this.customerEmail,
    this.transactionDate,
    this.transactionTime,
    this.ocrCaptureUsed = false,
    this.ocrCorrected = false,
  });

  factory PigmiCollectionModel.fromJson(Map<String, dynamic> json) {
    return PigmiCollectionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      collectionNumber: json['collection_number']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString(),
      pigmiCustomerAccountId:
          (json['pigmi_customer_account_id'] as num?)?.toInt() ?? 0,
      pigmiAccountNumber: json['pigmi_account_number']?.toString() ?? '',
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      customerName: json['customer_name']?.toString() ?? '',
      customerNumber: json['customer_number']?.toString() ?? '',
      customerMobile: json['customer_mobile']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      collectionDate: json['collection_date']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'UPI_QR',
      utrNumber: json['utr_number']?.toString() ?? '',
      screenshotUrl: _resolveUrl(json['screenshot_url']?.toString()),
      qrUpiId: json['qr_upi_id']?.toString(),
      qrBankName: json['qr_bank_name']?.toString(),
      status: PigmiCollectionStatus.fromApi(json['status']?.toString()),
      remarks: json['remarks']?.toString(),
      verificationRemarks: json['verification_remarks']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      ledgerBeforeBalance:
          (json['ledger_before_balance'] as num?)?.toDouble(),
      ledgerAfterBalance:
          (json['ledger_after_balance'] as num?)?.toDouble(),
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
      rejectedAt: json['rejected_at'] != null
          ? DateTime.tryParse(json['rejected_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      receiptUrl: _resolveUrl(json['receipt_url']?.toString()),
      customerEmail: json['customer_email']?.toString(),
      transactionDate: json['transaction_date']?.toString(),
      transactionTime: json['transaction_time']?.toString(),
      ocrCaptureUsed: json['ocr_capture_used'] == true ||
          json['ocr_capture_used'] == 1 ||
          json['ocr_capture_used'] == '1',
      ocrCorrected: json['ocr_corrected'] == true ||
          json['ocr_corrected'] == 1 ||
          json['ocr_corrected'] == '1',
    );
  }

  final int id;
  final String collectionNumber;
  final String? receiptNumber;
  final int pigmiCustomerAccountId;
  final String pigmiAccountNumber;
  final int customerId;
  final String customerName;
  final String customerNumber;
  final String customerMobile;
  final double amount;
  final String? collectionDate;
  final String paymentMethod;
  final String utrNumber;
  final String? screenshotUrl;
  final String? qrUpiId;
  final String? qrBankName;
  final PigmiCollectionStatus status;
  final String? remarks;
  final String? verificationRemarks;
  final String? rejectionReason;
  final double? ledgerBeforeBalance;
  final double? ledgerAfterBalance;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? rejectedAt;
  final DateTime? createdAt;
  final String? receiptUrl;
  final String? customerEmail;
  final String? transactionDate;
  final String? transactionTime;
  final bool ocrCaptureUsed;
  final bool ocrCorrected;
}

class PigmiDashboardModel {
  const PigmiDashboardModel({
    this.pigmiEnabled = false,
    this.isPigmiOnly = false,
    this.todayVerifiedAmount = 0.0,
    this.todayPendingAmount = 0.0,
    this.todaySubmittedAmount = 0.0,
    this.todayCollectionsCount = 0,
    this.monthlyVerifiedAmount = 0.0,
    this.monthlySubmittedAmount = 0.0,
    this.pendingCount = 0,
    this.pendingAmount = 0.0,
    this.verifiedCount = 0,
    this.verifiedAmount = 0.0,
    this.rejectedCount = 0,
    this.assignedCustomersCount = 0,
    this.assignedDepositAccountsCount = 0,
    this.todayDueCollectionsCount = 0,
    this.upcomingInstallmentsCount = 0,
    this.overduePaymentsCount = 0,
    this.overdueAmountTotal = 0.0,
    this.collectedTodayCount = 0,
    this.missedTodayCount = 0,
    this.todayCashAmount = 0.0,
    this.todayUpiAmount = 0.0,
    this.totalCustomerOutstanding = 0.0,
    this.totalCustomerVerified = 0.0,
    required this.limits,
    required this.bankQr,
    this.recentCollections = const <PigmiCollectionModel>[],
    this.depositSchemeSummary = const <DepositSchemeSummaryKpi>[],
  });

  factory PigmiDashboardModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> kpis = json['kpis'] is Map
        ? Map<String, dynamic>.from(json['kpis'] as Map)
        : <String, dynamic>{};

    return PigmiDashboardModel(
      pigmiEnabled: json['pigmi_enabled'] == true,
      isPigmiOnly: json['is_pigmi_only'] == true,
      todayVerifiedAmount:
          (kpis['today_verified_amount'] as num?)?.toDouble() ?? 0.0,
      todayPendingAmount:
          (kpis['today_pending_amount'] as num?)?.toDouble() ?? 0.0,
      todaySubmittedAmount:
          (kpis['today_submitted_amount'] as num?)?.toDouble() ?? 0.0,
      todayCollectionsCount:
          (kpis['today_collections_count'] as num?)?.toInt() ?? 0,
      monthlyVerifiedAmount:
          (kpis['monthly_verified_amount'] as num?)?.toDouble() ?? 0.0,
      monthlySubmittedAmount:
          (kpis['monthly_submitted_amount'] as num?)?.toDouble() ?? 0.0,
      pendingCount: (kpis['pending_count'] as num?)?.toInt() ?? 0,
      pendingAmount: (kpis['pending_amount'] as num?)?.toDouble() ?? 0.0,
      verifiedCount: (kpis['verified_count'] as num?)?.toInt() ?? 0,
      verifiedAmount: (kpis['verified_amount'] as num?)?.toDouble() ?? 0.0,
      rejectedCount: (kpis['rejected_count'] as num?)?.toInt() ?? 0,
      assignedCustomersCount:
          (kpis['assigned_customers_count'] as num?)?.toInt() ?? 0,
      assignedDepositAccountsCount:
          (kpis['assigned_deposit_accounts_count'] as num?)?.toInt() ?? 0,
      todayDueCollectionsCount:
          (kpis['today_due_collections_count'] as num?)?.toInt() ?? 0,
      upcomingInstallmentsCount:
          (kpis['upcoming_installments_count'] as num?)?.toInt() ?? 0,
      overduePaymentsCount:
          (kpis['overdue_payments_count'] as num?)?.toInt() ?? 0,
      overdueAmountTotal:
          (kpis['overdue_amount_total'] as num?)?.toDouble() ?? 0.0,
      collectedTodayCount:
          (kpis['collected_today_count'] as num?)?.toInt() ?? 0,
      missedTodayCount:
          (kpis['missed_today_count'] as num?)?.toInt() ?? 0,
      todayCashAmount:
          (kpis['today_cash_amount'] as num?)?.toDouble() ?? 0.0,
      todayUpiAmount:
          (kpis['today_upi_amount'] as num?)?.toDouble() ?? 0.0,
      totalCustomerOutstanding:
          (kpis['total_customer_outstanding'] as num?)?.toDouble() ?? 0.0,
      totalCustomerVerified:
          (kpis['total_customer_verified'] as num?)?.toDouble() ?? 0.0,
      limits: PigmiLimitsModel.fromJson(
        json['limits'] is Map
            ? Map<String, dynamic>.from(json['limits'] as Map)
            : <String, dynamic>{},
      ),
      bankQr: PigmiBankQrModel.fromJson(
        json['bank_qr'] is Map
            ? Map<String, dynamic>.from(json['bank_qr'] as Map)
            : <String, dynamic>{},
      ),
      recentCollections: (json['recent_collections'] as List<dynamic>? ??
              const <dynamic>[])
          .map(
            (dynamic e) => PigmiCollectionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      depositSchemeSummary:
          (json['deposit_scheme_summary'] as List<dynamic>? ??
                  const <dynamic>[])
              .map(
                (dynamic e) => DepositSchemeSummaryKpi.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList(),
    );
  }

  final bool pigmiEnabled;
  final bool isPigmiOnly;
  final double todayVerifiedAmount;
  final double todayPendingAmount;
  final double todaySubmittedAmount;
  final int todayCollectionsCount;
  final double monthlyVerifiedAmount;
  final double monthlySubmittedAmount;
  final int pendingCount;
  final double pendingAmount;
  final int verifiedCount;
  final double verifiedAmount;
  final int rejectedCount;
  final int assignedCustomersCount;
  final int assignedDepositAccountsCount;
  final int todayDueCollectionsCount;
  final int upcomingInstallmentsCount;
  final int overduePaymentsCount;
  final double overdueAmountTotal;
  final int collectedTodayCount;
  final int missedTodayCount;
  final double todayCashAmount;
  final double todayUpiAmount;
  final double totalCustomerOutstanding;
  final double totalCustomerVerified;
  final PigmiLimitsModel limits;
  final PigmiBankQrModel bankQr;
  final List<PigmiCollectionModel> recentCollections;
  final List<DepositSchemeSummaryKpi> depositSchemeSummary;
}

class PigmiCustomerDetailModel {
  const PigmiCustomerDetailModel({
    required this.customer,
    required this.limits,
    this.ledger = const <PigmiLedgerEntryModel>[],
    this.collections = const <PigmiCollectionModel>[],
  });

  factory PigmiCustomerDetailModel.fromJson(Map<String, dynamic> json) {
    return PigmiCustomerDetailModel(
      customer: PigmiCustomerModel.fromJson(
        Map<String, dynamic>.from(json['customer'] as Map),
      ),
      limits: PigmiLimitsModel.fromJson(
        json['limits'] is Map
            ? Map<String, dynamic>.from(json['limits'] as Map)
            : <String, dynamic>{},
      ),
      ledger: (json['ledger'] as List<dynamic>? ?? const <dynamic>[])
          .map(
            (dynamic e) => PigmiLedgerEntryModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      collections: (json['collections'] as List<dynamic>? ?? const <dynamic>[])
          .map(
            (dynamic e) => PigmiCollectionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }

  final PigmiCustomerModel customer;
  final PigmiLimitsModel limits;
  final List<PigmiLedgerEntryModel> ledger;
  final List<PigmiCollectionModel> collections;
}

class PigmiCustomersPageModel {
  const PigmiCustomersPageModel({
    required this.customers,
    required this.limits,
  });

  final List<PigmiCustomerModel> customers;
  final PigmiLimitsModel limits;
}

class PigmiHistorySummaryModel {
  const PigmiHistorySummaryModel({
    this.todayAmount = 0.0,
    this.monthAmount = 0.0,
    this.cashAmount = 0.0,
    this.upiAmount = 0.0,
  });

  factory PigmiHistorySummaryModel.fromJson(Map<String, dynamic> json) {
    return PigmiHistorySummaryModel(
      todayAmount: (json['today_amount'] as num?)?.toDouble() ?? 0.0,
      monthAmount: (json['month_amount'] as num?)?.toDouble() ?? 0.0,
      cashAmount: (json['cash_amount'] as num?)?.toDouble() ?? 0.0,
      upiAmount: (json['upi_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final double todayAmount;
  final double monthAmount;
  final double cashAmount;
  final double upiAmount;
}

class PigmiCollectionsPageResult {
  const PigmiCollectionsPageResult({
    required this.items,
    required this.meta,
    this.summary = const PigmiHistorySummaryModel(),
  });

  factory PigmiCollectionsPageResult.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['data'] as List<dynamic>? ?? const <dynamic>[];
    final Map<String, dynamic> rawMeta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> rawSummary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : <String, dynamic>{};

    return PigmiCollectionsPageResult(
      items: list
          .map(
            (dynamic e) => PigmiCollectionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      meta: PaginationMeta.fromJson(rawMeta),
      summary: PigmiHistorySummaryModel.fromJson(rawSummary),
    );
  }

  final List<PigmiCollectionModel> items;
  final PaginationMeta meta;
  final PigmiHistorySummaryModel summary;
}

class PigmiReceiptModel {
  const PigmiReceiptModel({
    required this.receiptNumber,
    required this.collectionNumber,
    required this.pigmiAccountNumber,
    required this.customerName,
    required this.customerNumber,
    required this.customerMobile,
    required this.agentName,
    required this.agentCode,
    required this.amount,
    required this.amountInWords,
    this.collectionDate,
    this.paymentMethod = 'UPI_QR',
    required this.utrNumber,
    this.bankName,
    this.upiId,
    this.ledgerBeforeBalance = 0.0,
    this.ledgerAfterBalance = 0.0,
    this.verifiedBy,
    this.verifiedAt,
    required this.status,
    this.receiptType = 'VERIFIED_RECEIPT',
    this.isPendingAcknowledgment = false,
    this.printableUrl,
    this.customerEmail,
  });

  factory PigmiReceiptModel.fromJson(Map<String, dynamic> json) {
    return PigmiReceiptModel(
      receiptNumber: json['receipt_number']?.toString() ?? '',
      collectionNumber: json['collection_number']?.toString() ?? '',
      pigmiAccountNumber: json['pigmi_account_number']?.toString() ??
          json['deposit_number']?.toString() ??
          '',
      customerName: json['customer_name']?.toString() ?? '',
      customerNumber: json['customer_number']?.toString() ?? '',
      customerMobile: json['customer_mobile']?.toString() ?? '',
      agentName: json['agent_name']?.toString() ?? '',
      agentCode: json['agent_code']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      amountInWords: json['amount_in_words']?.toString() ?? '',
      collectionDate: json['collection_date']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'UPI_QR',
      utrNumber: json['utr_number']?.toString() ?? '',
      bankName: json['bank_name']?.toString(),
      upiId: json['upi_id']?.toString(),
      ledgerBeforeBalance:
          (json['ledger_before_balance'] as num?)?.toDouble() ?? 0.0,
      ledgerAfterBalance:
          (json['ledger_after_balance'] as num?)?.toDouble() ?? 0.0,
      verifiedBy: json['verified_by']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
      status: PigmiCollectionStatus.fromApi(json['status']?.toString()),
      receiptType: json['receipt_type']?.toString() ?? 'VERIFIED_RECEIPT',
      isPendingAcknowledgment: json['is_pending_acknowledgment'] == true,
      printableUrl: _resolveUrl(json['printable_url']?.toString()),
      customerEmail: json['customer_email']?.toString(),
    );
  }

  final String receiptNumber;
  final String collectionNumber;
  final String pigmiAccountNumber;
  final String customerName;
  final String customerNumber;
  final String customerMobile;
  final String agentName;
  final String agentCode;
  final double amount;
  final String amountInWords;
  final String? collectionDate;
  final String paymentMethod;
  final String utrNumber;
  final String? bankName;
  final String? upiId;
  final double ledgerBeforeBalance;
  final double ledgerAfterBalance;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final PigmiCollectionStatus status;
  final String receiptType;
  final bool isPendingAcknowledgment;
  final String? printableUrl;
  final String? customerEmail;
}

class DepositSchemeSummaryKpi {
  const DepositSchemeSummaryKpi({
    required this.schemeId,
    required this.schemeName,
    this.count = 0,
    this.totalAmount = 0.0,
    this.verifiedAmount = 0.0,
    this.pendingAmount = 0.0,
  });

  factory DepositSchemeSummaryKpi.fromJson(Map<String, dynamic> json) {
    return DepositSchemeSummaryKpi(
      schemeId: (json['scheme_id'] as num?)?.toInt() ?? 0,
      schemeName: json['scheme_name']?.toString() ?? 'Deposit',
      count: (json['count'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      verifiedAmount: (json['verified_amount'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pending_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final int schemeId;
  final String schemeName;
  final int count;
  final double totalAmount;
  final double verifiedAmount;
  final double pendingAmount;
}

class AuthorizedSchemeModel {
  const AuthorizedSchemeModel({
    required this.id,
    required this.name,
    this.code = '',
    this.schemeType = '',
    this.collectionFrequency = 'MONTHLY',
    this.minAmount = 0.0,
    this.maxAmount = 0.0,
    this.interestRate = 0.0,
  });

  factory AuthorizedSchemeModel.fromJson(Map<String, dynamic> json) {
    return AuthorizedSchemeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      schemeType: json['scheme_type']?.toString() ?? '',
      collectionFrequency:
          json['collection_frequency']?.toString() ?? 'MONTHLY',
      minAmount: (json['min_amount'] as num?)?.toDouble() ?? 0.0,
      maxAmount: (json['max_amount'] as num?)?.toDouble() ?? 0.0,
      interestRate: (json['interest_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final int id;
  final String name;
  final String code;
  final String schemeType;
  final String collectionFrequency;
  final double minAmount;
  final double maxAmount;
  final double interestRate;
}

class DepositAccountSummaryModel {
  const DepositAccountSummaryModel({
    required this.depositId,
    required this.depositNumber,
    required this.status,
    required this.customerId,
    required this.customerName,
    required this.customerNumber,
    required this.customerMobile,
    required this.schemeId,
    required this.schemeName,
    required this.schemeType,
    required this.frequency,
    required this.depositAmount,
    required this.installmentAmount,
    this.nextDueDate,
    this.nextDueAmount = 0.0,
    this.isDueToday = false,
    this.paidInstallmentsCount = 0,
    this.pendingInstallmentsCount = 0,
    this.overdueInstallmentsCount = 0,
    this.totalInstallmentsCount = 0,
    this.totalPaidAmount = 0.0,
    this.overdueAmount = 0.0,
    this.outstandingBalance = 0.0,
    this.pendingVerificationAmount = 0.0,
    this.isOneTime = false,
    this.allowsCollection = true,
    this.maturityDate,
    this.maturityAmount = 0.0,
  });

  factory DepositAccountSummaryModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> cust = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> scheme = json['scheme'] is Map
        ? Map<String, dynamic>.from(json['scheme'] as Map)
        : <String, dynamic>{};

    final double overdueAmt =
        (json['overdue_amount'] as num?)?.toDouble() ?? 0.0;
    final int overdueCount =
        (json['overdue_installments_count'] as num?)?.toInt() ?? 0;
    final double nextDueAmt =
        (json['next_due_amount'] as num?)?.toDouble() ?? 0.0;
    final double outBal =
        (json['outstanding_balance'] as num?)?.toDouble() ?? 0.0;
    final bool isOne = json['is_one_time'] == true;
    final bool rawDueToday = json['is_due_today'] == true;
    final bool effectiveDueToday =
        rawDueToday || overdueAmt > 0 || overdueCount > 0;
    final bool rawAllows = json['allows_collection'] != false;
    final bool effectiveAllows = rawAllows &&
        outBal > 0 &&
        (isOne || overdueAmt > 0 || nextDueAmt > 0 || rawDueToday);

    return DepositAccountSummaryModel(
      depositId: (json['deposit_id'] as num?)?.toInt() ?? 0,
      depositNumber: json['deposit_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      customerId: (cust['id'] as num?)?.toInt() ?? 0,
      customerName: cust['name']?.toString() ?? 'Customer',
      customerNumber: cust['customer_number']?.toString() ?? '',
      customerMobile: cust['mobile']?.toString() ?? '',
      schemeId: (scheme['id'] as num?)?.toInt() ?? 0,
      schemeName: scheme['name']?.toString() ?? 'Deposit',
      schemeType: scheme['scheme_type']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? 'MONTHLY',
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      installmentAmount:
          (json['installment_amount'] as num?)?.toDouble() ?? 0.0,
      nextDueDate: json['next_due_date']?.toString(),
      nextDueAmount: nextDueAmt,
      isDueToday: effectiveDueToday,
      paidInstallmentsCount:
          (json['paid_installments_count'] as num?)?.toInt() ?? 0,
      pendingInstallmentsCount:
          (json['pending_installments_count'] as num?)?.toInt() ?? 0,
      overdueInstallmentsCount: overdueCount,
      totalInstallmentsCount:
          (json['total_installments_count'] as num?)?.toInt() ?? 0,
      totalPaidAmount: (json['total_paid_amount'] as num?)?.toDouble() ?? 0.0,
      overdueAmount: overdueAmt,
      outstandingBalance: outBal,
      pendingVerificationAmount:
          (json['pending_verification_amount'] as num?)?.toDouble() ?? 0.0,
      isOneTime: isOne,
      allowsCollection: effectiveAllows,
      maturityDate: json['maturity_date']?.toString(),
      maturityAmount: (json['maturity_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final int depositId;
  final String depositNumber;
  final String status;
  final int customerId;
  final String customerName;
  final String customerNumber;
  final String customerMobile;
  final int schemeId;
  final String schemeName;
  final String schemeType;
  final String frequency;
  final double depositAmount;
  final double installmentAmount;
  final String? nextDueDate;
  final double nextDueAmount;
  final bool isDueToday;
  final int paidInstallmentsCount;
  final int pendingInstallmentsCount;
  final int overdueInstallmentsCount;
  final int totalInstallmentsCount;
  final double totalPaidAmount;
  final double overdueAmount;
  final double outstandingBalance;
  final double pendingVerificationAmount;
  final bool isOneTime;
  final bool allowsCollection;
  final String? maturityDate;
  final double maturityAmount;
}

class DepositCollectionSubmissionModel {
  const DepositCollectionSubmissionModel({
    required this.id,
    required this.collectionNumber,
    this.receiptNumber,
    required this.depositId,
    required this.depositNumber,
    required this.schemeName,
    required this.customerName,
    this.customerNumber = '',
    required this.amount,
    this.collectionDate,
    this.paymentMethod = 'UPI_QR',
    this.utrNumber = '',
    this.collectionMode = 'CURRENT',
    required this.status,
    this.remarks,
    this.rejectionReason,
    this.reversalReason,
    this.verifiedAt,
    this.createdAt,
    this.transactionDate,
    this.transactionTime,
    this.screenshotUrl,
    this.ocrCaptureUsed = false,
    this.ocrCorrected = false,
  });

  factory DepositCollectionSubmissionModel.fromJson(Map<String, dynamic> json) {
    return DepositCollectionSubmissionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      collectionNumber: json['collection_number']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString(),
      depositId: (json['deposit_id'] as num?)?.toInt() ?? 0,
      depositNumber: json['deposit_number']?.toString() ?? '',
      schemeName: json['scheme_name']?.toString() ?? 'Deposit',
      customerName: json['customer_name']?.toString() ?? '',
      customerNumber: json['customer_number']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      collectionDate: json['collection_date']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'UPI_QR',
      utrNumber: json['utr_number']?.toString() ?? '',
      collectionMode: json['collection_mode']?.toString() ?? 'CURRENT',
      status: PigmiCollectionStatus.fromApi(json['status']?.toString()),
      remarks: json['remarks']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      reversalReason: json['reversal_reason']?.toString(),
      verifiedAt: json['verified_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      transactionDate: json['transaction_date']?.toString(),
      transactionTime: json['transaction_time']?.toString(),
      screenshotUrl: _resolveUrl(json['screenshot_url']?.toString()),
      ocrCaptureUsed: json['ocr_capture_used'] == true ||
          json['ocr_capture_used'] == 1 ||
          json['ocr_capture_used'] == '1',
      ocrCorrected: json['ocr_corrected'] == true ||
          json['ocr_corrected'] == 1 ||
          json['ocr_corrected'] == '1',
    );
  }

  final int id;
  final String collectionNumber;
  final String? receiptNumber;
  final int depositId;
  final String depositNumber;
  final String schemeName;
  final String customerName;
  final String customerNumber;
  final double amount;
  final String? collectionDate;
  final String paymentMethod;
  final String utrNumber;
  final String collectionMode;
  final PigmiCollectionStatus status;
  final String? remarks;
  final String? rejectionReason;
  final String? reversalReason;
  final String? verifiedAt;
  final String? createdAt;
  final String? transactionDate;
  final String? transactionTime;
  final String? screenshotUrl;
  final bool ocrCaptureUsed;
  final bool ocrCorrected;
}

class DepositPaymentHistoryModel {
  const DepositPaymentHistoryModel({
    required this.id,
    required this.paymentNumber,
    required this.amount,
    this.paymentDate,
    this.paymentMethod = '',
    this.referenceNumber = '',
  });

  factory DepositPaymentHistoryModel.fromJson(Map<String, dynamic> json) {
    return DepositPaymentHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      paymentNumber: json['payment_number']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentDate: json['payment_date']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? '',
      referenceNumber: json['reference_number']?.toString() ?? '',
    );
  }

  final int id;
  final String paymentNumber;
  final double amount;
  final String? paymentDate;
  final String paymentMethod;
  final String referenceNumber;
}

class DepositDetailModel {
  const DepositDetailModel({
    required this.summary,
    this.customerEmail,
    this.schemeCode = '',
    this.calculationType = '',
    this.tenure = 0,
    this.tenureUnit = 'MONTHS',
    this.interestRate = 0.0,
    this.startDate,
    this.submissions = const <DepositCollectionSubmissionModel>[],
    this.paymentHistory = const <DepositPaymentHistoryModel>[],
    this.limits,
  });

  factory DepositDetailModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final Map<String, dynamic> cust = data['customer'] is Map
        ? Map<String, dynamic>.from(data['customer'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> scheme = data['scheme'] is Map
        ? Map<String, dynamic>.from(data['scheme'] as Map)
        : <String, dynamic>{};

    final List<dynamic> rawSubs =
        data['submissions'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawPayments =
        data['payment_history'] as List<dynamic>? ?? const <dynamic>[];

    return DepositDetailModel(
      summary: DepositAccountSummaryModel.fromJson(data),
      customerEmail: cust['email']?.toString(),
      schemeCode: scheme['code']?.toString() ?? '',
      calculationType: scheme['calculation_type']?.toString() ?? '',
      tenure: (data['tenure'] as num?)?.toInt() ?? 0,
      tenureUnit: data['tenure_unit']?.toString() ?? 'MONTHS',
      interestRate: (data['interest_rate'] as num?)?.toDouble() ?? 0.0,
      startDate: data['start_date']?.toString(),
      submissions: rawSubs
          .map(
            (dynamic e) => DepositCollectionSubmissionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      paymentHistory: rawPayments
          .map(
            (dynamic e) => DepositPaymentHistoryModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      limits: json['limits'] is Map
          ? PigmiLimitsModel.fromJson(
              Map<String, dynamic>.from(json['limits'] as Map),
            )
          : null,
    );
  }

  final DepositAccountSummaryModel summary;
  final String? customerEmail;
  final String schemeCode;
  final String calculationType;
  final int tenure;
  final String tenureUnit;
  final double interestRate;
  final String? startDate;
  final List<DepositCollectionSubmissionModel> submissions;
  final List<DepositPaymentHistoryModel> paymentHistory;
  final PigmiLimitsModel? limits;
}

String? _resolveUrl(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final String url = raw.trim();
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url;
  }
  final String host = AppEnv.apiHost;
  return url.startsWith('/') ? '$host$url' : '$host/$url';
}
