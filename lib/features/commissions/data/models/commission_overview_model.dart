import 'package:freezed_annotation/freezed_annotation.dart';

import 'commission_model.dart';

part 'commission_overview_model.freezed.dart';
part 'commission_overview_model.g.dart';

/// Count + `₹` sum per status returned by
/// `GET /api/v1/agent/commissions/overview`.
@freezed
class CommissionOverview with _$CommissionOverview {
  const CommissionOverview._();

  const factory CommissionOverview({
    /// `YYYY-MM`
    @Default('') String period,
    @Default(0) int totalCount,
    @Default(0.0) double totalAmount,
    @Default(0) int pendingCount,
    @Default(0.0) double pendingAmount,
    @Default(0) int approvedCount,
    @Default(0.0) double approvedAmount,
    @Default(0) int payableCount,
    @Default(0.0) double payableAmount,
    @Default(0) int paidCount,
    @Default(0.0) double paidAmount,
    @Default(0) int rejectedCount,
    @Default(0.0) double rejectedAmount,
  }) = _CommissionOverview;

  factory CommissionOverview.fromJson(Map<String, dynamic> json) =>
      _$CommissionOverviewFromJson(json);

  /// Empty overview for a month with no records.
  factory CommissionOverview.empty(String period) =>
      CommissionOverview(period: period);

  int countOf(CommissionStatus status) => switch (status) {
        CommissionStatus.pending => pendingCount,
        CommissionStatus.approved => approvedCount,
        CommissionStatus.payable => payableCount,
        CommissionStatus.paid => paidCount,
        CommissionStatus.rejected => rejectedCount,
      };

  double amountOf(CommissionStatus status) => switch (status) {
        CommissionStatus.pending => pendingAmount,
        CommissionStatus.approved => approvedAmount,
        CommissionStatus.payable => payableAmount,
        CommissionStatus.paid => paidAmount,
        CommissionStatus.rejected => rejectedAmount,
      };
}
