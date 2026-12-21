import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/pagination_meta.dart';
import '../../../../core/utils/date_period_utils.dart';
import '../../../lookups/data/models/branch_model.dart';
import '../../../lookups/data/models/deposit_scheme_model.dart';
import 'lead_pipeline_stats_model.dart';

part 'lead_model.freezed.dart';
part 'lead_model.g.dart';

/// Canonical lead pipeline status.
enum LeadStatus {
  @JsonValue('NEW') newLead,
  @JsonValue('CONTACTED') contacted,
  @JsonValue('INTERESTED') interested,
  @JsonValue('CONVERTED') converted,
  @JsonValue('NOT INTERESTED') notInterested,
}

extension LeadStatusX on LeadStatus {
  /// Raw value sent over the wire (`NEW`, `CONTACTED`, ...).
  String get apiValue => switch (this) {
        LeadStatus.newLead => 'NEW',
        LeadStatus.contacted => 'CONTACTED',
        LeadStatus.interested => 'INTERESTED',
        LeadStatus.converted => 'CONVERTED',
        LeadStatus.notInterested => 'NOT INTERESTED',
      };

  /// Short label used in tabs and pills.
  String get label => switch (this) {
        LeadStatus.newLead => 'New',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.interested => 'Interested',
        LeadStatus.converted => 'Converted',
        LeadStatus.notInterested => 'Not Interested',
      };

  /// Full label used in dropdowns.
  String get fullLabel => switch (this) {
        LeadStatus.newLead => 'NEW',
        LeadStatus.contacted => 'CONTACTED',
        LeadStatus.interested => 'INTERESTED',
        LeadStatus.converted => 'CONVERTED',
        LeadStatus.notInterested => 'NOT INTERESTED',
      };

  bool get isTerminal => this == LeadStatus.converted || this == LeadStatus.notInterested;
}

/// Read-only customer created from a converted lead.
@freezed
class ConvertedCustomerSummary with _$ConvertedCustomerSummary {
  const factory ConvertedCustomerSummary({
    required int customerId,
    required String customerCode,
    required String name,
    required String mobile,
    DateTime? kycVerifiedAt,
  }) = _ConvertedCustomerSummary;

  factory ConvertedCustomerSummary.fromJson(Map<String, dynamic> json) =>
      _$ConvertedCustomerSummaryFromJson(json);
}

/// Read-only deposit linked to a converted lead.
@freezed
class LinkedDepositSummary with _$LinkedDepositSummary {
  const LinkedDepositSummary._();

  const factory LinkedDepositSummary({
    required int depositId,
    required String depositNumber,
    required String schemeName,
    /// `RD` | `FD`
    required String schemeType,
    required double amount,
    String? status,
    DateTime? openedAt,
    DateTime? maturityDate,
  }) = _LinkedDepositSummary;

  factory LinkedDepositSummary.fromJson(Map<String, dynamic> json) =>
      _$LinkedDepositSummaryFromJson(json);

  bool get isFd => schemeType.toUpperCase().startsWith('F');
}

/// The Field Agent's lead record.
@freezed
class LeadModel with _$LeadModel {
  const LeadModel._();

  const factory LeadModel({
    required int id,
    required String name,
    required String mobile,
    String? email,
    String? address,
    BranchSummary? branch,
    DepositSchemeSummary? interestedScheme,
    @Default(0.0) double expectedAmount,
    @JsonKey(unknownEnumValue: LeadStatus.newLead)
    required LeadStatus status,
    DateTime? followUpDate,
    String? notes,
    ConvertedCustomerSummary? convertedCustomer,
    @Default(<LinkedDepositSummary>[]) List<LinkedDepositSummary> deposits,
    required DateTime createdAt,
  }) = _LeadModel;

  factory LeadModel.fromJson(Map<String, dynamic> json) =>
      _$LeadModelFromJson(_normalizeLeadStatusJson(json));

  /// Converted leads are locked to the customer account and cannot be deleted.
  bool get canDelete => status != LeadStatus.converted;

  bool get hasFollowUp => followUpDate != null;
  bool get isOverdue => DatePeriodUtils.isOverdue(followUpDate);
  bool get isDueToday => DatePeriodUtils.isDueToday(followUpDate);
  bool get isUpcoming => DatePeriodUtils.isUpcoming(followUpDate);

  /// `AK` from `Arun Kumar`.
  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    String firstOf(String input) {
      final String trimmed = input.trim();
      return trimmed.isEmpty ? '' : String.fromCharCode(trimmed.runes.first);
    }

    if (parts.length == 1) {
      final String head = firstOf(parts.first);
      return head.isEmpty ? '?' : head.toUpperCase();
    }
    final String head = firstOf(parts.first);
    final String tail = firstOf(parts.last);
    if (head.isEmpty || tail.isEmpty) return '?';
    return (head + tail).toUpperCase();
  }
}

/// Payload used by `POST /leads` and `PUT /leads/{id}`.
///
/// Field names snake_case automatically via `build.yaml`
/// (`interested_scheme_id`, `follow_up_date`, `expected_amount`).
@freezed
class LeadFormInput with _$LeadFormInput {
  const factory LeadFormInput({
    String? name,
    String? mobile,
    String? email,
    String? address,
    int? branchId,
    int? interestedSchemeId,
    @Default(0.0) double expectedAmount,
    @JsonKey(unknownEnumValue: LeadStatus.newLead)
    @Default(LeadStatus.newLead)
    LeadStatus status,
    DateTime? followUpDate,
    String? notes,
  }) = _LeadFormInput;

  factory LeadFormInput.fromJson(Map<String, dynamic> json) =>
      _$LeadFormInputFromJson(_normalizeLeadStatusJson(json));

  /// Build from an existing lead (edit mode).
  factory LeadFormInput.fromLead(LeadModel lead) => LeadFormInput(
        name: lead.name,
        mobile: lead.mobile,
        email: lead.email,
        address: lead.address,
        branchId: lead.branch?.id,
        interestedSchemeId: lead.interestedScheme?.id,
        expectedAmount: lead.expectedAmount,
        status: lead.status,
        followUpDate: lead.followUpDate,
        notes: lead.notes,
      );
}

/// Envelope of `GET /api/v1/agent/leads`.
class LeadPageResult {
  const LeadPageResult({
    required this.pipeline,
    required this.leads,
    required this.meta,
  });

  factory LeadPageResult.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return LeadPageResult(
      pipeline: LeadPipelineStats.fromJson(
        Map<String, dynamic>.from((json['pipeline_banner'] ?? const <String, dynamic>{}) as Map),
      ),
      leads: data is List
          ? data
              .map((dynamic e) => LeadModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : <LeadModel>[],
      meta: PaginationMeta.fromJson(
        Map<String, dynamic>.from((json['meta'] ?? const <String, dynamic>{}) as Map),
      ),
    );
  }

  final LeadPipelineStats pipeline;
  final List<LeadModel> leads;
  final PaginationMeta meta;
}

Map<String, dynamic> _normalizeLeadStatusJson(Map<String, dynamic> json) {
  if (json['status'] == 'NOT_INTERESTED') {
    return Map<String, dynamic>.from(json)..['status'] = 'NOT INTERESTED';
  }
  return json;
}
