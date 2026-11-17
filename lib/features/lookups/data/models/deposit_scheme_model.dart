import 'package:freezed_annotation/freezed_annotation.dart';

part 'deposit_scheme_model.freezed.dart';
part 'deposit_scheme_model.g.dart';

/// Deposit scheme reference (`RD` | `FD` | `SAVINGS`).
@freezed
class DepositSchemeSummary with _$DepositSchemeSummary {
  const DepositSchemeSummary._();

  const factory DepositSchemeSummary({
    required int id,
    required String name,
    String? code,
    /// Raw scheme type as persisted by the backend.
    @Default('RD') String type,
    /// Compact type label (`RD`, `FD`, `SAVINGS`).
    String? schemeType,
    double? minAmount,
    double? maxAmount,
    double? ratePercentage,
    String? description,
  }) = _DepositSchemeSummary;

  factory DepositSchemeSummary.fromJson(Map<String, dynamic> json) =>
      _$DepositSchemeSummaryFromJson(json);

  /// `RD` | `FD` | `SAVINGS` - whichever field the payload provided.
  String get displayType {
    final String raw = (schemeType ?? type).toUpperCase();
    if (raw.startsWith('RECURR')) return 'RD';
    if (raw.startsWith('FIXED')) return 'FD';
    if (raw.startsWith('SAV')) return 'SAVINGS';
    return raw;
  }

  bool get isRd => displayType == 'RD';
  bool get isFd => displayType == 'FD';
}
