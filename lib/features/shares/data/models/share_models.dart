import 'package:flutter/material.dart';
import 'package:multicred_agent/core/models/pagination_meta.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';

enum ShareHolderType {
  agent,
  customer;

  String get apiValue => switch (this) {
        ShareHolderType.agent => 'AGENT',
        ShareHolderType.customer => 'CUSTOMER',
      };

  String get label => switch (this) {
        ShareHolderType.agent => 'Agent',
        ShareHolderType.customer => 'Customer',
      };

  static ShareHolderType fromApi(String? value) {
    return (value ?? '').toUpperCase() == 'CUSTOMER'
        ? ShareHolderType.customer
        : ShareHolderType.agent;
  }
}

enum ShareTransactionStatus {
  pendingVerification,
  verified,
  approved,
  rejected;

  String get apiValue => switch (this) {
        ShareTransactionStatus.pendingVerification => 'PENDING_VERIFICATION',
        ShareTransactionStatus.verified => 'VERIFIED',
        ShareTransactionStatus.approved => 'APPROVED',
        ShareTransactionStatus.rejected => 'REJECTED',
      };

  String get label => switch (this) {
        ShareTransactionStatus.pendingVerification => 'Pending Verification',
        ShareTransactionStatus.verified => 'Verified',
        ShareTransactionStatus.approved => 'Approved',
        ShareTransactionStatus.rejected => 'Rejected',
      };

  Color get color => switch (this) {
        ShareTransactionStatus.pendingVerification => AppColors.warning,
        ShareTransactionStatus.verified => AppColors.info,
        ShareTransactionStatus.approved => AppColors.success,
        ShareTransactionStatus.rejected => AppColors.danger,
      };

  IconData get icon => switch (this) {
        ShareTransactionStatus.pendingVerification =>
          Icons.hourglass_empty_rounded,
        ShareTransactionStatus.verified => Icons.verified_outlined,
        ShareTransactionStatus.approved => Icons.check_circle_outline_rounded,
        ShareTransactionStatus.rejected => Icons.cancel_outlined,
      };

  static ShareTransactionStatus fromApi(String? value) {
    return switch ((value ?? '').toUpperCase()) {
      'VERIFIED' => ShareTransactionStatus.verified,
      'APPROVED' => ShareTransactionStatus.approved,
      'REJECTED' => ShareTransactionStatus.rejected,
      _ => ShareTransactionStatus.pendingVerification,
    };
  }
}

class ShareConfigModel {
  const ShareConfigModel({
    this.shareValue = 100.0,
    this.minAgentInitialShares = 5,
    this.minCustomerInitialShares = 1,
    this.minNextAgentShares = 5,
    this.hasPendingInitialPurchase = false,
    this.paymentModes = const <String>[
      'CASH',
      'BANK_TRANSFER',
      'CHEQUE',
      'ONLINE_UPI',
      'DEMAND_DRAFT',
    ],
  });

  factory ShareConfigModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawModes = json['payment_modes'];
    return ShareConfigModel(
      shareValue: (json['share_value'] as num?)?.toDouble() ?? 100.0,
      minAgentInitialShares:
          (json['min_agent_initial_shares'] as num?)?.toInt() ?? 5,
      minCustomerInitialShares:
          (json['min_customer_initial_shares'] as num?)?.toInt() ?? 1,
      minNextAgentShares:
          (json['min_next_agent_shares'] as num?)?.toInt() ?? 5,
      hasPendingInitialPurchase:
          json['has_pending_initial_purchase'] == true,
      paymentModes: rawModes is List
          ? rawModes.map((dynamic e) => e.toString()).toList()
          : const <String>[
              'CASH',
              'BANK_TRANSFER',
              'CHEQUE',
              'ONLINE_UPI',
              'DEMAND_DRAFT',
            ],
    );
  }

  final double shareValue;
  final int minAgentInitialShares;
  final int minCustomerInitialShares;
  final int minNextAgentShares;
  final bool hasPendingInitialPurchase;
  final List<String> paymentModes;

  static String paymentModeLabel(String mode) {
    return switch (mode.toUpperCase()) {
      'CASH' => 'Cash',
      'BANK_TRANSFER' => 'Bank Transfer (NEFT/IMPS)',
      'CHEQUE' => 'Cheque',
      'ONLINE_UPI' => 'Online / UPI',
      'DEMAND_DRAFT' => 'Demand Draft',
      _ => mode.replaceAll('_', ' '),
    };
  }
}

