// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promotion_history_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CareerHistoryItem _$CareerHistoryItemFromJson(Map<String, dynamic> json) {
  return _CareerHistoryItem.fromJson(json);
}

/// @nodoc
mixin _$CareerHistoryItem {
  int? get id => throw _privateConstructorUsedError;

  /// `YYYY-MM`
  String get period => throw _privateConstructorUsedError;
  int? get rankId => throw _privateConstructorUsedError;
  String get rankName => throw _privateConstructorUsedError;
  int get rankLevel => throw _privateConstructorUsedError;
  DateTime? get changedAt => throw _privateConstructorUsedError;
  String? get remarks => throw _privateConstructorUsedError;

  /// `JOINING` | `PROMOTION` | ...
  String? get type => throw _privateConstructorUsedError;

  /// Serializes this CareerHistoryItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CareerHistoryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CareerHistoryItemCopyWith<CareerHistoryItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CareerHistoryItemCopyWith<$Res> {
  factory $CareerHistoryItemCopyWith(
          CareerHistoryItem value, $Res Function(CareerHistoryItem) then) =
      _$CareerHistoryItemCopyWithImpl<$Res, CareerHistoryItem>;
  @useResult
  $Res call(
      {int? id,
      String period,
      int? rankId,
      String rankName,
      int rankLevel,
      DateTime? changedAt,
      String? remarks,
      String? type});
}

/// @nodoc
class _$CareerHistoryItemCopyWithImpl<$Res, $Val extends CareerHistoryItem>
    implements $CareerHistoryItemCopyWith<$Res> {
  _$CareerHistoryItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CareerHistoryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? period = null,
    Object? rankId = freezed,
    Object? rankName = null,
    Object? rankLevel = null,
    Object? changedAt = freezed,
    Object? remarks = freezed,
    Object? type = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      rankId: freezed == rankId
          ? _value.rankId
          : rankId // ignore: cast_nullable_to_non_nullable
              as int?,
      rankName: null == rankName
          ? _value.rankName
          : rankName // ignore: cast_nullable_to_non_nullable
              as String,
      rankLevel: null == rankLevel
          ? _value.rankLevel
          : rankLevel // ignore: cast_nullable_to_non_nullable
              as int,
      changedAt: freezed == changedAt
          ? _value.changedAt
          : changedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      remarks: freezed == remarks
          ? _value.remarks
          : remarks // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CareerHistoryItemImplCopyWith<$Res>
    implements $CareerHistoryItemCopyWith<$Res> {
  factory _$$CareerHistoryItemImplCopyWith(_$CareerHistoryItemImpl value,
          $Res Function(_$CareerHistoryItemImpl) then) =
      __$$CareerHistoryItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? id,
      String period,
      int? rankId,
      String rankName,
      int rankLevel,
      DateTime? changedAt,
      String? remarks,
      String? type});
}

