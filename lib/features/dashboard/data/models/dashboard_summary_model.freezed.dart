// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DashboardKpis _$DashboardKpisFromJson(Map<String, dynamic> json) {
  return _DashboardKpis.fromJson(json);
}

/// @nodoc
mixin _$DashboardKpis {
  /// My Business Leads (total count).
  int get totalLeads => throw _privateConstructorUsedError;

  /// `+X new` pill.
  int get newLeadsCount => throw _privateConstructorUsedError;

  /// Converted Leads count.
  int get convertedLeads => throw _privateConstructorUsedError;

  /// `converted / total * 100`.
  double get conversionRate => throw _privateConstructorUsedError;

  /// `₹` sum of `PENDING` commissions.
  double get pendingCommissionAmount => throw _privateConstructorUsedError;

  /// `₹` sum of `APPROVED + PAYABLE + PAID` commissions.
  double get earnedCommissionAmount => throw _privateConstructorUsedError;
  int get dueTodayFollowUps => throw _privateConstructorUsedError;
  int get overdueFollowUps => throw _privateConstructorUsedError;
  int get totalDownlines => throw _privateConstructorUsedError;

  /// Serializes this DashboardKpis to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardKpis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardKpisCopyWith<DashboardKpis> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardKpisCopyWith<$Res> {
  factory $DashboardKpisCopyWith(
          DashboardKpis value, $Res Function(DashboardKpis) then) =
      _$DashboardKpisCopyWithImpl<$Res, DashboardKpis>;
  @useResult
  $Res call(
      {int totalLeads,
      int newLeadsCount,
      int convertedLeads,
      double conversionRate,
      double pendingCommissionAmount,
      double earnedCommissionAmount,
      int dueTodayFollowUps,
      int overdueFollowUps,
      int totalDownlines});
}