class ShareAccountModel {
  const ShareAccountModel({
    required this.id,
    required this.shareAccountNumber,
    required this.holderType,
    required this.totalShares,
    required this.totalAmount,
    required this.status,
    this.firstAllottedAt,
    this.lastPurchaseAt,
  });

  factory ShareAccountModel.fromJson(Map<String, dynamic> json) {
    return ShareAccountModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      totalShares: (json['total_shares'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'PENDING',
      firstAllottedAt: json['first_allotted_at'] != null
          ? DateTime.tryParse(json['first_allotted_at'].toString())
          : null,
      lastPurchaseAt: json['last_purchase_at'] != null
          ? DateTime.tryParse(json['last_purchase_at'].toString())
          : null,
    );
  }

  final int id;
  final String shareAccountNumber;
  final ShareHolderType holderType;
  final int totalShares;
  final double totalAmount;
  final String status;
  final DateTime? firstAllottedAt;
  final DateTime? lastPurchaseAt;
}

class ShareKpisModel {
  const ShareKpisModel({
    this.totalShares = 0,
    this.totalShareCapital = 0.0,
    this.pendingPurchasesCount = 0,
    this.pendingPurchasesAmount = 0.0,
    this.pendingCustomerPurchasesCount = 0,
    this.hasPendingInitialPurchase = false,
    this.certificatesCount = 0,
    this.introducedCustomerShareholders = 0,
  });

  factory ShareKpisModel.fromJson(Map<String, dynamic> json) {
    return ShareKpisModel(
      totalShares: (json['total_shares'] as num?)?.toInt() ?? 0,
      totalShareCapital:
          (json['total_share_capital'] as num?)?.toDouble() ?? 0.0,
      pendingPurchasesCount:
          (json['pending_purchases_count'] as num?)?.toInt() ?? 0,
      pendingPurchasesAmount:
          (json['pending_purchases_amount'] as num?)?.toDouble() ?? 0.0,
      pendingCustomerPurchasesCount:
          (json['pending_customer_purchases_count'] as num?)?.toInt() ?? 0,
      hasPendingInitialPurchase:
          json['has_pending_initial_purchase'] == true,
      certificatesCount: (json['certificates_count'] as num?)?.toInt() ?? 0,
      introducedCustomerShareholders:
          (json['introduced_customer_shareholders'] as num?)?.toInt() ?? 0,
    );
  }

  final int totalShares;
  final double totalShareCapital;
  final int pendingPurchasesCount;
  final double pendingPurchasesAmount;
  final int pendingCustomerPurchasesCount;
  final bool hasPendingInitialPurchase;
  final int certificatesCount;
  final int introducedCustomerShareholders;
}

class ShareTransactionModel {
  const ShareTransactionModel({
    required this.id,
    required this.transactionNumber,
    required this.shareAccountId,
    required this.shareAccountNumber,
    required this.holderType,
    required this.holderName,
    required this.holderCode,
    required this.purchaseType,
    required this.sharesCount,
    required this.sharePrice,
    required this.amount,
    required this.balanceBeforeShares,
    required this.balanceAfterShares,
    required this.paymentMode,
    required this.status,
    this.paymentReference,
    this.paymentDate,
    this.receiptNumber,
    this.invoiceNumber,
    this.certificateNumber,
    this.distinctiveRange,
    this.shareRangeFrom,
    this.shareRangeTo,
    this.invoiceUrl,
    this.certificateUrl,
    this.remarks,
    this.verificationRemarks,
    this.rejectionReason,
    this.branchName,
    this.branchCode,
    this.verifiedAt,
    this.approvedAt,
    this.rejectedAt,
    this.createdAt,
  });

