// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'branch_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BranchSummary _$BranchSummaryFromJson(Map<String, dynamic> json) {
  return _BranchSummary.fromJson(json);
}

/// @nodoc
mixin _$BranchSummary {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get code => throw _privateConstructorUsedError;
  String? get district => throw _privateConstructorUsedError;
  String? get place => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;

  /// Serializes this BranchSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BranchSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BranchSummaryCopyWith<BranchSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BranchSummaryCopyWith<$Res> {
  factory $BranchSummaryCopyWith(
          BranchSummary value, $Res Function(BranchSummary) then) =
      _$BranchSummaryCopyWithImpl<$Res, BranchSummary>;
  @useResult
  $Res call(
      {int id,
      String name,
      String? code,
      String? district,
      String? place,
      String? phone,
      String? email});
}

/// @nodoc
class _$BranchSummaryCopyWithImpl<$Res, $Val extends BranchSummary>
    implements $BranchSummaryCopyWith<$Res> {
  _$BranchSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BranchSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = freezed,
    Object? district = freezed,
    Object? place = freezed,
    Object? phone = freezed,
    Object? email = freezed,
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
      district: freezed == district
          ? _value.district
          : district // ignore: cast_nullable_to_non_nullable
              as String?,
      place: freezed == place
          ? _value.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BranchSummaryImplCopyWith<$Res>
    implements $BranchSummaryCopyWith<$Res> {
  factory _$$BranchSummaryImplCopyWith(
          _$BranchSummaryImpl value, $Res Function(_$BranchSummaryImpl) then) =
      __$$BranchSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String? code,
      String? district,
      String? place,
      String? phone,
      String? email});
}

/// @nodoc
class __$$BranchSummaryImplCopyWithImpl<$Res>
    extends _$BranchSummaryCopyWithImpl<$Res, _$BranchSummaryImpl>
    implements _$$BranchSummaryImplCopyWith<$Res> {
  __$$BranchSummaryImplCopyWithImpl(
      _$BranchSummaryImpl _value, $Res Function(_$BranchSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of BranchSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? code = freezed,
    Object? district = freezed,
    Object? place = freezed,
    Object? phone = freezed,
    Object? email = freezed,
  }) {
    return _then(_$BranchSummaryImpl(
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
      district: freezed == district
          ? _value.district
          : district // ignore: cast_nullable_to_non_nullable
              as String?,
      place: freezed == place
          ? _value.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BranchSummaryImpl implements _BranchSummary {
  const _$BranchSummaryImpl(
      {required this.id,
      required this.name,
      this.code,
      this.district,
      this.place,
      this.phone,
      this.email});

  factory _$BranchSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$BranchSummaryImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String? code;
  @override
  final String? district;
  @override
  final String? place;
  @override
  final String? phone;
  @override
  final String? email;

  @override
  String toString() {
    return 'BranchSummary(id: $id, name: $name, code: $code, district: $district, place: $place, phone: $phone, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BranchSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.email, email) || other.email == email));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, code, district, place, phone, email);

  /// Create a copy of BranchSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BranchSummaryImplCopyWith<_$BranchSummaryImpl> get copyWith =>
      __$$BranchSummaryImplCopyWithImpl<_$BranchSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BranchSummaryImplToJson(
      this,
    );
  }
}

abstract class _BranchSummary implements BranchSummary {
  const factory _BranchSummary(
      {required final int id,
      required final String name,
      final String? code,
      final String? district,
      final String? place,
      final String? phone,
      final String? email}) = _$BranchSummaryImpl;

  factory _BranchSummary.fromJson(Map<String, dynamic> json) =
      _$BranchSummaryImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String? get code;
  @override
  String? get district;
  @override
  String? get place;
  @override
  String? get phone;
  @override
  String? get email;

  /// Create a copy of BranchSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BranchSummaryImplCopyWith<_$BranchSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
