// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'career_evaluation_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TargetAchievementBreakdown _$TargetAchievementBreakdownFromJson(
    Map<String, dynamic> json) {
  return _TargetAchievementBreakdown.fromJson(json);
}

/// @nodoc
mixin _$TargetAchievementBreakdown {
  double get targetAmount => throw _privateConstructorUsedError;
  double get grossDeposits => throw _privateConstructorUsedError;

  /// Sum of all Recurring Deposit amounts.
  double get rawRdAmount => throw _privateConstructorUsedError;

  /// Sum of all Fixed Deposit amounts (before the 90% cap).
  double get rawFdAmount => throw _privateConstructorUsedError;

  /// Serializes this TargetAchievementBreakdown to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TargetAchievementBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TargetAchievementBreakdownCopyWith<TargetAchievementBreakdown>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TargetAchievementBreakdownCopyWith<$Res> {
  factory $TargetAchievementBreakdownCopyWith(TargetAchievementBreakdown value,
          $Res Function(TargetAchievementBreakdown) then) =
      _$TargetAchievementBreakdownCopyWithImpl<$Res,
          TargetAchievementBreakdown>;
  @useResult
  $Res call(
      {double targetAmount,
      double grossDeposits,
      double rawRdAmount,
      double rawFdAmount});
}