  factory ShareTransactionModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? branchMap = json['branch'] is Map
        ? Map<String, dynamic>.from(json['branch'] as Map)
        : null;
    return ShareTransactionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      transactionNumber: json['transaction_number']?.toString() ?? '',
      shareAccountId: (json['share_account_id'] as num?)?.toInt() ?? 0,
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      holderName: json['holder_name']?.toString() ?? '',
      holderCode: json['holder_code']?.toString() ?? '',
      purchaseType: json['purchase_type']?.toString() ?? 'INITIAL',
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      balanceBeforeShares:
          (json['balance_before_shares'] as num?)?.toInt() ?? 0,
      balanceAfterShares:
          (json['balance_after_shares'] as num?)?.toInt() ?? 0,
      paymentMode: json['payment_mode']?.toString() ?? 'CASH',
      paymentReference: json['payment_reference']?.toString(),
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      receiptNumber: json['receipt_number']?.toString(),
      invoiceNumber: json['invoice_number']?.toString(),
      certificateNumber: json['certificate_number']?.toString(),
      distinctiveRange: json['distinctive_range']?.toString(),
      shareRangeFrom: (json['share_range_from'] as num?)?.toInt(),
      shareRangeTo: (json['share_range_to'] as num?)?.toInt(),
      invoiceUrl: json['invoice_url']?.toString(),
      certificateUrl: json['certificate_url']?.toString(),
      status: ShareTransactionStatus.fromApi(json['status']?.toString()),
      remarks: json['remarks']?.toString(),
      verificationRemarks: json['verification_remarks']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      branchName: branchMap?['name']?.toString(),
      branchCode: branchMap?['code']?.toString(),
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'].toString())
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'].toString())
          : null,
      rejectedAt: json['rejected_at'] != null
          ? DateTime.tryParse(json['rejected_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  final int id;
  final String transactionNumber;
  final int shareAccountId;
  final String shareAccountNumber;
  final ShareHolderType holderType;
  final String holderName;
  final String holderCode;
  final String purchaseType;
  final int sharesCount;
  final double sharePrice;
  final double amount;
  final int balanceBeforeShares;
  final int balanceAfterShares;
  final String paymentMode;
  final String? paymentReference;
  final DateTime? paymentDate;
  final String? receiptNumber;
  final String? invoiceNumber;
  final String? certificateNumber;
  final String? distinctiveRange;
  final int? shareRangeFrom;
  final int? shareRangeTo;
  final String? invoiceUrl;
  final String? certificateUrl;
  final ShareTransactionStatus status;
  final String? remarks;
  final String? verificationRemarks;
  final String? rejectionReason;
  final String? branchName;
  final String? branchCode;
  final DateTime? verifiedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final DateTime? createdAt;

  bool get hasCertificate =>
      status == ShareTransactionStatus.approved &&
      certificateNumber != null &&
      certificateNumber!.isNotEmpty;

  bool get hasInvoice => status == ShareTransactionStatus.approved;
}

class ShareSummaryModel {
  const ShareSummaryModel({
    required this.shareConfig,
    this.account,
    required this.kpis,
    this.recentTransactions = const <ShareTransactionModel>[],
    this.shareCard,
    this.invoices = const <ShareProfileInvoiceItem>[],
  });

  factory ShareSummaryModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawRecent = json['recent_transactions'];
    final dynamic rawInvoices = json['invoices'];
    return ShareSummaryModel(
      shareConfig: json['share_config'] is Map
          ? ShareConfigModel.fromJson(
              Map<String, dynamic>.from(json['share_config'] as Map),
            )
          : const ShareConfigModel(),
      account: json['account'] is Map
          ? ShareAccountModel.fromJson(
              Map<String, dynamic>.from(json['account'] as Map),
            )
          : null,
      kpis: json['kpis'] is Map
          ? ShareKpisModel.fromJson(
              Map<String, dynamic>.from(json['kpis'] as Map),
            )
          : const ShareKpisModel(),
      recentTransactions: rawRecent is List
          ? rawRecent
              .map(
                (dynamic e) => ShareTransactionModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : const <ShareTransactionModel>[],
      shareCard: json['share_card'] is Map
          ? ShareCardModel.fromJson(
              Map<String, dynamic>.from(json['share_card'] as Map),
            )
          : null,
      invoices: rawInvoices is List
          ? rawInvoices
              .map(
                (dynamic e) => ShareProfileInvoiceItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : const <ShareProfileInvoiceItem>[],
    );
  }

  final ShareConfigModel shareConfig;
  final ShareAccountModel? account;
  final ShareKpisModel kpis;
  final List<ShareTransactionModel> recentTransactions;
  final ShareCardModel? shareCard;
  final List<ShareProfileInvoiceItem> invoices;
}

class ShareCustomerOption {
  const ShareCustomerOption({
    required this.id,
    required this.customerNumber,
    required this.name,
    this.mobile,
    this.shareAccountNumber,
    this.totalShares = 0,
    this.totalShareCapital = 0.0,
    this.minNextShares = 1,
    this.pendingPurchasesCount = 0,
    this.hasPendingInitialPurchase = false,
  });

  factory ShareCustomerOption.fromJson(Map<String, dynamic> json) {
    return ShareCustomerOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      customerNumber: json['customer_number']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mobile: json['mobile']?.toString(),
      shareAccountNumber: json['share_account_number']?.toString(),
      totalShares: (json['total_shares'] as num?)?.toInt() ?? 0,
      totalShareCapital:
          (json['total_share_capital'] as num?)?.toDouble() ?? 0.0,
      minNextShares: (json['min_next_shares'] as num?)?.toInt() ?? 1,
      pendingPurchasesCount:
          (json['pending_purchases_count'] as num?)?.toInt() ?? 0,
      hasPendingInitialPurchase:
          json['has_pending_initial_purchase'] == true,
    );
  }

  final int id;
  final String customerNumber;
  final String name;
  final String? mobile;
  final String? shareAccountNumber;
  final int totalShares;
  final double totalShareCapital;
  final int minNextShares;
  final int pendingPurchasesCount;
  final bool hasPendingInitialPurchase;
}

class ShareTransactionsPageResult {
  const ShareTransactionsPageResult({
    required this.transactions,
    required this.meta,
  });

  factory ShareTransactionsPageResult.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return ShareTransactionsPageResult(
      transactions: data is List
          ? data
              .map(
                (dynamic e) => ShareTransactionModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : <ShareTransactionModel>[],
      meta: PaginationMeta.fromJson(
        Map<String, dynamic>.from(
          (json['meta'] ?? const <String, dynamic>{}) as Map,
        ),
      ),
    );
  }

  final List<ShareTransactionModel> transactions;
  final PaginationMeta meta;
}

class ShareFilterParams {
  const ShareFilterParams({
    this.holderType,
    this.status,
    this.search = '',
    this.page = 1,
    this.perPage = 20,
  });

  final ShareHolderType? holderType;
  final ShareTransactionStatus? status;
  final String search;
  final int page;
  final int perPage;

  ShareFilterParams copyWith({
    ShareHolderType? holderType,
    bool clearHolderType = false,
    ShareTransactionStatus? status,
    bool clearStatus = false,
    String? search,
    int? page,
  }) {
    return ShareFilterParams(
      holderType: clearHolderType ? null : (holderType ?? this.holderType),
      status: clearStatus ? null : (status ?? this.status),
      search: search ?? this.search,
      page: page ?? this.page,
      perPage: perPage,
    );
  }

  Map<String, dynamic> toQuery() => <String, dynamic>{
        if (holderType != null) 'holder_type': holderType!.apiValue,
        if (status != null) 'status': status!.apiValue,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'page': page,
        'per_page': perPage,
      };
}

class SharePurchaseInput {
  const SharePurchaseInput({
    required this.holderType,
    this.customerId,
    required this.sharesCount,
    required this.paymentMode,
    this.paymentReference,
    required this.paymentDate,
    this.remarks,
    this.idempotencyKey,
  });

  final ShareHolderType holderType;
  final int? customerId;
  final int sharesCount;
  final String paymentMode;
  final String? paymentReference;
  final DateTime paymentDate;
  final String? remarks;
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'holder_type': holderType.apiValue,
        if (holderType == ShareHolderType.customer && customerId != null)
          'customer_id': customerId,
        'shares_count': sharesCount,
        'payment_mode': paymentMode,
        if (paymentReference != null && paymentReference!.trim().isNotEmpty)
          'payment_reference': paymentReference!.trim(),
        'payment_date':
            '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}',
        if (remarks != null && remarks!.trim().isNotEmpty)
          'remarks': remarks!.trim(),
        if (idempotencyKey != null && idempotencyKey!.trim().isNotEmpty)
          'idempotency_key': idempotencyKey!.trim(),
      };
}

class ShareCertificateModel {
  const ShareCertificateModel({
    required this.certificateNumber,
    required this.shareAccountNumber,
    required this.holderType,
    required this.holderName,
    required this.holderCode,
    required this.sharesCount,
    required this.sharePrice,
    required this.totalAmount,
    required this.amountInWords,
    this.distinctiveRange,
    this.shareRangeFrom,
    this.shareRangeTo,
    this.issuedAt,
    this.branchName,
    this.branchCode,
    this.printableUrl,
  });