/// @nodoc
class __$$CareerHistoryItemImplCopyWithImpl<$Res>
    extends _$CareerHistoryItemCopyWithImpl<$Res, _$CareerHistoryItemImpl>
    implements _$$CareerHistoryItemImplCopyWith<$Res> {
  __$$CareerHistoryItemImplCopyWithImpl(_$CareerHistoryItemImpl _value,
      $Res Function(_$CareerHistoryItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of CareerHistoryItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? period = null,
    Object? rankId = freezed,
    Object? rankName = null,
    Object? rankLevel = null,
    Object? changedAt = freezed,
    Object? remarks = freezed,
    Object? type = freezed,
  }) {
    return _then(_$CareerHistoryItemImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      rankId: freezed == rankId
          ? _value.rankId
          : rankId // ignore: cast_nullable_to_non_nullable
              as int?,
      rankName: null == rankName
          ? _value.rankName
          : rankName // ignore: cast_nullable_to_non_nullable
              as String,
      rankLevel: null == rankLevel
          ? _value.rankLevel
          : rankLevel // ignore: cast_nullable_to_non_nullable
              as int,
      changedAt: freezed == changedAt
          ? _value.changedAt
          : changedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      remarks: freezed == remarks
          ? _value.remarks
          : remarks // ignore: cast_nullable_to_non_nullable
              as String?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CareerHistoryItemImpl implements _CareerHistoryItem {
  const _$CareerHistoryItemImpl(
      {this.id,
      this.period = '',
      this.rankId,
      this.rankName = '',
      this.rankLevel = 0,
      this.changedAt,
      this.remarks,
      this.type});

  factory _$CareerHistoryItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$CareerHistoryItemImplFromJson(json);

  @override
  final int? id;

  /// `YYYY-MM`
  @override
  @JsonKey()
  final String period;
  @override
  final int? rankId;
  @override
  @JsonKey()
  final String rankName;
  @override
  @JsonKey()
  final int rankLevel;
  @override
  final DateTime? changedAt;
  @override
  final String? remarks;

  /// `JOINING` | `PROMOTION` | ...
  @override
  final String? type;

  @override
  String toString() {
    return 'CareerHistoryItem(id: $id, period: $period, rankId: $rankId, rankName: $rankName, rankLevel: $rankLevel, changedAt: $changedAt, remarks: $remarks, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CareerHistoryItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.rankId, rankId) || other.rankId == rankId) &&
            (identical(other.rankName, rankName) ||
                other.rankName == rankName) &&
            (identical(other.rankLevel, rankLevel) ||
                other.rankLevel == rankLevel) &&
            (identical(other.changedAt, changedAt) ||
                other.changedAt == changedAt) &&
            (identical(other.remarks, remarks) || other.remarks == remarks) &&
            (identical(other.type, type) || other.type == type));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, period, rankId, rankName,
      rankLevel, changedAt, remarks, type);

  /// Create a copy of CareerHistoryItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CareerHistoryItemImplCopyWith<_$CareerHistoryItemImpl> get copyWith =>
      __$$CareerHistoryItemImplCopyWithImpl<_$CareerHistoryItemImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CareerHistoryItemImplToJson(
      this,
    );
  }
}

abstract class _CareerHistoryItem implements CareerHistoryItem {
  const factory _CareerHistoryItem(
      {final int? id,
      final String period,
      final int? rankId,
      final String rankName,
      final int rankLevel,
      final DateTime? changedAt,
      final String? remarks,
      final String? type}) = _$CareerHistoryItemImpl;

  factory _CareerHistoryItem.fromJson(Map<String, dynamic> json) =
      _$CareerHistoryItemImpl.fromJson;

  @override
  int? get id;

  /// `YYYY-MM`
  @override
  String get period;
  @override
  int? get rankId;
  @override
  String get rankName;
  @override
  int get rankLevel;
  @override
  DateTime? get changedAt;
  @override
  String? get remarks;

  /// `JOINING` | `PROMOTION` | ...
  @override
  String? get type;

  /// Create a copy of CareerHistoryItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CareerHistoryItemImplCopyWith<_$CareerHistoryItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PromotionRequestItem _$PromotionRequestItemFromJson(Map<String, dynamic> json) {
  return _PromotionRequestItem.fromJson(json);
}

/// @nodoc
mixin _$PromotionRequestItem {
  int get id => throw _privateConstructorUsedError;

  /// `YYYY-MM`
  String get period => throw _privateConstructorUsedError;
  int? get requestedRankId => throw _privateConstructorUsedError;
  String? get requestedRankName => throw _privateConstructorUsedError;
  int? get requestedRankLevel => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
  PromotionRequestStatus get status => throw _privateConstructorUsedError;
  String? get remarks => throw _privateConstructorUsedError;
  String? get reviewRemarks => throw _privateConstructorUsedError;
  DateTime? get reviewedAt => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this PromotionRequestItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PromotionRequestItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PromotionRequestItemCopyWith<PromotionRequestItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PromotionRequestItemCopyWith<$Res> {
  factory $PromotionRequestItemCopyWith(PromotionRequestItem value,
          $Res Function(PromotionRequestItem) then) =
      _$PromotionRequestItemCopyWithImpl<$Res, PromotionRequestItem>;
  @useResult
  $Res call(
      {int id,
      String period,
      int? requestedRankId,
      String? requestedRankName,
      int? requestedRankLevel,
      @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
      PromotionRequestStatus status,
      String? remarks,
      String? reviewRemarks,
      DateTime? reviewedAt,
      DateTime? createdAt});
}

/// @nodoc
class _$PromotionRequestItemCopyWithImpl<$Res,
        $Val extends PromotionRequestItem>
    implements $PromotionRequestItemCopyWith<$Res> {
  _$PromotionRequestItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PromotionRequestItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? period = null,
    Object? requestedRankId = freezed,
    Object? requestedRankName = freezed,
    Object? requestedRankLevel = freezed,
    Object? status = null,
    Object? remarks = freezed,
    Object? reviewRemarks = freezed,
    Object? reviewedAt = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      requestedRankId: freezed == requestedRankId
          ? _value.requestedRankId
          : requestedRankId // ignore: cast_nullable_to_non_nullable
              as int?,
      requestedRankName: freezed == requestedRankName
          ? _value.requestedRankName
          : requestedRankName // ignore: cast_nullable_to_non_nullable
              as String?,
      requestedRankLevel: freezed == requestedRankLevel
          ? _value.requestedRankLevel
          : requestedRankLevel // ignore: cast_nullable_to_non_nullable
              as int?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as PromotionRequestStatus,
      remarks: freezed == remarks
          ? _value.remarks
          : remarks // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewRemarks: freezed == reviewRemarks
          ? _value.reviewRemarks
          : reviewRemarks // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewedAt: freezed == reviewedAt
          ? _value.reviewedAt
          : reviewedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PromotionRequestItemImplCopyWith<$Res>
    implements $PromotionRequestItemCopyWith<$Res> {
  factory _$$PromotionRequestItemImplCopyWith(_$PromotionRequestItemImpl value,
          $Res Function(_$PromotionRequestItemImpl) then) =
      __$$PromotionRequestItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String period,
      int? requestedRankId,
      String? requestedRankName,
      int? requestedRankLevel,
      @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
      PromotionRequestStatus status,
      String? remarks,
      String? reviewRemarks,
      DateTime? reviewedAt,
      DateTime? createdAt});
}

/// @nodoc
class __$$PromotionRequestItemImplCopyWithImpl<$Res>
    extends _$PromotionRequestItemCopyWithImpl<$Res, _$PromotionRequestItemImpl>
    implements _$$PromotionRequestItemImplCopyWith<$Res> {
  __$$PromotionRequestItemImplCopyWithImpl(_$PromotionRequestItemImpl _value,
      $Res Function(_$PromotionRequestItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of PromotionRequestItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? period = null,
    Object? requestedRankId = freezed,
    Object? requestedRankName = freezed,
    Object? requestedRankLevel = freezed,
    Object? status = null,
    Object? remarks = freezed,
    Object? reviewRemarks = freezed,
    Object? reviewedAt = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_$PromotionRequestItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      requestedRankId: freezed == requestedRankId
          ? _value.requestedRankId
          : requestedRankId // ignore: cast_nullable_to_non_nullable
              as int?,
      requestedRankName: freezed == requestedRankName
          ? _value.requestedRankName
          : requestedRankName // ignore: cast_nullable_to_non_nullable
              as String?,
      requestedRankLevel: freezed == requestedRankLevel
          ? _value.requestedRankLevel
          : requestedRankLevel // ignore: cast_nullable_to_non_nullable
              as int?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as PromotionRequestStatus,
      remarks: freezed == remarks
          ? _value.remarks
          : remarks // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewRemarks: freezed == reviewRemarks
          ? _value.reviewRemarks
          : reviewRemarks // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewedAt: freezed == reviewedAt
          ? _value.reviewedAt
          : reviewedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PromotionRequestItemImpl extends _PromotionRequestItem {
  const _$PromotionRequestItemImpl(
      {required this.id,
      this.period = '',
      this.requestedRankId,
      this.requestedRankName,
      this.requestedRankLevel,
      @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
      this.status = PromotionRequestStatus.pendingReview,
      this.remarks,
      this.reviewRemarks,
      this.reviewedAt,
      this.createdAt})
      : super._();

  factory _$PromotionRequestItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$PromotionRequestItemImplFromJson(json);

  @override
  final int id;

  /// `YYYY-MM`
  @override
  @JsonKey()
  final String period;
  @override
  final int? requestedRankId;
  @override
  final String? requestedRankName;
  @override
  final int? requestedRankLevel;
  @override
  @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
  final PromotionRequestStatus status;
  @override
  final String? remarks;
  @override
  final String? reviewRemarks;
  @override
  final DateTime? reviewedAt;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'PromotionRequestItem(id: $id, period: $period, requestedRankId: $requestedRankId, requestedRankName: $requestedRankName, requestedRankLevel: $requestedRankLevel, status: $status, remarks: $remarks, reviewRemarks: $reviewRemarks, reviewedAt: $reviewedAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PromotionRequestItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.requestedRankId, requestedRankId) ||
                other.requestedRankId == requestedRankId) &&
            (identical(other.requestedRankName, requestedRankName) ||
                other.requestedRankName == requestedRankName) &&
            (identical(other.requestedRankLevel, requestedRankLevel) ||
                other.requestedRankLevel == requestedRankLevel) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.remarks, remarks) || other.remarks == remarks) &&
            (identical(other.reviewRemarks, reviewRemarks) ||
                other.reviewRemarks == reviewRemarks) &&
            (identical(other.reviewedAt, reviewedAt) ||
                other.reviewedAt == reviewedAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      period,
      requestedRankId,
      requestedRankName,
      requestedRankLevel,
      status,
      remarks,
      reviewRemarks,
      reviewedAt,
      createdAt);

  /// Create a copy of PromotionRequestItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PromotionRequestItemImplCopyWith<_$PromotionRequestItemImpl>
      get copyWith =>
          __$$PromotionRequestItemImplCopyWithImpl<_$PromotionRequestItemImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PromotionRequestItemImplToJson(
      this,
    );
  }
}

