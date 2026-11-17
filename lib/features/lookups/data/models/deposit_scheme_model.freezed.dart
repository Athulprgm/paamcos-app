// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deposit_scheme_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DepositSchemeSummary _$DepositSchemeSummaryFromJson(Map<String, dynamic> json) {
  return _DepositSchemeSummary.fromJson(json);
}

/// @nodoc
mixin _$DepositSchemeSummary {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get code => throw _privateConstructorUsedError;

  /// Raw scheme type as persisted by the backend.
  String get type => throw _privateConstructorUsedError;

  /// Compact type label (`RD`, `FD`, `SAVINGS`).
  String? get schemeType => throw _privateConstructorUsedError;
  double? get minAmount => throw _privateConstructorUsedError;
  double? get maxAmount => throw _privateConstructorUsedError;
  double? get ratePercentage => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;

  /// Serializes this DepositSchemeSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DepositSchemeSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DepositSchemeSummaryCopyWith<DepositSchemeSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DepositSchemeSummaryCopyWith<$Res> {
  factory $DepositSchemeSummaryCopyWith(DepositSchemeSummary value,
          $Res Function(DepositSchemeSummary) then) =
      _$DepositSchemeSummaryCopyWithImpl<$Res, DepositSchemeSummary>;
  @useResult
  $Res call(
      {int id,
      String name,
      String? code,
      String type,
      String? schemeType,
      double? minAmount,
      double? maxAmount,
      double? ratePercentage,
      String? description});
}

/// @nodoc
class _$DepositSchemeSummaryCopyWithImpl<$Res,
        $Val extends DepositSchemeSummary>
    implements $DepositSchemeSummaryCopyWith<$Res> {
  _$DepositSchemeSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DepositSchemeSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = freezed,
    Object? type = null,
    Object? schemeType = freezed,
    Object? minAmount = freezed,
    Object? maxAmount = freezed,
    Object? ratePercentage = freezed,
    Object? description = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: freezed == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String?,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      schemeType: freezed == schemeType
          ? _value.schemeType
          : schemeType // ignore: cast_nullable_to_non_nullable
              as String?,
      minAmount: freezed == minAmount
          ? _value.minAmount
          : minAmount // ignore: cast_nullable_to_non_nullable
              as double?,
      maxAmount: freezed == maxAmount
          ? _value.maxAmount
          : maxAmount // ignore: cast_nullable_to_non_nullable
              as double?,
      ratePercentage: freezed == ratePercentage
          ? _value.ratePercentage
          : ratePercentage // ignore: cast_nullable_to_non_nullable
              as double?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DepositSchemeSummaryImplCopyWith<$Res>
    implements $DepositSchemeSummaryCopyWith<$Res> {
  factory _$$DepositSchemeSummaryImplCopyWith(_$DepositSchemeSummaryImpl value,
          $Res Function(_$DepositSchemeSummaryImpl) then) =
      __$$DepositSchemeSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String? code,
      String type,
      String? schemeType,
      double? minAmount,
      double? maxAmount,
      double? ratePercentage,
      String? description});
}

/// @nodoc
class __$$DepositSchemeSummaryImplCopyWithImpl<$Res>
    extends _$DepositSchemeSummaryCopyWithImpl<$Res, _$DepositSchemeSummaryImpl>
    implements _$$DepositSchemeSummaryImplCopyWith<$Res> {
  __$$DepositSchemeSummaryImplCopyWithImpl(_$DepositSchemeSummaryImpl _value,
      $Res Function(_$DepositSchemeSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of DepositSchemeSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = freezed,
    Object? type = null,
    Object? schemeType = freezed,
    Object? minAmount = freezed,
    Object? maxAmount = freezed,
    Object? ratePercentage = freezed,
    Object? description = freezed,
  }) {
    return _then(_$DepositSchemeSummaryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: freezed == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String?,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      schemeType: freezed == schemeType
          ? _value.schemeType
          : schemeType // ignore: cast_nullable_to_non_nullable
              as String?,
      minAmount: freezed == minAmount
          ? _value.minAmount
          : minAmount // ignore: cast_nullable_to_non_nullable
              as double?,
      maxAmount: freezed == maxAmount
          ? _value.maxAmount
          : maxAmount // ignore: cast_nullable_to_non_nullable
              as double?,
      ratePercentage: freezed == ratePercentage
          ? _value.ratePercentage
          : ratePercentage // ignore: cast_nullable_to_non_nullable
              as double?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DepositSchemeSummaryImpl extends _DepositSchemeSummary {
  const _$DepositSchemeSummaryImpl(
      {required this.id,
      required this.name,
      this.code,
      this.type = 'RD',
      this.schemeType,
      this.minAmount,
      this.maxAmount,
      this.ratePercentage,
      this.description})
      : super._();

  factory _$DepositSchemeSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$DepositSchemeSummaryImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String? code;

  /// Raw scheme type as persisted by the backend.
  @override
  @JsonKey()
  final String type;

  /// Compact type label (`RD`, `FD`, `SAVINGS`).
  @override
  final String? schemeType;
  @override
  final double? minAmount;
  @override
  final double? maxAmount;
  @override
  final double? ratePercentage;
  @override
  final String? description;

  @override
  String toString() {
    return 'DepositSchemeSummary(id: $id, name: $name, code: $code, type: $type, schemeType: $schemeType, minAmount: $minAmount, maxAmount: $maxAmount, ratePercentage: $ratePercentage, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DepositSchemeSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.schemeType, schemeType) ||
                other.schemeType == schemeType) &&
            (identical(other.minAmount, minAmount) ||
                other.minAmount == minAmount) &&
            (identical(other.maxAmount, maxAmount) ||
                other.maxAmount == maxAmount) &&
            (identical(other.ratePercentage, ratePercentage) ||
                other.ratePercentage == ratePercentage) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, code, type, schemeType,
      minAmount, maxAmount, ratePercentage, description);

  /// Create a copy of DepositSchemeSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DepositSchemeSummaryImplCopyWith<_$DepositSchemeSummaryImpl>
      get copyWith =>
          __$$DepositSchemeSummaryImplCopyWithImpl<_$DepositSchemeSummaryImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DepositSchemeSummaryImplToJson(
      this,
    );
  }
}

abstract class _DepositSchemeSummary extends DepositSchemeSummary {
  const factory _DepositSchemeSummary(
      {required final int id,
      required final String name,
      final String? code,
      final String type,
      final String? schemeType,
      final double? minAmount,
      final double? maxAmount,
      final double? ratePercentage,
      final String? description}) = _$DepositSchemeSummaryImpl;
  const _DepositSchemeSummary._() : super._();

  factory _DepositSchemeSummary.fromJson(Map<String, dynamic> json) =
      _$DepositSchemeSummaryImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String? get code;

  /// Raw scheme type as persisted by the backend.
  @override
  String get type;

  /// Compact type label (`RD`, `FD`, `SAVINGS`).
  @override
  String? get schemeType;
  @override
  double? get minAmount;
  @override
  double? get maxAmount;
  @override
  double? get ratePercentage;
  @override
  String? get description;

  /// Create a copy of DepositSchemeSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DepositSchemeSummaryImplCopyWith<_$DepositSchemeSummaryImpl>
      get copyWith => throw _privateConstructorUsedError;
}