  factory ShareCertificateModel.fromJson(Map<String, dynamic> json) {
    final dynamic branch = json['branch'];
    return ShareCertificateModel(
      certificateNumber: json['certificate_number']?.toString() ?? '',
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      holderName: json['holder_name']?.toString() ?? '',
      holderCode: json['holder_code']?.toString() ?? '',
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      amountInWords: json['amount_in_words']?.toString() ?? '',
      distinctiveRange: json['distinctive_range']?.toString(),
      shareRangeFrom: (json['share_range_from'] as num?)?.toInt(),
      shareRangeTo: (json['share_range_to'] as num?)?.toInt(),
      issuedAt: json['issued_at'] != null
          ? DateTime.tryParse(json['issued_at'].toString())
          : null,
      branchName: branch is Map ? branch['name']?.toString() : null,
      branchCode: branch is Map ? branch['code']?.toString() : null,
      printableUrl: json['printable_url']?.toString(),
    );
  }

  final String certificateNumber;
  final String shareAccountNumber;
  final ShareHolderType holderType;
  final String holderName;
  final String holderCode;
  final int sharesCount;
  final double sharePrice;
  final double totalAmount;
  final String amountInWords;
  final String? distinctiveRange;
  final int? shareRangeFrom;
  final int? shareRangeTo;
  final DateTime? issuedAt;
  final String? branchName;
  final String? branchCode;
  final String? printableUrl;
}

class ShareReceiptModel {
  const ShareReceiptModel({
    required this.receiptNumber,
    required this.transactionNumber,
    required this.shareAccountNumber,
    required this.holderType,
    required this.holderName,
    required this.holderCode,
    required this.purchaseType,
    required this.sharesCount,
    required this.sharePrice,
    required this.amount,
    required this.amountInWords,
    required this.paymentMode,
    required this.status,
    this.paymentReference,
    this.paymentDate,
    this.printableUrl,
  });

