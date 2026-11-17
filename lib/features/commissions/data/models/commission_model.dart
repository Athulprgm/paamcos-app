import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/pagination_meta.dart';
import '../../../lookups/data/models/deposit_scheme_model.dart';

part 'commission_model.freezed.dart';
part 'commission_model.g.dart';

/// Canonical commission lifecycle status.
enum CommissionStatus {
  @JsonValue('PENDING') pending,
  @JsonValue('APPROVED') approved,
  @JsonValue('PAYABLE') payable,
  @JsonValue('PAID') paid,
  @JsonValue('REJECTED') rejected,
}

extension CommissionStatusX on CommissionStatus {
  /// Raw API value (`PENDING`, ...).
  String get apiValue => switch (this) {
        CommissionStatus.pending => 'PENDING',
        CommissionStatus.approved => 'APPROVED',
        CommissionStatus.payable => 'PAYABLE',
        CommissionStatus.paid => 'PAID',
        CommissionStatus.rejected => 'REJECTED',
      };

  String get label => switch (this) {
        CommissionStatus.pending => 'Pending',
        CommissionStatus.approved => 'Approved',
        CommissionStatus.payable => 'Payable',
        CommissionStatus.paid => 'Paid',
        CommissionStatus.rejected => 'Rejected',
      };

  /// `Money awaiting approval` semantics used by the detail screen.
  bool get isNegative => this == CommissionStatus.rejected;
}

/// Read-only commission ledger entry.
@freezed
class CommissionModel with _$CommissionModel {
  const CommissionModel._();

  const factory CommissionModel({
    required int id,
    required String commissionNumber,
    required String depositNumber,
    required String customerOrLeadName,
    required DepositSchemeSummary scheme,
    @Default(0.0) double baseAmount,
    @Default(0.0) double ratePercentage,
    @Default(0.0) double commissionAmount,
    @JsonKey(unknownEnumValue: CommissionStatus.pending)
    required CommissionStatus status,
    /// `YYYY-MM`
    required String period,
    DateTime? approvedAt,
    DateTime? paymentDate,
    String? paymentMethod,
    String? paymentReference,
    String? referenceNumber,
    String? paymentNotes,
    String? rejectionReason,
    required DateTime createdAt,
  }) = _CommissionModel;

  factory CommissionModel.fromJson(Map<String, dynamic> json) =>
      _$CommissionModelFromJson(json);

  bool get isPaid => status == CommissionStatus.paid;
  bool get isRejected => status == CommissionStatus.rejected;
}

/// Envelope of `GET /api/v1/agent/commissions`.
class CommissionPageResult {
  const CommissionPageResult({required this.commissions, required this.meta});

  factory CommissionPageResult.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return CommissionPageResult(
      commissions: data is List
          ? data
              .map(
                (dynamic e) =>
                    CommissionModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList()
          : <CommissionModel>[],
      meta: PaginationMeta.fromJson(
        Map<String, dynamic>.from((json['meta'] ?? const <String, dynamic>{}) as Map),
      ),
    );
  }

  final List<CommissionModel> commissions;
  final PaginationMeta meta;
}