/// @nodoc
class _$DashboardKpisCopyWithImpl<$Res, $Val extends DashboardKpis>
    implements $DashboardKpisCopyWith<$Res> {
  _$DashboardKpisCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardKpis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalLeads = null,
    Object? newLeadsCount = null,
    Object? convertedLeads = null,
    Object? conversionRate = null,
    Object? pendingCommissionAmount = null,
    Object? earnedCommissionAmount = null,
    Object? dueTodayFollowUps = null,
    Object? overdueFollowUps = null,
    Object? totalDownlines = null,
  }) {
    return _then(_value.copyWith(
      totalLeads: null == totalLeads
          ? _value.totalLeads
          : totalLeads // ignore: cast_nullable_to_non_nullable
              as int,
      newLeadsCount: null == newLeadsCount
          ? _value.newLeadsCount
          : newLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      convertedLeads: null == convertedLeads
          ? _value.convertedLeads
          : convertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      conversionRate: null == conversionRate
          ? _value.conversionRate
          : conversionRate // ignore: cast_nullable_to_non_nullable
              as double,
      pendingCommissionAmount: null == pendingCommissionAmount
          ? _value.pendingCommissionAmount
          : pendingCommissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      earnedCommissionAmount: null == earnedCommissionAmount
          ? _value.earnedCommissionAmount
          : earnedCommissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      dueTodayFollowUps: null == dueTodayFollowUps
          ? _value.dueTodayFollowUps
          : dueTodayFollowUps // ignore: cast_nullable_to_non_nullable
              as int,
      overdueFollowUps: null == overdueFollowUps
          ? _value.overdueFollowUps
          : overdueFollowUps // ignore: cast_nullable_to_non_nullable
              as int,
      totalDownlines: null == totalDownlines
          ? _value.totalDownlines
          : totalDownlines // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DashboardKpisImplCopyWith<$Res>
    implements $DashboardKpisCopyWith<$Res> {
  factory _$$DashboardKpisImplCopyWith(
          _$DashboardKpisImpl value, $Res Function(_$DashboardKpisImpl) then) =
      __$$DashboardKpisImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalLeads,
      int newLeadsCount,
      int convertedLeads,
      double conversionRate,
      double pendingCommissionAmount,
      double earnedCommissionAmount,
      int dueTodayFollowUps,
      int overdueFollowUps,
      int totalDownlines});
}

/// @nodoc
class __$$DashboardKpisImplCopyWithImpl<$Res>
    extends _$DashboardKpisCopyWithImpl<$Res, _$DashboardKpisImpl>
    implements _$$DashboardKpisImplCopyWith<$Res> {
  __$$DashboardKpisImplCopyWithImpl(
      _$DashboardKpisImpl _value, $Res Function(_$DashboardKpisImpl) _then)
      : super(_value, _then);

  /// Create a copy of DashboardKpis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalLeads = null,
    Object? newLeadsCount = null,
    Object? convertedLeads = null,
    Object? conversionRate = null,
    Object? pendingCommissionAmount = null,
    Object? earnedCommissionAmount = null,
    Object? dueTodayFollowUps = null,
    Object? overdueFollowUps = null,
    Object? totalDownlines = null,
  }) {
    return _then(_$DashboardKpisImpl(
      totalLeads: null == totalLeads
          ? _value.totalLeads
          : totalLeads // ignore: cast_nullable_to_non_nullable
              as int,
      newLeadsCount: null == newLeadsCount
          ? _value.newLeadsCount
          : newLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      convertedLeads: null == convertedLeads
          ? _value.convertedLeads
          : convertedLeads // ignore: cast_nullable_to_non_nullable
              as int,
      conversionRate: null == conversionRate
          ? _value.conversionRate
          : conversionRate // ignore: cast_nullable_to_non_nullable
              as double,
      pendingCommissionAmount: null == pendingCommissionAmount
          ? _value.pendingCommissionAmount
          : pendingCommissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      earnedCommissionAmount: null == earnedCommissionAmount
          ? _value.earnedCommissionAmount
          : earnedCommissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      dueTodayFollowUps: null == dueTodayFollowUps
          ? _value.dueTodayFollowUps
          : dueTodayFollowUps // ignore: cast_nullable_to_non_nullable
              as int,
      overdueFollowUps: null == overdueFollowUps
          ? _value.overdueFollowUps
          : overdueFollowUps // ignore: cast_nullable_to_non_nullable
              as int,
      totalDownlines: null == totalDownlines
          ? _value.totalDownlines
          : totalDownlines // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardKpisImpl implements _DashboardKpis {
  const _$DashboardKpisImpl(
      {this.totalLeads = 0,
      this.newLeadsCount = 0,
      this.convertedLeads = 0,
      this.conversionRate = 0.0,
      this.pendingCommissionAmount = 0.0,
      this.earnedCommissionAmount = 0.0,
      this.dueTodayFollowUps = 0,
      this.overdueFollowUps = 0,
      this.totalDownlines = 0});

  factory _$DashboardKpisImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardKpisImplFromJson(json);

  /// My Business Leads (total count).
  @override
  @JsonKey()
  final int totalLeads;

  /// `+X new` pill.
  @override
  @JsonKey()
  final int newLeadsCount;

  /// Converted Leads count.
  @override
  @JsonKey()
  final int convertedLeads;

  /// `converted / total * 100`.
  @override
  @JsonKey()
  final double conversionRate;

  /// `₹` sum of `PENDING` commissions.
  @override
  @JsonKey()
  final double pendingCommissionAmount;

  /// `₹` sum of `APPROVED + PAYABLE + PAID` commissions.
  @override
  @JsonKey()
  final double earnedCommissionAmount;
  @override
  @JsonKey()
  final int dueTodayFollowUps;
  @override
  @JsonKey()
  final int overdueFollowUps;
  @override
  @JsonKey()
  final int totalDownlines;

  @override
  String toString() {
    return 'DashboardKpis(totalLeads: $totalLeads, newLeadsCount: $newLeadsCount, convertedLeads: $convertedLeads, conversionRate: $conversionRate, pendingCommissionAmount: $pendingCommissionAmount, earnedCommissionAmount: $earnedCommissionAmount, dueTodayFollowUps: $dueTodayFollowUps, overdueFollowUps: $overdueFollowUps, totalDownlines: $totalDownlines)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardKpisImpl &&
            (identical(other.totalLeads, totalLeads) ||
                other.totalLeads == totalLeads) &&
            (identical(other.newLeadsCount, newLeadsCount) ||
                other.newLeadsCount == newLeadsCount) &&
            (identical(other.convertedLeads, convertedLeads) ||
                other.convertedLeads == convertedLeads) &&
            (identical(other.conversionRate, conversionRate) ||
                other.conversionRate == conversionRate) &&
            (identical(
                    other.pendingCommissionAmount, pendingCommissionAmount) ||
                other.pendingCommissionAmount == pendingCommissionAmount) &&
            (identical(other.earnedCommissionAmount, earnedCommissionAmount) ||
                other.earnedCommissionAmount == earnedCommissionAmount) &&
            (identical(other.dueTodayFollowUps, dueTodayFollowUps) ||
                other.dueTodayFollowUps == dueTodayFollowUps) &&
            (identical(other.overdueFollowUps, overdueFollowUps) ||
                other.overdueFollowUps == overdueFollowUps) &&
            (identical(other.totalDownlines, totalDownlines) ||
                other.totalDownlines == totalDownlines));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalLeads,
      newLeadsCount,
      convertedLeads,
      conversionRate,
      pendingCommissionAmount,
      earnedCommissionAmount,
      dueTodayFollowUps,
      overdueFollowUps,
      totalDownlines);

  /// Create a copy of DashboardKpis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardKpisImplCopyWith<_$DashboardKpisImpl> get copyWith =>
      __$$DashboardKpisImplCopyWithImpl<_$DashboardKpisImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardKpisImplToJson(
      this,
    );
  }
}