  factory ShareReceiptModel.fromJson(Map<String, dynamic> json) {
    return ShareReceiptModel(
      receiptNumber: json['receipt_number']?.toString() ?? '',
      transactionNumber: json['transaction_number']?.toString() ?? '',
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      holderName: json['holder_name']?.toString() ?? '',
      holderCode: json['holder_code']?.toString() ?? '',
      purchaseType: json['purchase_type']?.toString() ?? 'INITIAL',
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      amountInWords: json['amount_in_words']?.toString() ?? '',
      paymentMode: json['payment_mode']?.toString() ?? 'CASH',
      paymentReference: json['payment_reference']?.toString(),
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      status: ShareTransactionStatus.fromApi(json['status']?.toString()),
      printableUrl: json['printable_url']?.toString(),
    );
  }

  final String receiptNumber;
  final String transactionNumber;
  final String shareAccountNumber;
  final ShareHolderType holderType;
  final String holderName;
  final String holderCode;
  final String purchaseType;
  final int sharesCount;
  final double sharePrice;
  final double amount;
  final String amountInWords;
  final String paymentMode;
  final String? paymentReference;
  final DateTime? paymentDate;
  final ShareTransactionStatus status;
  final String? printableUrl;
}

class ShareCardModel {
  const ShareCardModel({
    this.hasShareAccount = false,
    this.shareAccountNumber,
    this.holderType = ShareHolderType.agent,
    required this.holderName,
    required this.holderCode,
    this.status = 'NOT_ISSUED',
    this.totalShares = 0,
    this.sharePrice = 100.0,
    this.totalShareCapital = 0.0,
    this.certificatesCount = 0,
    this.distinctiveRanges = const <String>[],
    this.latestCertificateNumber,
    this.firstAllottedAt,
    this.lastPurchaseAt,
    this.pendingPurchasesCount = 0,
    this.cardUrl,
  });

