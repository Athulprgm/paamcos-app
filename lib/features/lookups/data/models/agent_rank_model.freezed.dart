// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_rank_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AgentRankSummary _$AgentRankSummaryFromJson(Map<String, dynamic> json) {
  return _AgentRankSummary.fromJson(json);
}

/// @nodoc
mixin _$AgentRankSummary {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;
  int get level => throw _privateConstructorUsedError;
  double get targetAmount => throw _privateConstructorUsedError;

  /// Serializes this AgentRankSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AgentRankSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AgentRankSummaryCopyWith<AgentRankSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgentRankSummaryCopyWith<$Res> {
  factory $AgentRankSummaryCopyWith(
          AgentRankSummary value, $Res Function(AgentRankSummary) then) =
      _$AgentRankSummaryCopyWithImpl<$Res, AgentRankSummary>;
  @useResult
  $Res call({int id, String name, String code, int level, double targetAmount});
}

/// @nodoc
class _$AgentRankSummaryCopyWithImpl<$Res, $Val extends AgentRankSummary>
    implements $AgentRankSummaryCopyWith<$Res> {
  _$AgentRankSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AgentRankSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = null,
    Object? level = null,
    Object? targetAmount = null,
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
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as int,
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AgentRankSummaryImplCopyWith<$Res>
    implements $AgentRankSummaryCopyWith<$Res> {
  factory _$$AgentRankSummaryImplCopyWith(_$AgentRankSummaryImpl value,
          $Res Function(_$AgentRankSummaryImpl) then) =
      __$$AgentRankSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int id, String name, String code, int level, double targetAmount});
}

/// @nodoc
class __$$AgentRankSummaryImplCopyWithImpl<$Res>
    extends _$AgentRankSummaryCopyWithImpl<$Res, _$AgentRankSummaryImpl>
    implements _$$AgentRankSummaryImplCopyWith<$Res> {
  __$$AgentRankSummaryImplCopyWithImpl(_$AgentRankSummaryImpl _value,
      $Res Function(_$AgentRankSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of AgentRankSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = null,
    Object? level = null,
    Object? targetAmount = null,
  }) {
    return _then(_$AgentRankSummaryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      level: null == level
          ? _value.level
          : level // ignore: cast_nullable_to_non_nullable
              as int,
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AgentRankSummaryImpl implements _AgentRankSummary {
  const _$AgentRankSummaryImpl(
      {required this.id,
      required this.name,
      required this.code,
      required this.level,
      this.targetAmount = 0.0});

  factory _$AgentRankSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgentRankSummaryImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String code;
  @override
  final int level;
  @override
  @JsonKey()
  final double targetAmount;

  @override
  String toString() {
    return 'AgentRankSummary(id: $id, name: $name, code: $code, level: $level, targetAmount: $targetAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgentRankSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.level, level) || other.level == level) &&
            (identical(other.targetAmount, targetAmount) ||
                other.targetAmount == targetAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, code, level, targetAmount);

  /// Create a copy of AgentRankSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AgentRankSummaryImplCopyWith<_$AgentRankSummaryImpl> get copyWith =>
      __$$AgentRankSummaryImplCopyWithImpl<_$AgentRankSummaryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AgentRankSummaryImplToJson(
      this,
    );
  }
}

abstract class _AgentRankSummary implements AgentRankSummary {
  const factory _AgentRankSummary(
      {required final int id,
      required final String name,
      required final String code,
      required final int level,
      final double targetAmount}) = _$AgentRankSummaryImpl;

  factory _AgentRankSummary.fromJson(Map<String, dynamic> json) =
      _$AgentRankSummaryImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get code;
  @override
  int get level;
  @override
  double get targetAmount;

  /// Create a copy of AgentRankSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AgentRankSummaryImplCopyWith<_$AgentRankSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
