// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lookups_bundle_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

LookupsBundle _$LookupsBundleFromJson(Map<String, dynamic> json) {
  return _LookupsBundle.fromJson(json);
}

/// @nodoc
mixin _$LookupsBundle {
  List<BranchSummary> get branches => throw _privateConstructorUsedError;
  List<DepositSchemeSummary> get schemes => throw _privateConstructorUsedError;
  List<AgentRankSummary> get ranks => throw _privateConstructorUsedError;

  /// Serializes this LookupsBundle to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LookupsBundle
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LookupsBundleCopyWith<LookupsBundle> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LookupsBundleCopyWith<$Res> {
  factory $LookupsBundleCopyWith(
          LookupsBundle value, $Res Function(LookupsBundle) then) =
      _$LookupsBundleCopyWithImpl<$Res, LookupsBundle>;
  @useResult
  $Res call(
      {List<BranchSummary> branches,
      List<DepositSchemeSummary> schemes,
      List<AgentRankSummary> ranks});
}

/// @nodoc
class _$LookupsBundleCopyWithImpl<$Res, $Val extends LookupsBundle>
    implements $LookupsBundleCopyWith<$Res> {
  _$LookupsBundleCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LookupsBundle
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? branches = null,
    Object? schemes = null,
    Object? ranks = null,
  }) {
    return _then(_value.copyWith(
      branches: null == branches
          ? _value.branches
          : branches // ignore: cast_nullable_to_non_nullable
              as List<BranchSummary>,
      schemes: null == schemes
          ? _value.schemes
          : schemes // ignore: cast_nullable_to_non_nullable
              as List<DepositSchemeSummary>,
      ranks: null == ranks
          ? _value.ranks
          : ranks // ignore: cast_nullable_to_non_nullable
              as List<AgentRankSummary>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LookupsBundleImplCopyWith<$Res>
    implements $LookupsBundleCopyWith<$Res> {
  factory _$$LookupsBundleImplCopyWith(
          _$LookupsBundleImpl value, $Res Function(_$LookupsBundleImpl) then) =
      __$$LookupsBundleImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<BranchSummary> branches,
      List<DepositSchemeSummary> schemes,
      List<AgentRankSummary> ranks});
}

/// @nodoc
class __$$LookupsBundleImplCopyWithImpl<$Res>
    extends _$LookupsBundleCopyWithImpl<$Res, _$LookupsBundleImpl>
    implements _$$LookupsBundleImplCopyWith<$Res> {
  __$$LookupsBundleImplCopyWithImpl(
      _$LookupsBundleImpl _value, $Res Function(_$LookupsBundleImpl) _then)
      : super(_value, _then);

  /// Create a copy of LookupsBundle
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? branches = null,
    Object? schemes = null,
    Object? ranks = null,
  }) {
    return _then(_$LookupsBundleImpl(
      branches: null == branches
          ? _value._branches
          : branches // ignore: cast_nullable_to_non_nullable
              as List<BranchSummary>,
      schemes: null == schemes
          ? _value._schemes
          : schemes // ignore: cast_nullable_to_non_nullable
              as List<DepositSchemeSummary>,
      ranks: null == ranks
          ? _value._ranks
          : ranks // ignore: cast_nullable_to_non_nullable
              as List<AgentRankSummary>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LookupsBundleImpl extends _LookupsBundle {
  const _$LookupsBundleImpl(
      {final List<BranchSummary> branches = const <BranchSummary>[],
      final List<DepositSchemeSummary> schemes = const <DepositSchemeSummary>[],
      final List<AgentRankSummary> ranks = const <AgentRankSummary>[]})
      : _branches = branches,
        _schemes = schemes,
        _ranks = ranks,
        super._();

  factory _$LookupsBundleImpl.fromJson(Map<String, dynamic> json) =>
      _$$LookupsBundleImplFromJson(json);

  final List<BranchSummary> _branches;
  @override
  @JsonKey()
  List<BranchSummary> get branches {
    if (_branches is EqualUnmodifiableListView) return _branches;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_branches);
  }

  final List<DepositSchemeSummary> _schemes;
  @override
  @JsonKey()
  List<DepositSchemeSummary> get schemes {
    if (_schemes is EqualUnmodifiableListView) return _schemes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_schemes);
  }

  final List<AgentRankSummary> _ranks;
  @override
  @JsonKey()
  List<AgentRankSummary> get ranks {
    if (_ranks is EqualUnmodifiableListView) return _ranks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ranks);
  }

  @override
  String toString() {
    return 'LookupsBundle(branches: $branches, schemes: $schemes, ranks: $ranks)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LookupsBundleImpl &&
            const DeepCollectionEquality().equals(other._branches, _branches) &&
            const DeepCollectionEquality().equals(other._schemes, _schemes) &&
            const DeepCollectionEquality().equals(other._ranks, _ranks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_branches),
      const DeepCollectionEquality().hash(_schemes),
      const DeepCollectionEquality().hash(_ranks));

  /// Create a copy of LookupsBundle
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LookupsBundleImplCopyWith<_$LookupsBundleImpl> get copyWith =>
      __$$LookupsBundleImplCopyWithImpl<_$LookupsBundleImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LookupsBundleImplToJson(
      this,
    );
  }
}

abstract class _LookupsBundle extends LookupsBundle {
  const factory _LookupsBundle(
      {final List<BranchSummary> branches,
      final List<DepositSchemeSummary> schemes,
      final List<AgentRankSummary> ranks}) = _$LookupsBundleImpl;
  const _LookupsBundle._() : super._();

  factory _LookupsBundle.fromJson(Map<String, dynamic> json) =
      _$LookupsBundleImpl.fromJson;

  @override
  List<BranchSummary> get branches;
  @override
  List<DepositSchemeSummary> get schemes;
  @override
  List<AgentRankSummary> get ranks;

  /// Create a copy of LookupsBundle
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LookupsBundleImplCopyWith<_$LookupsBundleImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