  factory ShareCardModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawRanges = json['distinctive_ranges'];
    return ShareCardModel(
      hasShareAccount: json['has_share_account'] == true,
      shareAccountNumber: json['share_account_number']?.toString(),
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      holderName: json['holder_name']?.toString() ?? '',
      holderCode: json['holder_code']?.toString() ?? '',
      status: json['status']?.toString() ?? 'NOT_ISSUED',
      totalShares: (json['total_shares'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      totalShareCapital:
          (json['total_share_capital'] as num?)?.toDouble() ?? 0.0,
      certificatesCount: (json['certificates_count'] as num?)?.toInt() ?? 0,
      distinctiveRanges: rawRanges is List
          ? rawRanges.map((dynamic e) => e.toString()).toList()
          : const <String>[],
      latestCertificateNumber: json['latest_certificate_number']?.toString(),
      firstAllottedAt: json['first_allotted_at'] != null
          ? DateTime.tryParse(json['first_allotted_at'].toString())
          : null,
      lastPurchaseAt: json['last_purchase_at'] != null
          ? DateTime.tryParse(json['last_purchase_at'].toString())
          : null,
      pendingPurchasesCount:
          (json['pending_purchases_count'] as num?)?.toInt() ?? 0,
      cardUrl: json['card_url']?.toString(),
    );
  }

  final bool hasShareAccount;
  final String? shareAccountNumber;
  final ShareHolderType holderType;
  final String holderName;
  final String holderCode;
  final String status;
  final int totalShares;
  final double sharePrice;
  final double totalShareCapital;
  final int certificatesCount;
  final List<String> distinctiveRanges;
  final String? latestCertificateNumber;
  final DateTime? firstAllottedAt;
  final DateTime? lastPurchaseAt;
  final int pendingPurchasesCount;
  final String? cardUrl;
}

class ShareProfileInvoiceItem {
  const ShareProfileInvoiceItem({
    required this.transactionId,
    required this.invoiceNumber,
    required this.transactionNumber,
    this.receiptNumber,
    this.certificateNumber,
    required this.shareAccountNumber,
    this.purchaseType = 'INITIAL',
    required this.sharesCount,
    this.sharePrice = 100.0,
    required this.amount,
    this.amountInWords = '',
    this.distinctiveRange,
    this.shareRangeFrom,
    this.shareRangeTo,
    this.paymentMode = 'CASH',
    this.paymentReference,
    this.paymentDate,
    this.approvedAt,
    this.approvedBy,
    this.printableInvoiceUrl,
    this.printableCertificateUrl,
  });

  factory ShareProfileInvoiceItem.fromJson(Map<String, dynamic> json) {
    return ShareProfileInvoiceItem(
      transactionId: (json['transaction_id'] as num?)?.toInt() ?? 0,
      invoiceNumber: json['invoice_number']?.toString() ?? '',
      transactionNumber: json['transaction_number']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString(),
      certificateNumber: json['certificate_number']?.toString(),
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      purchaseType: json['purchase_type']?.toString() ?? 'INITIAL',
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      amountInWords: json['amount_in_words']?.toString() ?? '',
      distinctiveRange: json['distinctive_range']?.toString(),
      shareRangeFrom: (json['share_range_from'] as num?)?.toInt(),
      shareRangeTo: (json['share_range_to'] as num?)?.toInt(),
      paymentMode: json['payment_mode']?.toString() ?? 'CASH',
      paymentReference: json['payment_reference']?.toString(),
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'].toString())
          : null,
      approvedBy: json['approved_by']?.toString(),
      printableInvoiceUrl: json['printable_invoice_url']?.toString(),
      printableCertificateUrl: json['printable_certificate_url']?.toString(),
    );
  }

  final int transactionId;
  final String invoiceNumber;
  final String transactionNumber;
  final String? receiptNumber;
  final String? certificateNumber;
  final String shareAccountNumber;
  final String purchaseType;
  final int sharesCount;
  final double sharePrice;
  final double amount;
  final String amountInWords;
  final String? distinctiveRange;
  final int? shareRangeFrom;
  final int? shareRangeTo;
  final String paymentMode;
  final String? paymentReference;
  final DateTime? paymentDate;
  final DateTime? approvedAt;
  final String? approvedBy;
  final String? printableInvoiceUrl;
  final String? printableCertificateUrl;
}

class ShareProfileCardBundle {
  const ShareProfileCardBundle({
    required this.shareCard,
    this.invoices = const <ShareProfileInvoiceItem>[],
  });