abstract class _PromotionRequestItem extends PromotionRequestItem {
  const factory _PromotionRequestItem(
      {required final int id,
      final String period,
      final int? requestedRankId,
      final String? requestedRankName,
      final int? requestedRankLevel,
      @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
      final PromotionRequestStatus status,
      final String? remarks,
      final String? reviewRemarks,
      final DateTime? reviewedAt,
      final DateTime? createdAt}) = _$PromotionRequestItemImpl;
  const _PromotionRequestItem._() : super._();

  factory _PromotionRequestItem.fromJson(Map<String, dynamic> json) =
      _$PromotionRequestItemImpl.fromJson;

  @override
  int get id;

  /// `YYYY-MM`
  @override
  String get period;
  @override
  int? get requestedRankId;
  @override
  String? get requestedRankName;
  @override
  int? get requestedRankLevel;
  @override
  @JsonKey(unknownEnumValue: PromotionRequestStatus.pendingReview)
  PromotionRequestStatus get status;
  @override
  String? get remarks;
  @override
  String? get reviewRemarks;
  @override
  DateTime? get reviewedAt;
  @override
  DateTime? get createdAt;

  /// Create a copy of PromotionRequestItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PromotionRequestItemImplCopyWith<_$PromotionRequestItemImpl>
      get copyWith => throw _privateConstructorUsedError;
}

