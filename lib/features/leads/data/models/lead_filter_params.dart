import 'package:freezed_annotation/freezed_annotation.dart';

import 'lead_model.dart';

part 'lead_filter_params.freezed.dart';
part 'lead_filter_params.g.dart';

/// Sort options exposed by `GET /api/v1/agent/leads?sort=...`.
enum LeadSort {
  latest('latest'),
  amountDesc('amount_desc'),
  amountAsc('amount_asc'),
  followUpAsc('follow_up_asc'),
  nameAsc('name_asc');

  const LeadSort(this.queryValue);

  /// Value expected by the API.
  final String queryValue;

  String get label => switch (this) {
        LeadSort.latest => 'Latest',
        LeadSort.amountDesc => 'Amount: High → Low',
        LeadSort.amountAsc => 'Amount: Low → High',
        LeadSort.followUpAsc => 'Follow-up: Soonest',
        LeadSort.nameAsc => 'Name: A → Z',
      };
}

/// Immutable filter + sort state for the My Leads screen.
@freezed
class LeadFilterParams with _$LeadFilterParams {
  const LeadFilterParams._();

  const factory LeadFilterParams({
    LeadStatus? status,
    @Default('') String search,
    /// `today` | `upcoming` | `overdue` | `null`
    String? followUp,
    int? branchId,
    int? schemeId,
    @Default(LeadSort.latest) LeadSort sort,
  }) = _LeadFilterParams;

  factory LeadFilterParams.fromJson(Map<String, dynamic> json) =>
      _$LeadFilterParamsFromJson(json);

  /// Reset everything (status tabs keep their own selection).
  factory LeadFilterParams.initial() => const LeadFilterParams();

  /// Query string for `GET /api/v1/agent/leads`.
  Map<String, dynamic> toQuery() => <String, dynamic>{
        if (status != null) 'status': status!.apiValue,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (followUp != null && followUp!.isNotEmpty) 'follow_up': followUp,
        if (branchId != null) 'branch_id': branchId,
        if (schemeId != null) 'scheme_id': schemeId,
        'sort': sort.queryValue,
      };

  bool get hasActiveFilters =>
      status != null ||
      search.trim().isNotEmpty ||
      followUp != null ||
      branchId != null ||
      schemeId != null;
}