  factory ShareProfileCardBundle.fromJson(Map<String, dynamic> json) {
    final dynamic rawInvoices = json['invoices'];
    return ShareProfileCardBundle(
      shareCard: json['share_card'] is Map
          ? ShareCardModel.fromJson(
              Map<String, dynamic>.from(json['share_card'] as Map),
            )
          : const ShareCardModel(holderName: '', holderCode: ''),
      invoices: rawInvoices is List
          ? rawInvoices
              .map(
                (dynamic e) => ShareProfileInvoiceItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList()
          : const <ShareProfileInvoiceItem>[],
    );
  }

  final ShareCardModel shareCard;
  final List<ShareProfileInvoiceItem> invoices;
}

class ShareInvoiceModel {
  const ShareInvoiceModel({
    required this.invoiceNumber,
    required this.transactionNumber,
    required this.shareAccountNumber,
    required this.holderType,
    required this.holderName,
    required this.holderCode,
    required this.purchaseType,
    required this.sharesCount,
    required this.sharePrice,
    required this.amount,
    required this.amountInWords,
    this.receiptNumber,
    this.certificateNumber,
    this.balanceAfterShares = 0,
    this.distinctiveRange,
    this.shareRangeFrom,
    this.shareRangeTo,
    this.paymentMode = 'CASH',
    this.paymentReference,
    this.paymentDate,
    this.approvedAt,
    this.approvedBy,
    this.status = ShareTransactionStatus.approved,
    this.branchName,
    this.branchCode,
    this.printableUrl,
    this.certificateUrl,
  });

  factory ShareInvoiceModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? branch = json['branch'] is Map
        ? Map<String, dynamic>.from(json['branch'] as Map)
        : null;
    return ShareInvoiceModel(
      invoiceNumber: json['invoice_number']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString(),
      transactionNumber: json['transaction_number']?.toString() ?? '',
      certificateNumber: json['certificate_number']?.toString(),
      shareAccountNumber: json['share_account_number']?.toString() ?? '',
      holderType: ShareHolderType.fromApi(json['holder_type']?.toString()),
      holderName: json['holder_name']?.toString() ?? '',
      holderCode: json['holder_code']?.toString() ?? '',
      purchaseType: json['purchase_type']?.toString() ?? 'INITIAL',
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 100.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      amountInWords: json['amount_in_words']?.toString() ?? '',
      balanceAfterShares:
          (json['balance_after_shares'] as num?)?.toInt() ?? 0,
      distinctiveRange: json['distinctive_range']?.toString(),
      shareRangeFrom: (json['share_range_from'] as num?)?.toInt(),
      shareRangeTo: (json['share_range_to'] as num?)?.toInt(),
      paymentMode: json['payment_mode']?.toString() ?? 'CASH',
      paymentReference: json['payment_reference']?.toString(),
      paymentDate: json['payment_date'] != null
          ? DateTime.tryParse(json['payment_date'].toString())
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'].toString())
          : null,
      approvedBy: json['approved_by']?.toString(),
      status: ShareTransactionStatus.fromApi(json['status']?.toString()),
      branchName: branch?['name']?.toString(),
      branchCode: branch?['code']?.toString(),
      printableUrl: json['printable_url']?.toString(),
      certificateUrl: json['certificate_url']?.toString(),
    );
  }

  final String invoiceNumber;
  final String? receiptNumber;
  final String transactionNumber;
  final String? certificateNumber;
  final String shareAccountNumber;
  final ShareHolderType holderType;
  final String holderName;
  final String holderCode;
  final String purchaseType;
  final int sharesCount;
  final double sharePrice;
  final double amount;
  final String amountInWords;
  final int balanceAfterShares;
  final String? distinctiveRange;
  final int? shareRangeFrom;
  final int? shareRangeTo;
  final String paymentMode;
  final String? paymentReference;
  final DateTime? paymentDate;
  final DateTime? approvedAt;
  final String? approvedBy;
  final ShareTransactionStatus status;
  final String? branchName;
  final String? branchCode;
  final String? printableUrl;
  final String? certificateUrl;
}
