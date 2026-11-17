import 'package:freezed_annotation/freezed_annotation.dart';

part 'branch_model.freezed.dart';
part 'branch_model.g.dart';

/// Lightweight branch reference used across the portal.
///
/// `branch == null` anywhere means the agent operates as **Free Field**.
@freezed
class BranchSummary with _$BranchSummary {
  const factory BranchSummary({
    required int id,
    required String name,
    String? code,
    String? district,
    String? place,
    String? phone,
    String? email,
  }) = _BranchSummary;

  factory BranchSummary.fromJson(Map<String, dynamic> json) =>
      _$BranchSummaryFromJson(json);
}