PromotionHistory _$PromotionHistoryFromJson(Map<String, dynamic> json) {
  return _PromotionHistory.fromJson(json);
}

/// @nodoc
mixin _$PromotionHistory {
  List<CareerHistoryItem> get careerHistory =>
      throw _privateConstructorUsedError;
  List<PromotionRequestItem> get promotionRequests =>
      throw _privateConstructorUsedError;

  /// Serializes this PromotionHistory to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PromotionHistory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PromotionHistoryCopyWith<PromotionHistory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PromotionHistoryCopyWith<$Res> {
  factory $PromotionHistoryCopyWith(
          PromotionHistory value, $Res Function(PromotionHistory) then) =
      _$PromotionHistoryCopyWithImpl<$Res, PromotionHistory>;
  @useResult
  $Res call(
      {List<CareerHistoryItem> careerHistory,
      List<PromotionRequestItem> promotionRequests});
}

/// @nodoc
class _$PromotionHistoryCopyWithImpl<$Res, $Val extends PromotionHistory>
    implements $PromotionHistoryCopyWith<$Res> {
  _$PromotionHistoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PromotionHistory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? careerHistory = null,
    Object? promotionRequests = null,
  }) {
    return _then(_value.copyWith(
      careerHistory: null == careerHistory
          ? _value.careerHistory
          : careerHistory // ignore: cast_nullable_to_non_nullable
              as List<CareerHistoryItem>,
      promotionRequests: null == promotionRequests
          ? _value.promotionRequests
          : promotionRequests // ignore: cast_nullable_to_non_nullable
              as List<PromotionRequestItem>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PromotionHistoryImplCopyWith<$Res>
    implements $PromotionHistoryCopyWith<$Res> {
  factory _$$PromotionHistoryImplCopyWith(_$PromotionHistoryImpl value,
          $Res Function(_$PromotionHistoryImpl) then) =
      __$$PromotionHistoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<CareerHistoryItem> careerHistory,
      List<PromotionRequestItem> promotionRequests});
}

/// @nodoc
class __$$PromotionHistoryImplCopyWithImpl<$Res>
    extends _$PromotionHistoryCopyWithImpl<$Res, _$PromotionHistoryImpl>
    implements _$$PromotionHistoryImplCopyWith<$Res> {
  __$$PromotionHistoryImplCopyWithImpl(_$PromotionHistoryImpl _value,
      $Res Function(_$PromotionHistoryImpl) _then)
      : super(_value, _then);

  /// Create a copy of PromotionHistory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? careerHistory = null,
    Object? promotionRequests = null,
  }) {
    return _then(_$PromotionHistoryImpl(
      careerHistory: null == careerHistory
          ? _value._careerHistory
          : careerHistory // ignore: cast_nullable_to_non_nullable
              as List<CareerHistoryItem>,
      promotionRequests: null == promotionRequests
          ? _value._promotionRequests
          : promotionRequests // ignore: cast_nullable_to_non_nullable
              as List<PromotionRequestItem>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PromotionHistoryImpl implements _PromotionHistory {
  const _$PromotionHistoryImpl(
      {final List<CareerHistoryItem> careerHistory =
          const <CareerHistoryItem>[],
      final List<PromotionRequestItem> promotionRequests =
          const <PromotionRequestItem>[]})
      : _careerHistory = careerHistory,
        _promotionRequests = promotionRequests;

  factory _$PromotionHistoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$PromotionHistoryImplFromJson(json);

  final List<CareerHistoryItem> _careerHistory;
  @override
  @JsonKey()
  List<CareerHistoryItem> get careerHistory {
    if (_careerHistory is EqualUnmodifiableListView) return _careerHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_careerHistory);
  }

  final List<PromotionRequestItem> _promotionRequests;
  @override
  @JsonKey()
  List<PromotionRequestItem> get promotionRequests {
    if (_promotionRequests is EqualUnmodifiableListView)
      return _promotionRequests;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_promotionRequests);
  }

  @override
  String toString() {
    return 'PromotionHistory(careerHistory: $careerHistory, promotionRequests: $promotionRequests)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PromotionHistoryImpl &&
            const DeepCollectionEquality()
                .equals(other._careerHistory, _careerHistory) &&
            const DeepCollectionEquality()
                .equals(other._promotionRequests, _promotionRequests));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_careerHistory),
      const DeepCollectionEquality().hash(_promotionRequests));

  /// Create a copy of PromotionHistory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PromotionHistoryImplCopyWith<_$PromotionHistoryImpl> get copyWith =>
      __$$PromotionHistoryImplCopyWithImpl<_$PromotionHistoryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PromotionHistoryImplToJson(
      this,
    );
  }
}

abstract class _PromotionHistory implements PromotionHistory {
  const factory _PromotionHistory(
          {final List<CareerHistoryItem> careerHistory,
          final List<PromotionRequestItem> promotionRequests}) =
      _$PromotionHistoryImpl;

  factory _PromotionHistory.fromJson(Map<String, dynamic> json) =
      _$PromotionHistoryImpl.fromJson;

  @override
  List<CareerHistoryItem> get careerHistory;
  @override
  List<PromotionRequestItem> get promotionRequests;

  /// Create a copy of PromotionHistory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PromotionHistoryImplCopyWith<_$PromotionHistoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