abstract class _DashboardKpis implements DashboardKpis {
  const factory _DashboardKpis(
      {final int totalLeads,
      final int newLeadsCount,
      final int convertedLeads,
      final double conversionRate,
      final double pendingCommissionAmount,
      final double earnedCommissionAmount,
      final int dueTodayFollowUps,
      final int overdueFollowUps,
      final int totalDownlines}) = _$DashboardKpisImpl;

  factory _DashboardKpis.fromJson(Map<String, dynamic> json) =
      _$DashboardKpisImpl.fromJson;

  /// My Business Leads (total count).
  @override
  int get totalLeads;

  /// `+X new` pill.
  @override
  int get newLeadsCount;

  /// Converted Leads count.
  @override
  int get convertedLeads;

  /// `converted / total * 100`.
  @override
  double get conversionRate;

  /// `₹` sum of `PENDING` commissions.
  @override
  double get pendingCommissionAmount;

  /// `₹` sum of `APPROVED + PAYABLE + PAID` commissions.
  @override
  double get earnedCommissionAmount;
  @override
  int get dueTodayFollowUps;
  @override
  int get overdueFollowUps;
  @override
  int get totalDownlines;

  /// Create a copy of DashboardKpis
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardKpisImplCopyWith<_$DashboardKpisImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CareerSnapshot _$CareerSnapshotFromJson(Map<String, dynamic> json) {
  return _CareerSnapshot.fromJson(json);
}

/// @nodoc
mixin _$CareerSnapshot {
  String get currentRankName => throw _privateConstructorUsedError;
  int get currentRankLevel => throw _privateConstructorUsedError;
  String? get nextRankName => throw _privateConstructorUsedError;
  int? get nextRankLevel => throw _privateConstructorUsedError;

  /// `0 – 100`
  double get compositeScore => throw _privateConstructorUsedError;

  /// `0 – 100`
  double get progressPercentage => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  CareerEligibilityBadge get eligibilityBadge =>
      throw _privateConstructorUsedError;

  /// Serializes this CareerSnapshot to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CareerSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CareerSnapshotCopyWith<CareerSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CareerSnapshotCopyWith<$Res> {
  factory $CareerSnapshotCopyWith(
          CareerSnapshot value, $Res Function(CareerSnapshot) then) =
      _$CareerSnapshotCopyWithImpl<$Res, CareerSnapshot>;
  @useResult
  $Res call(
      {String currentRankName,
      int currentRankLevel,
      String? nextRankName,
      int? nextRankLevel,
      double compositeScore,
      double progressPercentage,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      CareerEligibilityBadge eligibilityBadge});
}

/// @nodoc
class _$CareerSnapshotCopyWithImpl<$Res, $Val extends CareerSnapshot>
    implements $CareerSnapshotCopyWith<$Res> {
  _$CareerSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CareerSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentRankName = null,
    Object? currentRankLevel = null,
    Object? nextRankName = freezed,
    Object? nextRankLevel = freezed,
    Object? compositeScore = null,
    Object? progressPercentage = null,
    Object? eligibilityBadge = null,
  }) {
    return _then(_value.copyWith(
      currentRankName: null == currentRankName
          ? _value.currentRankName
          : currentRankName // ignore: cast_nullable_to_non_nullable
              as String,
      currentRankLevel: null == currentRankLevel
          ? _value.currentRankLevel
          : currentRankLevel // ignore: cast_nullable_to_non_nullable
              as int,
      nextRankName: freezed == nextRankName
          ? _value.nextRankName
          : nextRankName // ignore: cast_nullable_to_non_nullable
              as String?,
      nextRankLevel: freezed == nextRankLevel
          ? _value.nextRankLevel
          : nextRankLevel // ignore: cast_nullable_to_non_nullable
              as int?,
      compositeScore: null == compositeScore
          ? _value.compositeScore
          : compositeScore // ignore: cast_nullable_to_non_nullable
              as double,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as double,
      eligibilityBadge: null == eligibilityBadge
          ? _value.eligibilityBadge
          : eligibilityBadge // ignore: cast_nullable_to_non_nullable
              as CareerEligibilityBadge,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CareerSnapshotImplCopyWith<$Res>
    implements $CareerSnapshotCopyWith<$Res> {
  factory _$$CareerSnapshotImplCopyWith(_$CareerSnapshotImpl value,
          $Res Function(_$CareerSnapshotImpl) then) =
      __$$CareerSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String currentRankName,
      int currentRankLevel,
      String? nextRankName,
      int? nextRankLevel,
      double compositeScore,
      double progressPercentage,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      CareerEligibilityBadge eligibilityBadge});
}

/// @nodoc
class __$$CareerSnapshotImplCopyWithImpl<$Res>
    extends _$CareerSnapshotCopyWithImpl<$Res, _$CareerSnapshotImpl>
    implements _$$CareerSnapshotImplCopyWith<$Res> {
  __$$CareerSnapshotImplCopyWithImpl(
      _$CareerSnapshotImpl _value, $Res Function(_$CareerSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of CareerSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentRankName = null,
    Object? currentRankLevel = null,
    Object? nextRankName = freezed,
    Object? nextRankLevel = freezed,
    Object? compositeScore = null,
    Object? progressPercentage = null,
    Object? eligibilityBadge = null,
  }) {
    return _then(_$CareerSnapshotImpl(
      currentRankName: null == currentRankName
          ? _value.currentRankName
          : currentRankName // ignore: cast_nullable_to_non_nullable
              as String,
      currentRankLevel: null == currentRankLevel
          ? _value.currentRankLevel
          : currentRankLevel // ignore: cast_nullable_to_non_nullable
              as int,
      nextRankName: freezed == nextRankName
          ? _value.nextRankName
          : nextRankName // ignore: cast_nullable_to_non_nullable
              as String?,
      nextRankLevel: freezed == nextRankLevel
          ? _value.nextRankLevel
          : nextRankLevel // ignore: cast_nullable_to_non_nullable
              as int?,
      compositeScore: null == compositeScore
          ? _value.compositeScore
          : compositeScore // ignore: cast_nullable_to_non_nullable
              as double,
      progressPercentage: null == progressPercentage
          ? _value.progressPercentage
          : progressPercentage // ignore: cast_nullable_to_non_nullable
              as double,
      eligibilityBadge: null == eligibilityBadge
          ? _value.eligibilityBadge
          : eligibilityBadge // ignore: cast_nullable_to_non_nullable
              as CareerEligibilityBadge,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CareerSnapshotImpl implements _CareerSnapshot {
  const _$CareerSnapshotImpl(
      {this.currentRankName = '',
      this.currentRankLevel = 0,
      this.nextRankName,
      this.nextRankLevel,
      this.compositeScore = 0.0,
      this.progressPercentage = 0.0,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      this.eligibilityBadge = CareerEligibilityBadge.inProgress});

  factory _$CareerSnapshotImpl.fromJson(Map<String, dynamic> json) =>
      _$$CareerSnapshotImplFromJson(json);

  @override
  @JsonKey()
  final String currentRankName;
  @override
  @JsonKey()
  final int currentRankLevel;
  @override
  final String? nextRankName;
  @override
  final int? nextRankLevel;

  /// `0 – 100`
  @override
  @JsonKey()
  final double compositeScore;

  /// `0 – 100`
  @override
  @JsonKey()
  final double progressPercentage;
  @override
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  final CareerEligibilityBadge eligibilityBadge;

  @override
  String toString() {
    return 'CareerSnapshot(currentRankName: $currentRankName, currentRankLevel: $currentRankLevel, nextRankName: $nextRankName, nextRankLevel: $nextRankLevel, compositeScore: $compositeScore, progressPercentage: $progressPercentage, eligibilityBadge: $eligibilityBadge)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CareerSnapshotImpl &&
            (identical(other.currentRankName, currentRankName) ||
                other.currentRankName == currentRankName) &&
            (identical(other.currentRankLevel, currentRankLevel) ||
                other.currentRankLevel == currentRankLevel) &&
            (identical(other.nextRankName, nextRankName) ||
                other.nextRankName == nextRankName) &&
            (identical(other.nextRankLevel, nextRankLevel) ||
                other.nextRankLevel == nextRankLevel) &&
            (identical(other.compositeScore, compositeScore) ||
                other.compositeScore == compositeScore) &&
            (identical(other.progressPercentage, progressPercentage) ||
                other.progressPercentage == progressPercentage) &&
            (identical(other.eligibilityBadge, eligibilityBadge) ||
                other.eligibilityBadge == eligibilityBadge));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      currentRankName,
      currentRankLevel,
      nextRankName,
      nextRankLevel,
      compositeScore,
      progressPercentage,
      eligibilityBadge);

  /// Create a copy of CareerSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CareerSnapshotImplCopyWith<_$CareerSnapshotImpl> get copyWith =>
      __$$CareerSnapshotImplCopyWithImpl<_$CareerSnapshotImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CareerSnapshotImplToJson(
      this,
    );
  }
}

abstract class _CareerSnapshot implements CareerSnapshot {
  const factory _CareerSnapshot(
      {final String currentRankName,
      final int currentRankLevel,
      final String? nextRankName,
      final int? nextRankLevel,
      final double compositeScore,
      final double progressPercentage,
      @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
      final CareerEligibilityBadge eligibilityBadge}) = _$CareerSnapshotImpl;

  factory _CareerSnapshot.fromJson(Map<String, dynamic> json) =
      _$CareerSnapshotImpl.fromJson;

  @override
  String get currentRankName;
  @override
  int get currentRankLevel;
  @override
  String? get nextRankName;
  @override
  int? get nextRankLevel;

  /// `0 – 100`
  @override
  double get compositeScore;

  /// `0 – 100`
  @override
  double get progressPercentage;
  @override
  @JsonKey(unknownEnumValue: CareerEligibilityBadge.inProgress)
  CareerEligibilityBadge get eligibilityBadge;

  /// Create a copy of CareerSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CareerSnapshotImplCopyWith<_$CareerSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DashboardShareSummary _$DashboardShareSummaryFromJson(
    Map<String, dynamic> json) {
  return _DashboardShareSummary.fromJson(json);
}

/// @nodoc
mixin _$DashboardShareSummary {
  String? get shareAccountNumber => throw _privateConstructorUsedError;
  int get totalShares => throw _privateConstructorUsedError;
  double get totalShareCapital => throw _privateConstructorUsedError;
  int get pendingPurchasesCount => throw _privateConstructorUsedError;
  double get shareValue => throw _privateConstructorUsedError;

  /// Serializes this DashboardShareSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardShareSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardShareSummaryCopyWith<DashboardShareSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardShareSummaryCopyWith<$Res> {
  factory $DashboardShareSummaryCopyWith(DashboardShareSummary value,
          $Res Function(DashboardShareSummary) then) =
      _$DashboardShareSummaryCopyWithImpl<$Res, DashboardShareSummary>;
  @useResult
  $Res call(
      {String? shareAccountNumber,
      int totalShares,
      double totalShareCapital,
      int pendingPurchasesCount,
      double shareValue});
}

/// @nodoc
class _$DashboardShareSummaryCopyWithImpl<$Res,
        $Val extends DashboardShareSummary>
    implements $DashboardShareSummaryCopyWith<$Res> {
  _$DashboardShareSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardShareSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? shareAccountNumber = freezed,
    Object? totalShares = null,
    Object? totalShareCapital = null,
    Object? pendingPurchasesCount = null,
    Object? shareValue = null,
  }) {
    return _then(_value.copyWith(
      shareAccountNumber: freezed == shareAccountNumber
          ? _value.shareAccountNumber
          : shareAccountNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      totalShares: null == totalShares
          ? _value.totalShares
          : totalShares // ignore: cast_nullable_to_non_nullable
              as int,
      totalShareCapital: null == totalShareCapital
          ? _value.totalShareCapital
          : totalShareCapital // ignore: cast_nullable_to_non_nullable
              as double,
      pendingPurchasesCount: null == pendingPurchasesCount
          ? _value.pendingPurchasesCount
          : pendingPurchasesCount // ignore: cast_nullable_to_non_nullable
              as int,
      shareValue: null == shareValue
          ? _value.shareValue
          : shareValue // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DashboardShareSummaryImplCopyWith<$Res>
    implements $DashboardShareSummaryCopyWith<$Res> {
  factory _$$DashboardShareSummaryImplCopyWith(
          _$DashboardShareSummaryImpl value,
          $Res Function(_$DashboardShareSummaryImpl) then) =
      __$$DashboardShareSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? shareAccountNumber,
      int totalShares,
      double totalShareCapital,
      int pendingPurchasesCount,
      double shareValue});
}

/// @nodoc
class __$$DashboardShareSummaryImplCopyWithImpl<$Res>
    extends _$DashboardShareSummaryCopyWithImpl<$Res,
        _$DashboardShareSummaryImpl>
    implements _$$DashboardShareSummaryImplCopyWith<$Res> {
  __$$DashboardShareSummaryImplCopyWithImpl(_$DashboardShareSummaryImpl _value,
      $Res Function(_$DashboardShareSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of DashboardShareSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? shareAccountNumber = freezed,
    Object? totalShares = null,
    Object? totalShareCapital = null,
    Object? pendingPurchasesCount = null,
    Object? shareValue = null,
  }) {
    return _then(_$DashboardShareSummaryImpl(
      shareAccountNumber: freezed == shareAccountNumber
          ? _value.shareAccountNumber
          : shareAccountNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      totalShares: null == totalShares
          ? _value.totalShares
          : totalShares // ignore: cast_nullable_to_non_nullable
              as int,
      totalShareCapital: null == totalShareCapital
          ? _value.totalShareCapital
          : totalShareCapital // ignore: cast_nullable_to_non_nullable
              as double,
      pendingPurchasesCount: null == pendingPurchasesCount
          ? _value.pendingPurchasesCount
          : pendingPurchasesCount // ignore: cast_nullable_to_non_nullable
              as int,
      shareValue: null == shareValue
          ? _value.shareValue
          : shareValue // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardShareSummaryImpl implements _DashboardShareSummary {
  const _$DashboardShareSummaryImpl(
      {this.shareAccountNumber,
      this.totalShares = 0,
      this.totalShareCapital = 0.0,
      this.pendingPurchasesCount = 0,
      this.shareValue = 100.0});

  factory _$DashboardShareSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardShareSummaryImplFromJson(json);

  @override
  final String? shareAccountNumber;
  @override
  @JsonKey()
  final int totalShares;
  @override
  @JsonKey()
  final double totalShareCapital;
  @override
  @JsonKey()
  final int pendingPurchasesCount;
  @override
  @JsonKey()
  final double shareValue;

  @override
  String toString() {
    return 'DashboardShareSummary(shareAccountNumber: $shareAccountNumber, totalShares: $totalShares, totalShareCapital: $totalShareCapital, pendingPurchasesCount: $pendingPurchasesCount, shareValue: $shareValue)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardShareSummaryImpl &&
            (identical(other.shareAccountNumber, shareAccountNumber) ||
                other.shareAccountNumber == shareAccountNumber) &&
            (identical(other.totalShares, totalShares) ||
                other.totalShares == totalShares) &&
            (identical(other.totalShareCapital, totalShareCapital) ||
                other.totalShareCapital == totalShareCapital) &&
            (identical(other.pendingPurchasesCount, pendingPurchasesCount) ||
                other.pendingPurchasesCount == pendingPurchasesCount) &&
            (identical(other.shareValue, shareValue) ||
                other.shareValue == shareValue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, shareAccountNumber, totalShares,
      totalShareCapital, pendingPurchasesCount, shareValue);

  /// Create a copy of DashboardShareSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardShareSummaryImplCopyWith<_$DashboardShareSummaryImpl>
      get copyWith => __$$DashboardShareSummaryImplCopyWithImpl<
          _$DashboardShareSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardShareSummaryImplToJson(
      this,
    );
  }
}

abstract class _DashboardShareSummary implements DashboardShareSummary {
  const factory _DashboardShareSummary(
      {final String? shareAccountNumber,
      final int totalShares,
      final double totalShareCapital,
      final int pendingPurchasesCount,
      final double shareValue}) = _$DashboardShareSummaryImpl;

  factory _DashboardShareSummary.fromJson(Map<String, dynamic> json) =
      _$DashboardShareSummaryImpl.fromJson;

  @override
  String? get shareAccountNumber;
  @override
  int get totalShares;
  @override
  double get totalShareCapital;
  @override
  int get pendingPurchasesCount;
  @override
  double get shareValue;

  /// Create a copy of DashboardShareSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardShareSummaryImplCopyWith<_$DashboardShareSummaryImpl>
      get copyWith => throw _privateConstructorUsedError;
}

DashboardSummary _$DashboardSummaryFromJson(Map<String, dynamic> json) {
  return _DashboardSummary.fromJson(json);
}

/// @nodoc
mixin _$DashboardSummary {
  AgentUser get agentCard => throw _privateConstructorUsedError;
  DashboardKpis get kpis => throw _privateConstructorUsedError;
  CareerSnapshot get careerSnapshot => throw _privateConstructorUsedError;
  List<LeadModel> get pendingFollowUps => throw _privateConstructorUsedError;
  List<LeadModel> get recentLeads => throw _privateConstructorUsedError;
  List<CommissionModel> get recentCommissions =>
      throw _privateConstructorUsedError;
  DashboardShareSummary? get shareSummary => throw _privateConstructorUsedError;

  /// Serializes this DashboardSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardSummaryCopyWith<DashboardSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardSummaryCopyWith<$Res> {
  factory $DashboardSummaryCopyWith(
          DashboardSummary value, $Res Function(DashboardSummary) then) =
      _$DashboardSummaryCopyWithImpl<$Res, DashboardSummary>;
  @useResult
  $Res call(
      {AgentUser agentCard,
      DashboardKpis kpis,
      CareerSnapshot careerSnapshot,
      List<LeadModel> pendingFollowUps,
      List<LeadModel> recentLeads,
      List<CommissionModel> recentCommissions,
      DashboardShareSummary? shareSummary});

  $AgentUserCopyWith<$Res> get agentCard;
  $DashboardKpisCopyWith<$Res> get kpis;
  $CareerSnapshotCopyWith<$Res> get careerSnapshot;
  $DashboardShareSummaryCopyWith<$Res>? get shareSummary;
}

/// @nodoc
class _$DashboardSummaryCopyWithImpl<$Res, $Val extends DashboardSummary>
    implements $DashboardSummaryCopyWith<$Res> {
  _$DashboardSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? agentCard = null,
    Object? kpis = null,
    Object? careerSnapshot = null,
    Object? pendingFollowUps = null,
    Object? recentLeads = null,
    Object? recentCommissions = null,
    Object? shareSummary = freezed,
  }) {
    return _then(_value.copyWith(
      agentCard: null == agentCard
          ? _value.agentCard
          : agentCard // ignore: cast_nullable_to_non_nullable
              as AgentUser,
      kpis: null == kpis
          ? _value.kpis
          : kpis // ignore: cast_nullable_to_non_nullable
              as DashboardKpis,
      careerSnapshot: null == careerSnapshot
          ? _value.careerSnapshot
          : careerSnapshot // ignore: cast_nullable_to_non_nullable
              as CareerSnapshot,
      pendingFollowUps: null == pendingFollowUps
          ? _value.pendingFollowUps
          : pendingFollowUps // ignore: cast_nullable_to_non_nullable
              as List<LeadModel>,
      recentLeads: null == recentLeads
          ? _value.recentLeads
          : recentLeads // ignore: cast_nullable_to_non_nullable
              as List<LeadModel>,
      recentCommissions: null == recentCommissions
          ? _value.recentCommissions
          : recentCommissions // ignore: cast_nullable_to_non_nullable
              as List<CommissionModel>,
      shareSummary: freezed == shareSummary
          ? _value.shareSummary
          : shareSummary // ignore: cast_nullable_to_non_nullable
              as DashboardShareSummary?,
    ) as $Val);
  }

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentUserCopyWith<$Res> get agentCard {
    return $AgentUserCopyWith<$Res>(_value.agentCard, (value) {
      return _then(_value.copyWith(agentCard: value) as $Val);
    });
  }

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DashboardKpisCopyWith<$Res> get kpis {
    return $DashboardKpisCopyWith<$Res>(_value.kpis, (value) {
      return _then(_value.copyWith(kpis: value) as $Val);
    });
  }

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CareerSnapshotCopyWith<$Res> get careerSnapshot {
    return $CareerSnapshotCopyWith<$Res>(_value.careerSnapshot, (value) {
      return _then(_value.copyWith(careerSnapshot: value) as $Val);
    });
  }

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DashboardShareSummaryCopyWith<$Res>? get shareSummary {
    if (_value.shareSummary == null) {
      return null;
    }

    return $DashboardShareSummaryCopyWith<$Res>(_value.shareSummary!, (value) {
      return _then(_value.copyWith(shareSummary: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DashboardSummaryImplCopyWith<$Res>
    implements $DashboardSummaryCopyWith<$Res> {
  factory _$$DashboardSummaryImplCopyWith(_$DashboardSummaryImpl value,
          $Res Function(_$DashboardSummaryImpl) then) =
      __$$DashboardSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {AgentUser agentCard,
      DashboardKpis kpis,
      CareerSnapshot careerSnapshot,
      List<LeadModel> pendingFollowUps,
      List<LeadModel> recentLeads,
      List<CommissionModel> recentCommissions,
      DashboardShareSummary? shareSummary});

  @override
  $AgentUserCopyWith<$Res> get agentCard;
  @override
  $DashboardKpisCopyWith<$Res> get kpis;
  @override
  $CareerSnapshotCopyWith<$Res> get careerSnapshot;
  @override
  $DashboardShareSummaryCopyWith<$Res>? get shareSummary;
}

/// @nodoc
class __$$DashboardSummaryImplCopyWithImpl<$Res>
    extends _$DashboardSummaryCopyWithImpl<$Res, _$DashboardSummaryImpl>
    implements _$$DashboardSummaryImplCopyWith<$Res> {
  __$$DashboardSummaryImplCopyWithImpl(_$DashboardSummaryImpl _value,
      $Res Function(_$DashboardSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? agentCard = null,
    Object? kpis = null,
    Object? careerSnapshot = null,
    Object? pendingFollowUps = null,
    Object? recentLeads = null,
    Object? recentCommissions = null,
    Object? shareSummary = freezed,
  }) {
    return _then(_$DashboardSummaryImpl(
      agentCard: null == agentCard
          ? _value.agentCard
          : agentCard // ignore: cast_nullable_to_non_nullable
              as AgentUser,
      kpis: null == kpis
          ? _value.kpis
          : kpis // ignore: cast_nullable_to_non_nullable
              as DashboardKpis,
      careerSnapshot: null == careerSnapshot
          ? _value.careerSnapshot
          : careerSnapshot // ignore: cast_nullable_to_non_nullable
              as CareerSnapshot,
      pendingFollowUps: null == pendingFollowUps
          ? _value._pendingFollowUps
          : pendingFollowUps // ignore: cast_nullable_to_non_nullable
              as List<LeadModel>,
      recentLeads: null == recentLeads
          ? _value._recentLeads
          : recentLeads // ignore: cast_nullable_to_non_nullable
              as List<LeadModel>,
      recentCommissions: null == recentCommissions
          ? _value._recentCommissions
          : recentCommissions // ignore: cast_nullable_to_non_nullable
              as List<CommissionModel>,
      shareSummary: freezed == shareSummary
          ? _value.shareSummary
          : shareSummary // ignore: cast_nullable_to_non_nullable
              as DashboardShareSummary?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardSummaryImpl implements _DashboardSummary {
  const _$DashboardSummaryImpl(
      {required this.agentCard,
      required this.kpis,
      required this.careerSnapshot,
      final List<LeadModel> pendingFollowUps = const <LeadModel>[],
      final List<LeadModel> recentLeads = const <LeadModel>[],
      final List<CommissionModel> recentCommissions = const <CommissionModel>[],
      this.shareSummary})
      : _pendingFollowUps = pendingFollowUps,
        _recentLeads = recentLeads,
        _recentCommissions = recentCommissions;

  factory _$DashboardSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardSummaryImplFromJson(json);

  @override
  final AgentUser agentCard;
  @override
  final DashboardKpis kpis;
  @override
  final CareerSnapshot careerSnapshot;
  final List<LeadModel> _pendingFollowUps;
  @override
  @JsonKey()
  List<LeadModel> get pendingFollowUps {
    if (_pendingFollowUps is EqualUnmodifiableListView)
      return _pendingFollowUps;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_pendingFollowUps);
  }

  final List<LeadModel> _recentLeads;
  @override
  @JsonKey()
  List<LeadModel> get recentLeads {
    if (_recentLeads is EqualUnmodifiableListView) return _recentLeads;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentLeads);
  }

  final List<CommissionModel> _recentCommissions;
  @override
  @JsonKey()
  List<CommissionModel> get recentCommissions {
    if (_recentCommissions is EqualUnmodifiableListView)
      return _recentCommissions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentCommissions);
  }

  @override
  final DashboardShareSummary? shareSummary;

  @override
  String toString() {
    return 'DashboardSummary(agentCard: $agentCard, kpis: $kpis, careerSnapshot: $careerSnapshot, pendingFollowUps: $pendingFollowUps, recentLeads: $recentLeads, recentCommissions: $recentCommissions, shareSummary: $shareSummary)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardSummaryImpl &&
            (identical(other.agentCard, agentCard) ||
                other.agentCard == agentCard) &&
            (identical(other.kpis, kpis) || other.kpis == kpis) &&
            (identical(other.careerSnapshot, careerSnapshot) ||
                other.careerSnapshot == careerSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._pendingFollowUps, _pendingFollowUps) &&
            const DeepCollectionEquality()
                .equals(other._recentLeads, _recentLeads) &&
            const DeepCollectionEquality()
                .equals(other._recentCommissions, _recentCommissions) &&
            (identical(other.shareSummary, shareSummary) ||
                other.shareSummary == shareSummary));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      agentCard,
      kpis,
      careerSnapshot,
      const DeepCollectionEquality().hash(_pendingFollowUps),
      const DeepCollectionEquality().hash(_recentLeads),
      const DeepCollectionEquality().hash(_recentCommissions),
      shareSummary);

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardSummaryImplCopyWith<_$DashboardSummaryImpl> get copyWith =>
      __$$DashboardSummaryImplCopyWithImpl<_$DashboardSummaryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardSummaryImplToJson(
      this,
    );
  }
}

abstract class _DashboardSummary implements DashboardSummary {
  const factory _DashboardSummary(
      {required final AgentUser agentCard,
      required final DashboardKpis kpis,
      required final CareerSnapshot careerSnapshot,
      final List<LeadModel> pendingFollowUps,
      final List<LeadModel> recentLeads,
      final List<CommissionModel> recentCommissions,
      final DashboardShareSummary? shareSummary}) = _$DashboardSummaryImpl;

  factory _DashboardSummary.fromJson(Map<String, dynamic> json) =
      _$DashboardSummaryImpl.fromJson;

  @override
  AgentUser get agentCard;
  @override
  DashboardKpis get kpis;
  @override
  CareerSnapshot get careerSnapshot;
  @override
  List<LeadModel> get pendingFollowUps;
  @override
  List<LeadModel> get recentLeads;
  @override
  List<CommissionModel> get recentCommissions;
  @override
  DashboardShareSummary? get shareSummary;

  /// Create a copy of DashboardSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardSummaryImplCopyWith<_$DashboardSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
