import 'package:freezed_annotation/freezed_annotation.dart';

import 'commission_model.dart';

part 'commission_filter_params.freezed.dart';
part 'commission_filter_params.g.dart';

/// Filter state for the My Commissions screen.
@freezed
class CommissionFilterParams with _$CommissionFilterParams {
  const CommissionFilterParams._();

  const factory CommissionFilterParams({
    /// `YYYY-MM` - defaults to the current month.
    required String period,
    int? schemeId,
    CommissionStatus? status,
  }) = _CommissionFilterParams;

  factory CommissionFilterParams.fromJson(Map<String, dynamic> json) =>
      _$CommissionFilterParamsFromJson(json);

  /// Query string for `GET /api/v1/agent/commissions`.
  Map<String, dynamic> toQuery() => <String, dynamic>{
        'period': period,
        if (schemeId != null) 'scheme_id': schemeId,
        if (status != null) 'status': status!.apiValue,
      };

  /// Query string for `GET /api/v1/agent/commissions/overview`.
  Map<String, dynamic> toOverviewQuery() => <String, dynamic>{
        'period': period,
        if (schemeId != null) 'scheme_id': schemeId,
      };

  bool get hasSchemeFilter => schemeId != null;
}
