// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commission_filter_params.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CommissionFilterParams _$CommissionFilterParamsFromJson(
    Map<String, dynamic> json) {
  return _CommissionFilterParams.fromJson(json);
}

/// @nodoc
mixin _$CommissionFilterParams {
  /// `YYYY-MM` - defaults to the current month.
  String get period => throw _privateConstructorUsedError;
  int? get schemeId => throw _privateConstructorUsedError;
  CommissionStatus? get status => throw _privateConstructorUsedError;

  /// Serializes this CommissionFilterParams to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CommissionFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommissionFilterParamsCopyWith<CommissionFilterParams> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommissionFilterParamsCopyWith<$Res> {
  factory $CommissionFilterParamsCopyWith(CommissionFilterParams value,
          $Res Function(CommissionFilterParams) then) =
      _$CommissionFilterParamsCopyWithImpl<$Res, CommissionFilterParams>;
  @useResult
  $Res call({String period, int? schemeId, CommissionStatus? status});
}

/// @nodoc
class _$CommissionFilterParamsCopyWithImpl<$Res,
        $Val extends CommissionFilterParams>
    implements $CommissionFilterParamsCopyWith<$Res> {
  _$CommissionFilterParamsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommissionFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? schemeId = freezed,
    Object? status = freezed,
  }) {
    return _then(_value.copyWith(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      schemeId: freezed == schemeId
          ? _value.schemeId
          : schemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CommissionStatus?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CommissionFilterParamsImplCopyWith<$Res>
    implements $CommissionFilterParamsCopyWith<$Res> {
  factory _$$CommissionFilterParamsImplCopyWith(
          _$CommissionFilterParamsImpl value,
          $Res Function(_$CommissionFilterParamsImpl) then) =
      __$$CommissionFilterParamsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String period, int? schemeId, CommissionStatus? status});
}

/// @nodoc
class __$$CommissionFilterParamsImplCopyWithImpl<$Res>
    extends _$CommissionFilterParamsCopyWithImpl<$Res,
        _$CommissionFilterParamsImpl>
    implements _$$CommissionFilterParamsImplCopyWith<$Res> {
  __$$CommissionFilterParamsImplCopyWithImpl(
      _$CommissionFilterParamsImpl _value,
      $Res Function(_$CommissionFilterParamsImpl) _then)
      : super(_value, _then);

  /// Create a copy of CommissionFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? schemeId = freezed,
    Object? status = freezed,
  }) {
    return _then(_$CommissionFilterParamsImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      schemeId: freezed == schemeId
          ? _value.schemeId
          : schemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CommissionStatus?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CommissionFilterParamsImpl extends _CommissionFilterParams {
  const _$CommissionFilterParamsImpl(
      {required this.period, this.schemeId, this.status})
      : super._();

  factory _$CommissionFilterParamsImpl.fromJson(Map<String, dynamic> json) =>
      _$$CommissionFilterParamsImplFromJson(json);

  /// `YYYY-MM` - defaults to the current month.
  @override
  final String period;
  @override
  final int? schemeId;
  @override
  final CommissionStatus? status;

  @override
  String toString() {
    return 'CommissionFilterParams(period: $period, schemeId: $schemeId, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommissionFilterParamsImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.schemeId, schemeId) ||
                other.schemeId == schemeId) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, period, schemeId, status);

  /// Create a copy of CommissionFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommissionFilterParamsImplCopyWith<_$CommissionFilterParamsImpl>
      get copyWith => __$$CommissionFilterParamsImplCopyWithImpl<
          _$CommissionFilterParamsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CommissionFilterParamsImplToJson(
      this,
    );
  }
}

abstract class _CommissionFilterParams extends CommissionFilterParams {
  const factory _CommissionFilterParams(
      {required final String period,
      final int? schemeId,
      final CommissionStatus? status}) = _$CommissionFilterParamsImpl;
  const _CommissionFilterParams._() : super._();

  factory _CommissionFilterParams.fromJson(Map<String, dynamic> json) =
      _$CommissionFilterParamsImpl.fromJson;

  /// `YYYY-MM` - defaults to the current month.
  @override
  String get period;
  @override
  int? get schemeId;
  @override
  CommissionStatus? get status;

  /// Create a copy of CommissionFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommissionFilterParamsImplCopyWith<_$CommissionFilterParamsImpl>
      get copyWith => throw _privateConstructorUsedError;
}
