// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lead_filter_params.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

LeadFilterParams _$LeadFilterParamsFromJson(Map<String, dynamic> json) {
  return _LeadFilterParams.fromJson(json);
}

/// @nodoc
mixin _$LeadFilterParams {
  LeadStatus? get status => throw _privateConstructorUsedError;
  String get search => throw _privateConstructorUsedError;

  /// `today` | `upcoming` | `overdue` | `null`
  String? get followUp => throw _privateConstructorUsedError;
  int? get branchId => throw _privateConstructorUsedError;
  int? get schemeId => throw _privateConstructorUsedError;
  LeadSort get sort => throw _privateConstructorUsedError;

  /// Serializes this LeadFilterParams to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LeadFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LeadFilterParamsCopyWith<LeadFilterParams> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LeadFilterParamsCopyWith<$Res> {
  factory $LeadFilterParamsCopyWith(
          LeadFilterParams value, $Res Function(LeadFilterParams) then) =
      _$LeadFilterParamsCopyWithImpl<$Res, LeadFilterParams>;
  @useResult
  $Res call(
      {LeadStatus? status,
      String search,
      String? followUp,
      int? branchId,
      int? schemeId,
      LeadSort sort});
}

/// @nodoc
class _$LeadFilterParamsCopyWithImpl<$Res, $Val extends LeadFilterParams>
    implements $LeadFilterParamsCopyWith<$Res> {
  _$LeadFilterParamsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LeadFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = freezed,
    Object? search = null,
    Object? followUp = freezed,
    Object? branchId = freezed,
    Object? schemeId = freezed,
    Object? sort = null,
  }) {
    return _then(_value.copyWith(
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus?,
      search: null == search
          ? _value.search
          : search // ignore: cast_nullable_to_non_nullable
              as String,
      followUp: freezed == followUp
          ? _value.followUp
          : followUp // ignore: cast_nullable_to_non_nullable
              as String?,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      schemeId: freezed == schemeId
          ? _value.schemeId
          : schemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      sort: null == sort
          ? _value.sort
          : sort // ignore: cast_nullable_to_non_nullable
              as LeadSort,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LeadFilterParamsImplCopyWith<$Res>
    implements $LeadFilterParamsCopyWith<$Res> {
  factory _$$LeadFilterParamsImplCopyWith(_$LeadFilterParamsImpl value,
          $Res Function(_$LeadFilterParamsImpl) then) =
      __$$LeadFilterParamsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {LeadStatus? status,
      String search,
      String? followUp,
      int? branchId,
      int? schemeId,
      LeadSort sort});
}

/// @nodoc
class __$$LeadFilterParamsImplCopyWithImpl<$Res>
    extends _$LeadFilterParamsCopyWithImpl<$Res, _$LeadFilterParamsImpl>
    implements _$$LeadFilterParamsImplCopyWith<$Res> {
  __$$LeadFilterParamsImplCopyWithImpl(_$LeadFilterParamsImpl _value,
      $Res Function(_$LeadFilterParamsImpl) _then)
      : super(_value, _then);

  /// Create a copy of LeadFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = freezed,
    Object? search = null,
    Object? followUp = freezed,
    Object? branchId = freezed,
    Object? schemeId = freezed,
    Object? sort = null,
  }) {
    return _then(_$LeadFilterParamsImpl(
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus?,
      search: null == search
          ? _value.search
          : search // ignore: cast_nullable_to_non_nullable
              as String,
      followUp: freezed == followUp
          ? _value.followUp
          : followUp // ignore: cast_nullable_to_non_nullable
              as String?,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      schemeId: freezed == schemeId
          ? _value.schemeId
          : schemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      sort: null == sort
          ? _value.sort
          : sort // ignore: cast_nullable_to_non_nullable
              as LeadSort,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LeadFilterParamsImpl extends _LeadFilterParams {
  const _$LeadFilterParamsImpl(
      {this.status,
      this.search = '',
      this.followUp,
      this.branchId,
      this.schemeId,
      this.sort = LeadSort.latest})
      : super._();

  factory _$LeadFilterParamsImpl.fromJson(Map<String, dynamic> json) =>
      _$$LeadFilterParamsImplFromJson(json);

  @override
  final LeadStatus? status;
  @override
  @JsonKey()
  final String search;

  /// `today` | `upcoming` | `overdue` | `null`
  @override
  final String? followUp;
  @override
  final int? branchId;
  @override
  final int? schemeId;
  @override
  @JsonKey()
  final LeadSort sort;

  @override
  String toString() {
    return 'LeadFilterParams(status: $status, search: $search, followUp: $followUp, branchId: $branchId, schemeId: $schemeId, sort: $sort)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LeadFilterParamsImpl &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.search, search) || other.search == search) &&
            (identical(other.followUp, followUp) ||
                other.followUp == followUp) &&
            (identical(other.branchId, branchId) ||
                other.branchId == branchId) &&
            (identical(other.schemeId, schemeId) ||
                other.schemeId == schemeId) &&
            (identical(other.sort, sort) || other.sort == sort));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, status, search, followUp, branchId, schemeId, sort);

  /// Create a copy of LeadFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LeadFilterParamsImplCopyWith<_$LeadFilterParamsImpl> get copyWith =>
      __$$LeadFilterParamsImplCopyWithImpl<_$LeadFilterParamsImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LeadFilterParamsImplToJson(
      this,
    );
  }
}

abstract class _LeadFilterParams extends LeadFilterParams {
  const factory _LeadFilterParams(
      {final LeadStatus? status,
      final String search,
      final String? followUp,
      final int? branchId,
      final int? schemeId,
      final LeadSort sort}) = _$LeadFilterParamsImpl;
  const _LeadFilterParams._() : super._();

  factory _LeadFilterParams.fromJson(Map<String, dynamic> json) =
      _$LeadFilterParamsImpl.fromJson;

  @override
  LeadStatus? get status;
  @override
  String get search;

  /// `today` | `upcoming` | `overdue` | `null`
  @override
  String? get followUp;
  @override
  int? get branchId;
  @override
  int? get schemeId;
  @override
  LeadSort get sort;

  /// Create a copy of LeadFilterParams
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LeadFilterParamsImplCopyWith<_$LeadFilterParamsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