/// @nodoc
class _$TargetAchievementBreakdownCopyWithImpl<$Res,
        $Val extends TargetAchievementBreakdown>
    implements $TargetAchievementBreakdownCopyWith<$Res> {
  _$TargetAchievementBreakdownCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TargetAchievementBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetAmount = null,
    Object? grossDeposits = null,
    Object? rawRdAmount = null,
    Object? rawFdAmount = null,
  }) {
    return _then(_value.copyWith(
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
      grossDeposits: null == grossDeposits
          ? _value.grossDeposits
          : grossDeposits // ignore: cast_nullable_to_non_nullable
              as double,
      rawRdAmount: null == rawRdAmount
          ? _value.rawRdAmount
          : rawRdAmount // ignore: cast_nullable_to_non_nullable
              as double,
      rawFdAmount: null == rawFdAmount
          ? _value.rawFdAmount
          : rawFdAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TargetAchievementBreakdownImplCopyWith<$Res>
    implements $TargetAchievementBreakdownCopyWith<$Res> {
  factory _$$TargetAchievementBreakdownImplCopyWith(
          _$TargetAchievementBreakdownImpl value,
          $Res Function(_$TargetAchievementBreakdownImpl) then) =
      __$$TargetAchievementBreakdownImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double targetAmount,
      double grossDeposits,
      double rawRdAmount,
      double rawFdAmount});
}

/// @nodoc
class __$$TargetAchievementBreakdownImplCopyWithImpl<$Res>
    extends _$TargetAchievementBreakdownCopyWithImpl<$Res,
        _$TargetAchievementBreakdownImpl>
    implements _$$TargetAchievementBreakdownImplCopyWith<$Res> {
  __$$TargetAchievementBreakdownImplCopyWithImpl(
      _$TargetAchievementBreakdownImpl _value,
      $Res Function(_$TargetAchievementBreakdownImpl) _then)
      : super(_value, _then);

  /// Create a copy of TargetAchievementBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetAmount = null,
    Object? grossDeposits = null,
    Object? rawRdAmount = null,
    Object? rawFdAmount = null,
  }) {
    return _then(_$TargetAchievementBreakdownImpl(
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
      grossDeposits: null == grossDeposits
          ? _value.grossDeposits
          : grossDeposits // ignore: cast_nullable_to_non_nullable
              as double,
      rawRdAmount: null == rawRdAmount
          ? _value.rawRdAmount
          : rawRdAmount // ignore: cast_nullable_to_non_nullable
              as double,
      rawFdAmount: null == rawFdAmount
          ? _value.rawFdAmount
          : rawFdAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TargetAchievementBreakdownImpl extends _TargetAchievementBreakdown {
  const _$TargetAchievementBreakdownImpl(
      {this.targetAmount = 0.0,
      this.grossDeposits = 0.0,
      this.rawRdAmount = 0.0,
      this.rawFdAmount = 0.0})
      : super._();

  factory _$TargetAchievementBreakdownImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$TargetAchievementBreakdownImplFromJson(json);

  @override
  @JsonKey()
  final double targetAmount;
  @override
  @JsonKey()
  final double grossDeposits;

  /// Sum of all Recurring Deposit amounts.
  @override
  @JsonKey()
  final double rawRdAmount;

  /// Sum of all Fixed Deposit amounts (before the 90% cap).
  @override
  @JsonKey()
  final double rawFdAmount;

  @override
  String toString() {
    return 'TargetAchievementBreakdown(targetAmount: $targetAmount, grossDeposits: $grossDeposits, rawRdAmount: $rawRdAmount, rawFdAmount: $rawFdAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TargetAchievementBreakdownImpl &&
            (identical(other.targetAmount, targetAmount) ||
                other.targetAmount == targetAmount) &&
            (identical(other.grossDeposits, grossDeposits) ||
                other.grossDeposits == grossDeposits) &&
            (identical(other.rawRdAmount, rawRdAmount) ||
                other.rawRdAmount == rawRdAmount) &&
            (identical(other.rawFdAmount, rawFdAmount) ||
                other.rawFdAmount == rawFdAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, targetAmount, grossDeposits, rawRdAmount, rawFdAmount);

  /// Create a copy of TargetAchievementBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TargetAchievementBreakdownImplCopyWith<_$TargetAchievementBreakdownImpl>
      get copyWith => __$$TargetAchievementBreakdownImplCopyWithImpl<
          _$TargetAchievementBreakdownImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TargetAchievementBreakdownImplToJson(
      this,
    );
  }
}

abstract class _TargetAchievementBreakdown extends TargetAchievementBreakdown {
  const factory _TargetAchievementBreakdown(
      {final double targetAmount,
      final double grossDeposits,
      final double rawRdAmount,
      final double rawFdAmount}) = _$TargetAchievementBreakdownImpl;
  const _TargetAchievementBreakdown._() : super._();

  factory _TargetAchievementBreakdown.fromJson(Map<String, dynamic> json) =
      _$TargetAchievementBreakdownImpl.fromJson;

  @override
  double get targetAmount;
  @override
  double get grossDeposits;

  /// Sum of all Recurring Deposit amounts.
  @override
  double get rawRdAmount;

  /// Sum of all Fixed Deposit amounts (before the 90% cap).
  @override
  double get rawFdAmount;

  /// Create a copy of TargetAchievementBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TargetAchievementBreakdownImplCopyWith<_$TargetAchievementBreakdownImpl>
      get copyWith => throw _privateConstructorUsedError;
}

PerformanceMetricsSnapshot _$PerformanceMetricsSnapshotFromJson(
    Map<String, dynamic> json) {
  return _PerformanceMetricsSnapshot.fromJson(json);
}

/// @nodoc
mixin _$PerformanceMetricsSnapshot {
  int get tenureMonths => throw _privateConstructorUsedError;
  int get activeCustomers => throw _privateConstructorUsedError;
  int get totalCustomers => throw _privateConstructorUsedError;
  int get totalDepositsCount => throw _privateConstructorUsedError;
  double get totalDepositsAmount => throw _privateConstructorUsedError;
  double get paidCollectionsAmount => throw _privateConstructorUsedError;
  double get totalCommissionsEarned => throw _privateConstructorUsedError;

  /// Serializes this PerformanceMetricsSnapshot to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PerformanceMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PerformanceMetricsSnapshotCopyWith<PerformanceMetricsSnapshot>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PerformanceMetricsSnapshotCopyWith<$Res> {
  factory $PerformanceMetricsSnapshotCopyWith(PerformanceMetricsSnapshot value,
          $Res Function(PerformanceMetricsSnapshot) then) =
      _$PerformanceMetricsSnapshotCopyWithImpl<$Res,
          PerformanceMetricsSnapshot>;
  @useResult
  $Res call(
      {int tenureMonths,
      int activeCustomers,
      int totalCustomers,
      int totalDepositsCount,
      double totalDepositsAmount,
      double paidCollectionsAmount,
      double totalCommissionsEarned});
}

/// @nodoc
class _$PerformanceMetricsSnapshotCopyWithImpl<$Res,
        $Val extends PerformanceMetricsSnapshot>
    implements $PerformanceMetricsSnapshotCopyWith<$Res> {
  _$PerformanceMetricsSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PerformanceMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tenureMonths = null,
    Object? activeCustomers = null,
    Object? totalCustomers = null,
    Object? totalDepositsCount = null,
    Object? totalDepositsAmount = null,
    Object? paidCollectionsAmount = null,
    Object? totalCommissionsEarned = null,
  }) {
    return _then(_value.copyWith(
      tenureMonths: null == tenureMonths
          ? _value.tenureMonths
          : tenureMonths // ignore: cast_nullable_to_non_nullable
              as int,
      activeCustomers: null == activeCustomers
          ? _value.activeCustomers
          : activeCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: null == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalDepositsCount: null == totalDepositsCount
          ? _value.totalDepositsCount
          : totalDepositsCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalDepositsAmount: null == totalDepositsAmount
          ? _value.totalDepositsAmount
          : totalDepositsAmount // ignore: cast_nullable_to_non_nullable
              as double,
      paidCollectionsAmount: null == paidCollectionsAmount
          ? _value.paidCollectionsAmount
          : paidCollectionsAmount // ignore: cast_nullable_to_non_nullable
              as double,
      totalCommissionsEarned: null == totalCommissionsEarned
          ? _value.totalCommissionsEarned
          : totalCommissionsEarned // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PerformanceMetricsSnapshotImplCopyWith<$Res>
    implements $PerformanceMetricsSnapshotCopyWith<$Res> {
  factory _$$PerformanceMetricsSnapshotImplCopyWith(
          _$PerformanceMetricsSnapshotImpl value,
          $Res Function(_$PerformanceMetricsSnapshotImpl) then) =
      __$$PerformanceMetricsSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int tenureMonths,
      int activeCustomers,
      int totalCustomers,
      int totalDepositsCount,
      double totalDepositsAmount,
      double paidCollectionsAmount,
      double totalCommissionsEarned});
}

/// @nodoc
class __$$PerformanceMetricsSnapshotImplCopyWithImpl<$Res>
    extends _$PerformanceMetricsSnapshotCopyWithImpl<$Res,
        _$PerformanceMetricsSnapshotImpl>
    implements _$$PerformanceMetricsSnapshotImplCopyWith<$Res> {
  __$$PerformanceMetricsSnapshotImplCopyWithImpl(
      _$PerformanceMetricsSnapshotImpl _value,
      $Res Function(_$PerformanceMetricsSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of PerformanceMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tenureMonths = null,
    Object? activeCustomers = null,
    Object? totalCustomers = null,
    Object? totalDepositsCount = null,
    Object? totalDepositsAmount = null,
    Object? paidCollectionsAmount = null,
    Object? totalCommissionsEarned = null,
  }) {
    return _then(_$PerformanceMetricsSnapshotImpl(
      tenureMonths: null == tenureMonths
          ? _value.tenureMonths
          : tenureMonths // ignore: cast_nullable_to_non_nullable
              as int,
      activeCustomers: null == activeCustomers
          ? _value.activeCustomers
          : activeCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalCustomers: null == totalCustomers
          ? _value.totalCustomers
          : totalCustomers // ignore: cast_nullable_to_non_nullable
              as int,
      totalDepositsCount: null == totalDepositsCount
          ? _value.totalDepositsCount
          : totalDepositsCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalDepositsAmount: null == totalDepositsAmount
          ? _value.totalDepositsAmount
          : totalDepositsAmount // ignore: cast_nullable_to_non_nullable
              as double,
      paidCollectionsAmount: null == paidCollectionsAmount
          ? _value.paidCollectionsAmount
          : paidCollectionsAmount // ignore: cast_nullable_to_non_nullable
              as double,
      totalCommissionsEarned: null == totalCommissionsEarned
          ? _value.totalCommissionsEarned
          : totalCommissionsEarned // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PerformanceMetricsSnapshotImpl extends _PerformanceMetricsSnapshot {
  const _$PerformanceMetricsSnapshotImpl(
      {this.tenureMonths = 0,
      this.activeCustomers = 0,
      this.totalCustomers = 0,
      this.totalDepositsCount = 0,
      this.totalDepositsAmount = 0.0,
      this.paidCollectionsAmount = 0.0,
      this.totalCommissionsEarned = 0.0})
      : super._();

  factory _$PerformanceMetricsSnapshotImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$PerformanceMetricsSnapshotImplFromJson(json);

  @override
  @JsonKey()
  final int tenureMonths;
  @override
  @JsonKey()
  final int activeCustomers;
  @override
  @JsonKey()
  final int totalCustomers;
  @override
  @JsonKey()
  final int totalDepositsCount;
  @override
  @JsonKey()
  final double totalDepositsAmount;
  @override
  @JsonKey()
  final double paidCollectionsAmount;
  @override
  @JsonKey()
  final double totalCommissionsEarned;

  @override
  String toString() {
    return 'PerformanceMetricsSnapshot(tenureMonths: $tenureMonths, activeCustomers: $activeCustomers, totalCustomers: $totalCustomers, totalDepositsCount: $totalDepositsCount, totalDepositsAmount: $totalDepositsAmount, paidCollectionsAmount: $paidCollectionsAmount, totalCommissionsEarned: $totalCommissionsEarned)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PerformanceMetricsSnapshotImpl &&
            (identical(other.tenureMonths, tenureMonths) ||
                other.tenureMonths == tenureMonths) &&
            (identical(other.activeCustomers, activeCustomers) ||
                other.activeCustomers == activeCustomers) &&
            (identical(other.totalCustomers, totalCustomers) ||
                other.totalCustomers == totalCustomers) &&
            (identical(other.totalDepositsCount, totalDepositsCount) ||
                other.totalDepositsCount == totalDepositsCount) &&
            (identical(other.totalDepositsAmount, totalDepositsAmount) ||
                other.totalDepositsAmount == totalDepositsAmount) &&
            (identical(other.paidCollectionsAmount, paidCollectionsAmount) ||
                other.paidCollectionsAmount == paidCollectionsAmount) &&
            (identical(other.totalCommissionsEarned, totalCommissionsEarned) ||
                other.totalCommissionsEarned == totalCommissionsEarned));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      tenureMonths,
      activeCustomers,
      totalCustomers,
      totalDepositsCount,
      totalDepositsAmount,
      paidCollectionsAmount,
      totalCommissionsEarned);

  /// Create a copy of PerformanceMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PerformanceMetricsSnapshotImplCopyWith<_$PerformanceMetricsSnapshotImpl>
      get copyWith => __$$PerformanceMetricsSnapshotImplCopyWithImpl<
          _$PerformanceMetricsSnapshotImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PerformanceMetricsSnapshotImplToJson(
      this,
    );
  }
}

abstract class _PerformanceMetricsSnapshot extends PerformanceMetricsSnapshot {
  const factory _PerformanceMetricsSnapshot(
      {final int tenureMonths,
      final int activeCustomers,
      final int totalCustomers,
      final int totalDepositsCount,
      final double totalDepositsAmount,
      final double paidCollectionsAmount,
      final double totalCommissionsEarned}) = _$PerformanceMetricsSnapshotImpl;
  const _PerformanceMetricsSnapshot._() : super._();

  factory _PerformanceMetricsSnapshot.fromJson(Map<String, dynamic> json) =
      _$PerformanceMetricsSnapshotImpl.fromJson;

  @override
  int get tenureMonths;
  @override
  int get activeCustomers;
  @override
  int get totalCustomers;
  @override
  int get totalDepositsCount;
  @override
  double get totalDepositsAmount;
  @override
  double get paidCollectionsAmount;
  @override
  double get totalCommissionsEarned;

  /// Create a copy of PerformanceMetricsSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PerformanceMetricsSnapshotImplCopyWith<_$PerformanceMetricsSnapshotImpl>
      get copyWith => throw _privateConstructorUsedError;
}

EligibilityCriteriaSnapshot _$EligibilityCriteriaSnapshotFromJson(
    Map<String, dynamic> json) {
  return _EligibilityCriteriaSnapshot.fromJson(json);
}

/// @nodoc
mixin _$EligibilityCriteriaSnapshot {
  double get requiredTeamDeposit => throw _privateConstructorUsedError;
  double get actualTeamDeposit => throw _privateConstructorUsedError;
  bool get isTeamDepositMet => throw _privateConstructorUsedError;
  double get requiredIndividualDeposit => throw _privateConstructorUsedError;
  double get actualIndividualDeposit => throw _privateConstructorUsedError;
  bool get isIndividualDepositMet => throw _privateConstructorUsedError;
  int get requiredQualifyingFacilitators => throw _privateConstructorUsedError;
  int get actualQualifyingFacilitators => throw _privateConstructorUsedError;
  bool get isFacilitatorsMet => throw _privateConstructorUsedError;
  @JsonKey(name: 'required_converted_leads')
  int get requiredConvertedLeads => throw _privateConstructorUsedError;
  @JsonKey(name: 'actual_converted_leads')
  int get actualConvertedLeads => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_converted_leads_met')
  bool get isConvertedLeadsMet => throw _privateConstructorUsedError;

  /// Serializes this EligibilityCriteriaSnapshot to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EligibilityCriteriaSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EligibilityCriteriaSnapshotCopyWith<EligibilityCriteriaSnapshot>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EligibilityCriteriaSnapshotCopyWith<$Res> {
  factory $EligibilityCriteriaSnapshotCopyWith(
          EligibilityCriteriaSnapshot value,
          $Res Function(EligibilityCriteriaSnapshot) then) =
      _$EligibilityCriteriaSnapshotCopyWithImpl<$Res,
          EligibilityCriteriaSnapshot>;
  @useResult
  $Res call(
      {double requiredTeamDeposit,
      double actualTeamDeposit,
      bool isTeamDepositMet,
      double requiredIndividualDeposit,
      double actualIndividualDeposit,
      bool isIndividualDepositMet,
      int requiredQualifyingFacilitators,
      int actualQualifyingFacilitators,
      bool isFacilitatorsMet,
      @JsonKey(name: 'required_converted_leads') int requiredConvertedLeads,
      @JsonKey(name: 'actual_converted_leads') int actualConvertedLeads,
      @JsonKey(name: 'is_converted_leads_met') bool isConvertedLeadsMet});
}

/// @nodoc
class _$EligibilityCriteriaSnapshotCopyWithImpl<$Res,
        $Val extends EligibilityCriteriaSnapshot>
    implements $EligibilityCriteriaSnapshotCopyWith<$Res> {
  _$EligibilityCriteriaSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EligibilityCriteriaSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requiredTeamDeposit = null,
    Object? actualTeamDeposit = null,
    Object? isTeamDepositMet = null,
    Object? requiredIndividualDeposit = null,
    Object? actualIndividualDeposit = null,
    Object? isIndividualDepositMet = null,
    Object? requiredQualifyingFacilitators = null,
    Object? actualQualifyingFacilitators = null,
    Object? isFacilitatorsMet = null,
    Object? requiredConvertedLeads = null,
    Object? actualConvertedLeads = null,
    Object? isConvertedLeadsMet = null,
  }) {
    return _then(_value.copyWith(
      requiredTeamDeposit: null == requiredTeamDeposit
          ? _value.requiredTeamDeposit
          : requiredTeamDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      actualTeamDeposit: null == actualTeamDeposit
          ? _value.actualTeamDeposit
          : actualTeamDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      isTeamDepositMet: null == isTeamDepositMet
          ? _value.isTeamDepositMet
          : isTeamDepositMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredIndividualDeposit: null == requiredIndividualDeposit
          ? _value.requiredIndividualDeposit
          : requiredIndividualDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      actualIndividualDeposit: null == actualIndividualDeposit
          ? _value.actualIndividualDeposit
          : actualIndividualDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      isIndividualDepositMet: null == isIndividualDepositMet
          ? _value.isIndividualDepositMet
          : isIndividualDepositMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredQualifyingFacilitators: null == requiredQualifyingFacilitators
          ? _value.requiredQualifyingFacilitators
          : requiredQualifyingFacilitators // ignore: cast_nullable_to_non_nullable
              as int,
      actualQualifyingFacilitators: null == actualQualifyingFacilitators
          ? _value.actualQualifyingFacilitators
          : actualQualifyingFacilitators // ignore: cast_nullable_to_non_nullable
              as int,
      isFacilitatorsMet: null == isFacilitatorsMet
          ? _value.isFacilitatorsMet
          : isFacilitatorsMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredConvertedLeads: null == requiredConvertedLeads
          ? _value.requiredConvertedLeads
          : requiredConvertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      actualConvertedLeads: null == actualConvertedLeads
          ? _value.actualConvertedLeads
          : actualConvertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      isConvertedLeadsMet: null == isConvertedLeadsMet
          ? _value.isConvertedLeadsMet
          : isConvertedLeadsMet // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EligibilityCriteriaSnapshotImplCopyWith<$Res>
    implements $EligibilityCriteriaSnapshotCopyWith<$Res> {
  factory _$$EligibilityCriteriaSnapshotImplCopyWith(
          _$EligibilityCriteriaSnapshotImpl value,
          $Res Function(_$EligibilityCriteriaSnapshotImpl) then) =
      __$$EligibilityCriteriaSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double requiredTeamDeposit,
      double actualTeamDeposit,
      bool isTeamDepositMet,
      double requiredIndividualDeposit,
      double actualIndividualDeposit,
      bool isIndividualDepositMet,
      int requiredQualifyingFacilitators,
      int actualQualifyingFacilitators,
      bool isFacilitatorsMet,
      @JsonKey(name: 'required_converted_leads') int requiredConvertedLeads,
      @JsonKey(name: 'actual_converted_leads') int actualConvertedLeads,
      @JsonKey(name: 'is_converted_leads_met') bool isConvertedLeadsMet});
}

/// @nodoc
class __$$EligibilityCriteriaSnapshotImplCopyWithImpl<$Res>
    extends _$EligibilityCriteriaSnapshotCopyWithImpl<$Res,
        _$EligibilityCriteriaSnapshotImpl>
    implements _$$EligibilityCriteriaSnapshotImplCopyWith<$Res> {
  __$$EligibilityCriteriaSnapshotImplCopyWithImpl(
      _$EligibilityCriteriaSnapshotImpl _value,
      $Res Function(_$EligibilityCriteriaSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of EligibilityCriteriaSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? requiredTeamDeposit = null,
    Object? actualTeamDeposit = null,
    Object? isTeamDepositMet = null,
    Object? requiredIndividualDeposit = null,
    Object? actualIndividualDeposit = null,
    Object? isIndividualDepositMet = null,
    Object? requiredQualifyingFacilitators = null,
    Object? actualQualifyingFacilitators = null,
    Object? isFacilitatorsMet = null,
    Object? requiredConvertedLeads = null,
    Object? actualConvertedLeads = null,
    Object? isConvertedLeadsMet = null,
  }) {
    return _then(_$EligibilityCriteriaSnapshotImpl(
      requiredTeamDeposit: null == requiredTeamDeposit
          ? _value.requiredTeamDeposit
          : requiredTeamDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      actualTeamDeposit: null == actualTeamDeposit
          ? _value.actualTeamDeposit
          : actualTeamDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      isTeamDepositMet: null == isTeamDepositMet
          ? _value.isTeamDepositMet
          : isTeamDepositMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredIndividualDeposit: null == requiredIndividualDeposit
          ? _value.requiredIndividualDeposit
          : requiredIndividualDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      actualIndividualDeposit: null == actualIndividualDeposit
          ? _value.actualIndividualDeposit
          : actualIndividualDeposit // ignore: cast_nullable_to_non_nullable
              as double,
      isIndividualDepositMet: null == isIndividualDepositMet
          ? _value.isIndividualDepositMet
          : isIndividualDepositMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredQualifyingFacilitators: null == requiredQualifyingFacilitators
          ? _value.requiredQualifyingFacilitators
          : requiredQualifyingFacilitators // ignore: cast_nullable_to_non_nullable
              as int,
      actualQualifyingFacilitators: null == actualQualifyingFacilitators
          ? _value.actualQualifyingFacilitators
          : actualQualifyingFacilitators // ignore: cast_nullable_to_non_nullable
              as int,
      isFacilitatorsMet: null == isFacilitatorsMet
          ? _value.isFacilitatorsMet
          : isFacilitatorsMet // ignore: cast_nullable_to_non_nullable
              as bool,
      requiredConvertedLeads: null == requiredConvertedLeads
          ? _value.requiredConvertedLeads
          : requiredConvertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      actualConvertedLeads: null == actualConvertedLeads
          ? _value.actualConvertedLeads
          : actualConvertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      isConvertedLeadsMet: null == isConvertedLeadsMet
          ? _value.isConvertedLeadsMet
          : isConvertedLeadsMet // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$EligibilityCriteriaSnapshotImpl extends _EligibilityCriteriaSnapshot {
  const _$EligibilityCriteriaSnapshotImpl(
      {this.requiredTeamDeposit = 0.0,
      this.actualTeamDeposit = 0.0,
      this.isTeamDepositMet = false,
      this.requiredIndividualDeposit = 0.0,
      this.actualIndividualDeposit = 0.0,
      this.isIndividualDepositMet = false,
      this.requiredQualifyingFacilitators = 0,
      this.actualQualifyingFacilitators = 0,
      this.isFacilitatorsMet = false,
      @JsonKey(name: 'required_converted_leads')
      this.requiredConvertedLeads = 10,
      @JsonKey(name: 'actual_converted_leads') this.actualConvertedLeads = 0,
      @JsonKey(name: 'is_converted_leads_met')
      this.isConvertedLeadsMet = false})
      : super._();

  factory _$EligibilityCriteriaSnapshotImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$EligibilityCriteriaSnapshotImplFromJson(json);

  @override
  @JsonKey()
  final double requiredTeamDeposit;
  @override
  @JsonKey()
  final double actualTeamDeposit;
  @override
  @JsonKey()
  final bool isTeamDepositMet;
  @override
  @JsonKey()
  final double requiredIndividualDeposit;
  @override
  @JsonKey()
  final double actualIndividualDeposit;
  @override
  @JsonKey()
  final bool isIndividualDepositMet;
  @override
  @JsonKey()
  final int requiredQualifyingFacilitators;
  @override
  @JsonKey()
  final int actualQualifyingFacilitators;
  @override
  @JsonKey()
  final bool isFacilitatorsMet;
  @override
  @JsonKey(name: 'required_converted_leads')
  final int requiredConvertedLeads;
  @override
  @JsonKey(name: 'actual_converted_leads')
  final int actualConvertedLeads;
  @override
  @JsonKey(name: 'is_converted_leads_met')
  final bool isConvertedLeadsMet;

  @override
  String toString() {
    return 'EligibilityCriteriaSnapshot(requiredTeamDeposit: $requiredTeamDeposit, actualTeamDeposit: $actualTeamDeposit, isTeamDepositMet: $isTeamDepositMet, requiredIndividualDeposit: $requiredIndividualDeposit, actualIndividualDeposit: $actualIndividualDeposit, isIndividualDepositMet: $isIndividualDepositMet, requiredQualifyingFacilitators: $requiredQualifyingFacilitators, actualQualifyingFacilitators: $actualQualifyingFacilitators, isFacilitatorsMet: $isFacilitatorsMet, requiredConvertedLeads: $requiredConvertedLeads, actualConvertedLeads: $actualConvertedLeads, isConvertedLeadsMet: $isConvertedLeadsMet)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EligibilityCriteriaSnapshotImpl &&
            (identical(other.requiredTeamDeposit, requiredTeamDeposit) ||
                other.requiredTeamDeposit == requiredTeamDeposit) &&
            (identical(other.actualTeamDeposit, actualTeamDeposit) ||
                other.actualTeamDeposit == actualTeamDeposit) &&
            (identical(other.isTeamDepositMet, isTeamDepositMet) ||
                other.isTeamDepositMet == isTeamDepositMet) &&
            (identical(other.requiredIndividualDeposit,
                    requiredIndividualDeposit) ||
                other.requiredIndividualDeposit == requiredIndividualDeposit) &&
            (identical(
                    other.actualIndividualDeposit, actualIndividualDeposit) ||
                other.actualIndividualDeposit == actualIndividualDeposit) &&
            (identical(other.isIndividualDepositMet, isIndividualDepositMet) ||
                other.isIndividualDepositMet == isIndividualDepositMet) &&
            (identical(other.requiredQualifyingFacilitators,
                    requiredQualifyingFacilitators) ||
                other.requiredQualifyingFacilitators ==
                    requiredQualifyingFacilitators) &&
            (identical(other.actualQualifyingFacilitators,
                    actualQualifyingFacilitators) ||
                other.actualQualifyingFacilitators ==
                    actualQualifyingFacilitators) &&
            (identical(other.isFacilitatorsMet, isFacilitatorsMet) ||
                other.isFacilitatorsMet == isFacilitatorsMet) &&
            (identical(other.requiredConvertedLeads, requiredConvertedLeads) ||
                other.requiredConvertedLeads == requiredConvertedLeads) &&
            (identical(other.actualConvertedLeads, actualConvertedLeads) ||
                other.actualConvertedLeads == actualConvertedLeads) &&
            (identical(other.isConvertedLeadsMet, isConvertedLeadsMet) ||
                other.isConvertedLeadsMet == isConvertedLeadsMet));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      requiredTeamDeposit,
      actualTeamDeposit,
      isTeamDepositMet,
      requiredIndividualDeposit,
      actualIndividualDeposit,
      isIndividualDepositMet,
      requiredQualifyingFacilitators,
      actualQualifyingFacilitators,
      isFacilitatorsMet,
      requiredConvertedLeads,
      actualConvertedLeads,
      isConvertedLeadsMet);

  /// Create a copy of EligibilityCriteriaSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EligibilityCriteriaSnapshotImplCopyWith<_$EligibilityCriteriaSnapshotImpl>
      get copyWith => __$$EligibilityCriteriaSnapshotImplCopyWithImpl<
          _$EligibilityCriteriaSnapshotImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EligibilityCriteriaSnapshotImplToJson(
      this,
    );
  }
}

abstract class _EligibilityCriteriaSnapshot
    extends EligibilityCriteriaSnapshot {
  const factory _EligibilityCriteriaSnapshot(
      {final double requiredTeamDeposit,
      final double actualTeamDeposit,
      final bool isTeamDepositMet,
      final double requiredIndividualDeposit,
      final double actualIndividualDeposit,
      final bool isIndividualDepositMet,
      final int requiredQualifyingFacilitators,
      final int actualQualifyingFacilitators,
      final bool isFacilitatorsMet,
      @JsonKey(name: 'required_converted_leads')
      final int requiredConvertedLeads,
      @JsonKey(name: 'actual_converted_leads') final int actualConvertedLeads,
      @JsonKey(name: 'is_converted_leads_met')
      final bool isConvertedLeadsMet}) = _$EligibilityCriteriaSnapshotImpl;
  const _EligibilityCriteriaSnapshot._() : super._();

  factory _EligibilityCriteriaSnapshot.fromJson(Map<String, dynamic> json) =
      _$EligibilityCriteriaSnapshotImpl.fromJson;

  @override
  double get requiredTeamDeposit;
  @override
  double get actualTeamDeposit;
  @override
  bool get isTeamDepositMet;
  @override
  double get requiredIndividualDeposit;
  @override
  double get actualIndividualDeposit;
  @override
  bool get isIndividualDepositMet;
  @override
  int get requiredQualifyingFacilitators;
  @override
  int get actualQualifyingFacilitators;
  @override
  bool get isFacilitatorsMet;
  @override
  @JsonKey(name: 'required_converted_leads')
  int get requiredConvertedLeads;
  @override
  @JsonKey(name: 'actual_converted_leads')
  int get actualConvertedLeads;
  @override
  @JsonKey(name: 'is_converted_leads_met')
  bool get isConvertedLeadsMet;

  /// Create a copy of EligibilityCriteriaSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EligibilityCriteriaSnapshotImplCopyWith<_$EligibilityCriteriaSnapshotImpl>
      get copyWith => throw _privateConstructorUsedError;
}

CareerEvaluationModel _$CareerEvaluationModelFromJson(
    Map<String, dynamic> json) {
  return _CareerEvaluationModel.fromJson(json);
}

/// @nodoc
mixin _$CareerEvaluationModel {
  /// `YYYY-MM`
  String get period => throw _privateConstructorUsedError;
  AgentRankSummary get currentRank => throw _privateConstructorUsedError;
  AgentRankSummary? get nextRank => throw _privateConstructorUsedError;

  /// `0 – 100`
  double get compositeScore => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  CareerEligibilityBadge get eligibilityBadge =>
      throw _privateConstructorUsedError;
  bool get hasPendingPromotionRequest => throw _privateConstructorUsedError;
  TargetAchievementBreakdown get targetAchievement =>
      throw _privateConstructorUsedError;
  PerformanceMetricsSnapshot get performanceMetrics =>
      throw _privateConstructorUsedError;
  EligibilityCriteriaSnapshot get eligibilityCriteria =>
      throw _privateConstructorUsedError;
  DateTime? get requestedAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this CareerEvaluationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CareerEvaluationModelCopyWith<CareerEvaluationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CareerEvaluationModelCopyWith<$Res> {
  factory $CareerEvaluationModelCopyWith(CareerEvaluationModel value,
          $Res Function(CareerEvaluationModel) then) =
      _$CareerEvaluationModelCopyWithImpl<$Res, CareerEvaluationModel>;
  @useResult
  $Res call(
      {String period,
      AgentRankSummary currentRank,
      AgentRankSummary? nextRank,
      double compositeScore,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      CareerEligibilityBadge eligibilityBadge,
      bool hasPendingPromotionRequest,
      TargetAchievementBreakdown targetAchievement,
      PerformanceMetricsSnapshot performanceMetrics,
      EligibilityCriteriaSnapshot eligibilityCriteria,
      DateTime? requestedAt,
      DateTime? updatedAt});

  $AgentRankSummaryCopyWith<$Res> get currentRank;
  $AgentRankSummaryCopyWith<$Res>? get nextRank;
  $TargetAchievementBreakdownCopyWith<$Res> get targetAchievement;
  $PerformanceMetricsSnapshotCopyWith<$Res> get performanceMetrics;
  $EligibilityCriteriaSnapshotCopyWith<$Res> get eligibilityCriteria;
}

/// @nodoc
class _$CareerEvaluationModelCopyWithImpl<$Res,
        $Val extends CareerEvaluationModel>
    implements $CareerEvaluationModelCopyWith<$Res> {
  _$CareerEvaluationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? currentRank = null,
    Object? nextRank = freezed,
    Object? compositeScore = null,
    Object? eligibilityBadge = null,
    Object? hasPendingPromotionRequest = null,
    Object? targetAchievement = null,
    Object? performanceMetrics = null,
    Object? eligibilityCriteria = null,
    Object? requestedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_value.copyWith(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      currentRank: null == currentRank
          ? _value.currentRank
          : currentRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      nextRank: freezed == nextRank
          ? _value.nextRank
          : nextRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary?,
      compositeScore: null == compositeScore
          ? _value.compositeScore
          : compositeScore // ignore: cast_nullable_to_non_nullable
              as double,
      eligibilityBadge: null == eligibilityBadge
          ? _value.eligibilityBadge
          : eligibilityBadge // ignore: cast_nullable_to_non_nullable
              as CareerEligibilityBadge,
      hasPendingPromotionRequest: null == hasPendingPromotionRequest
          ? _value.hasPendingPromotionRequest
          : hasPendingPromotionRequest // ignore: cast_nullable_to_non_nullable
              as bool,
      targetAchievement: null == targetAchievement
          ? _value.targetAchievement
          : targetAchievement // ignore: cast_nullable_to_non_nullable
              as TargetAchievementBreakdown,
      performanceMetrics: null == performanceMetrics
          ? _value.performanceMetrics
          : performanceMetrics // ignore: cast_nullable_to_non_nullable
              as PerformanceMetricsSnapshot,
      eligibilityCriteria: null == eligibilityCriteria
          ? _value.eligibilityCriteria
          : eligibilityCriteria // ignore: cast_nullable_to_non_nullable
              as EligibilityCriteriaSnapshot,
      requestedAt: freezed == requestedAt
          ? _value.requestedAt
          : requestedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentRankSummaryCopyWith<$Res> get currentRank {
    return $AgentRankSummaryCopyWith<$Res>(_value.currentRank, (value) {
      return _then(_value.copyWith(currentRank: value) as $Val);
    });
  }

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentRankSummaryCopyWith<$Res>? get nextRank {
    if (_value.nextRank == null) {
      return null;
    }

    return $AgentRankSummaryCopyWith<$Res>(_value.nextRank!, (value) {
      return _then(_value.copyWith(nextRank: value) as $Val);
    });
  }

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TargetAchievementBreakdownCopyWith<$Res> get targetAchievement {
    return $TargetAchievementBreakdownCopyWith<$Res>(_value.targetAchievement,
        (value) {
      return _then(_value.copyWith(targetAchievement: value) as $Val);
    });
  }

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PerformanceMetricsSnapshotCopyWith<$Res> get performanceMetrics {
    return $PerformanceMetricsSnapshotCopyWith<$Res>(_value.performanceMetrics,
        (value) {
      return _then(_value.copyWith(performanceMetrics: value) as $Val);
    });
  }

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EligibilityCriteriaSnapshotCopyWith<$Res> get eligibilityCriteria {
    return $EligibilityCriteriaSnapshotCopyWith<$Res>(
        _value.eligibilityCriteria, (value) {
      return _then(_value.copyWith(eligibilityCriteria: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CareerEvaluationModelImplCopyWith<$Res>
    implements $CareerEvaluationModelCopyWith<$Res> {
  factory _$$CareerEvaluationModelImplCopyWith(
          _$CareerEvaluationModelImpl value,
          $Res Function(_$CareerEvaluationModelImpl) then) =
      __$$CareerEvaluationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String period,
      AgentRankSummary currentRank,
      AgentRankSummary? nextRank,
      double compositeScore,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      CareerEligibilityBadge eligibilityBadge,
      bool hasPendingPromotionRequest,
      TargetAchievementBreakdown targetAchievement,
      PerformanceMetricsSnapshot performanceMetrics,
      EligibilityCriteriaSnapshot eligibilityCriteria,
      DateTime? requestedAt,
      DateTime? updatedAt});

  @override
  $AgentRankSummaryCopyWith<$Res> get currentRank;
  @override
  $AgentRankSummaryCopyWith<$Res>? get nextRank;
  @override
  $TargetAchievementBreakdownCopyWith<$Res> get targetAchievement;
  @override
  $PerformanceMetricsSnapshotCopyWith<$Res> get performanceMetrics;
  @override
  $EligibilityCriteriaSnapshotCopyWith<$Res> get eligibilityCriteria;
}

/// @nodoc
class __$$CareerEvaluationModelImplCopyWithImpl<$Res>
    extends _$CareerEvaluationModelCopyWithImpl<$Res,
        _$CareerEvaluationModelImpl>
    implements _$$CareerEvaluationModelImplCopyWith<$Res> {
  __$$CareerEvaluationModelImplCopyWithImpl(_$CareerEvaluationModelImpl _value,
      $Res Function(_$CareerEvaluationModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? currentRank = null,
    Object? nextRank = freezed,
    Object? compositeScore = null,
    Object? eligibilityBadge = null,
    Object? hasPendingPromotionRequest = null,
    Object? targetAchievement = null,
    Object? performanceMetrics = null,
    Object? eligibilityCriteria = null,
    Object? requestedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_$CareerEvaluationModelImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      currentRank: null == currentRank
          ? _value.currentRank
          : currentRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      nextRank: freezed == nextRank
          ? _value.nextRank
          : nextRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary?,
      compositeScore: null == compositeScore
          ? _value.compositeScore
          : compositeScore // ignore: cast_nullable_to_non_nullable
              as double,
      eligibilityBadge: null == eligibilityBadge
          ? _value.eligibilityBadge
          : eligibilityBadge // ignore: cast_nullable_to_non_nullable
              as CareerEligibilityBadge,
      hasPendingPromotionRequest: null == hasPendingPromotionRequest
          ? _value.hasPendingPromotionRequest
          : hasPendingPromotionRequest // ignore: cast_nullable_to_non_nullable
              as bool,
      targetAchievement: null == targetAchievement
          ? _value.targetAchievement
          : targetAchievement // ignore: cast_nullable_to_non_nullable
              as TargetAchievementBreakdown,
      performanceMetrics: null == performanceMetrics
          ? _value.performanceMetrics
          : performanceMetrics // ignore: cast_nullable_to_non_nullable
              as PerformanceMetricsSnapshot,
      eligibilityCriteria: null == eligibilityCriteria
          ? _value.eligibilityCriteria
          : eligibilityCriteria // ignore: cast_nullable_to_non_nullable
              as EligibilityCriteriaSnapshot,
      requestedAt: freezed == requestedAt
          ? _value.requestedAt
          : requestedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CareerEvaluationModelImpl extends _CareerEvaluationModel {
  const _$CareerEvaluationModelImpl(
      {this.period = '',
      required this.currentRank,
      this.nextRank,
      this.compositeScore = 0.0,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      this.eligibilityBadge = CareerEligibilityBadge.inProgress,
      this.hasPendingPromotionRequest = false,
      required this.targetAchievement,
      required this.performanceMetrics,
      required this.eligibilityCriteria,
      this.requestedAt,
      this.updatedAt})
      : super._();

  factory _$CareerEvaluationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CareerEvaluationModelImplFromJson(json);

  /// `YYYY-MM`
  @override
  @JsonKey()
  final String period;
  @override
  final AgentRankSummary currentRank;
  @override
  final AgentRankSummary? nextRank;

  /// `0 – 100`
  @override
  @JsonKey()
  final double compositeScore;
  @override
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  final CareerEligibilityBadge eligibilityBadge;
  @override
  @JsonKey()
  final bool hasPendingPromotionRequest;
  @override
  final TargetAchievementBreakdown targetAchievement;
  @override
  final PerformanceMetricsSnapshot performanceMetrics;
  @override
  final EligibilityCriteriaSnapshot eligibilityCriteria;
  @override
  final DateTime? requestedAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'CareerEvaluationModel(period: $period, currentRank: $currentRank, nextRank: $nextRank, compositeScore: $compositeScore, eligibilityBadge: $eligibilityBadge, hasPendingPromotionRequest: $hasPendingPromotionRequest, targetAchievement: $targetAchievement, performanceMetrics: $performanceMetrics, eligibilityCriteria: $eligibilityCriteria, requestedAt: $requestedAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CareerEvaluationModelImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.currentRank, currentRank) ||
                other.currentRank == currentRank) &&
            (identical(other.nextRank, nextRank) ||
                other.nextRank == nextRank) &&
            (identical(other.compositeScore, compositeScore) ||
                other.compositeScore == compositeScore) &&
            (identical(other.eligibilityBadge, eligibilityBadge) ||
                other.eligibilityBadge == eligibilityBadge) &&
            (identical(other.hasPendingPromotionRequest,
                    hasPendingPromotionRequest) ||
                other.hasPendingPromotionRequest ==
                    hasPendingPromotionRequest) &&
            (identical(other.targetAchievement, targetAchievement) ||
                other.targetAchievement == targetAchievement) &&
            (identical(other.performanceMetrics, performanceMetrics) ||
                other.performanceMetrics == performanceMetrics) &&
            (identical(other.eligibilityCriteria, eligibilityCriteria) ||
                other.eligibilityCriteria == eligibilityCriteria) &&
            (identical(other.requestedAt, requestedAt) ||
                other.requestedAt == requestedAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      currentRank,
      nextRank,
      compositeScore,
      eligibilityBadge,
      hasPendingPromotionRequest,
      targetAchievement,
      performanceMetrics,
      eligibilityCriteria,
      requestedAt,
      updatedAt);

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CareerEvaluationModelImplCopyWith<_$CareerEvaluationModelImpl>
      get copyWith => __$$CareerEvaluationModelImplCopyWithImpl<
          _$CareerEvaluationModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CareerEvaluationModelImplToJson(
      this,
    );
  }
}

abstract class _CareerEvaluationModel extends CareerEvaluationModel {
  const factory _CareerEvaluationModel(
      {final String period,
      required final AgentRankSummary currentRank,
      final AgentRankSummary? nextRank,
      final double compositeScore,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      final CareerEligibilityBadge eligibilityBadge,
      final bool hasPendingPromotionRequest,
      required final TargetAchievementBreakdown targetAchievement,
      required final PerformanceMetricsSnapshot performanceMetrics,
      required final EligibilityCriteriaSnapshot eligibilityCriteria,
      final DateTime? requestedAt,
      final DateTime? updatedAt}) = _$CareerEvaluationModelImpl;
  const _CareerEvaluationModel._() : super._();

  factory _CareerEvaluationModel.fromJson(Map<String, dynamic> json) =
      _$CareerEvaluationModelImpl.fromJson;

  /// `YYYY-MM`
  @override
  String get period;
  @override
  AgentRankSummary get currentRank;
  @override
  AgentRankSummary? get nextRank;

  /// `0 – 100`
  @override
  double get compositeScore;
  @override
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  CareerEligibilityBadge get eligibilityBadge;
  @override
  bool get hasPendingPromotionRequest;
  @override
  TargetAchievementBreakdown get targetAchievement;
  @override
  PerformanceMetricsSnapshot get performanceMetrics;
  @override
  EligibilityCriteriaSnapshot get eligibilityCriteria;
  @override
  DateTime? get requestedAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of CareerEvaluationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CareerEvaluationModelImplCopyWith<_$CareerEvaluationModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
