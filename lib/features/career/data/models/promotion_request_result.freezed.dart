// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promotion_request_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PromotionRequestResult _$PromotionRequestResultFromJson(
    Map<String, dynamic> json) {
  return _PromotionRequestResult.fromJson(json);
}

/// @nodoc
mixin _$PromotionRequestResult {
  PromotionOutcome get outcome => throw _privateConstructorUsedError;
  AgentRankSummary? get newRank => throw _privateConstructorUsedError;
  PromotionRequestItem? get request => throw _privateConstructorUsedError;

  /// Serializes this PromotionRequestResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PromotionRequestResultCopyWith<PromotionRequestResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PromotionRequestResultCopyWith<$Res> {
  factory $PromotionRequestResultCopyWith(PromotionRequestResult value,
          $Res Function(PromotionRequestResult) then) =
      _$PromotionRequestResultCopyWithImpl<$Res, PromotionRequestResult>;
  @useResult
  $Res call(
      {PromotionOutcome outcome,
      AgentRankSummary? newRank,
      PromotionRequestItem? request});

  $AgentRankSummaryCopyWith<$Res>? get newRank;
  $PromotionRequestItemCopyWith<$Res>? get request;
}

/// @nodoc
class _$PromotionRequestResultCopyWithImpl<$Res,
        $Val extends PromotionRequestResult>
    implements $PromotionRequestResultCopyWith<$Res> {
  _$PromotionRequestResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? outcome = null,
    Object? newRank = freezed,
    Object? request = freezed,
  }) {
    return _then(_value.copyWith(
      outcome: null == outcome
          ? _value.outcome
          : outcome // ignore: cast_nullable_to_non_nullable
              as PromotionOutcome,
      newRank: freezed == newRank
          ? _value.newRank
          : newRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary?,
      request: freezed == request
          ? _value.request
          : request // ignore: cast_nullable_to_non_nullable
              as PromotionRequestItem?,
    ) as $Val);
  }

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentRankSummaryCopyWith<$Res>? get newRank {
    if (_value.newRank == null) {
      return null;
    }

    return $AgentRankSummaryCopyWith<$Res>(_value.newRank!, (value) {
      return _then(_value.copyWith(newRank: value) as $Val);
    });
  }

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PromotionRequestItemCopyWith<$Res>? get request {
    if (_value.request == null) {
      return null;
    }

    return $PromotionRequestItemCopyWith<$Res>(_value.request!, (value) {
      return _then(_value.copyWith(request: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PromotionRequestResultImplCopyWith<$Res>
    implements $PromotionRequestResultCopyWith<$Res> {
  factory _$$PromotionRequestResultImplCopyWith(
          _$PromotionRequestResultImpl value,
          $Res Function(_$PromotionRequestResultImpl) then) =
      __$$PromotionRequestResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {PromotionOutcome outcome,
      AgentRankSummary? newRank,
      PromotionRequestItem? request});

  @override
  $AgentRankSummaryCopyWith<$Res>? get newRank;
  @override
  $PromotionRequestItemCopyWith<$Res>? get request;
}

/// @nodoc
class __$$PromotionRequestResultImplCopyWithImpl<$Res>
    extends _$PromotionRequestResultCopyWithImpl<$Res,
        _$PromotionRequestResultImpl>
    implements _$$PromotionRequestResultImplCopyWith<$Res> {
  __$$PromotionRequestResultImplCopyWithImpl(
      _$PromotionRequestResultImpl _value,
      $Res Function(_$PromotionRequestResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? outcome = null,
    Object? newRank = freezed,
    Object? request = freezed,
  }) {
    return _then(_$PromotionRequestResultImpl(
      outcome: null == outcome
          ? _value.outcome
          : outcome // ignore: cast_nullable_to_non_nullable
              as PromotionOutcome,
      newRank: freezed == newRank
          ? _value.newRank
          : newRank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary?,
      request: freezed == request
          ? _value.request
          : request // ignore: cast_nullable_to_non_nullable
              as PromotionRequestItem?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PromotionRequestResultImpl extends _PromotionRequestResult {
  const _$PromotionRequestResultImpl(
      {this.outcome = PromotionOutcome.pendingReview,
      this.newRank,
      this.request})
      : super._();

  factory _$PromotionRequestResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$PromotionRequestResultImplFromJson(json);

  @override
  @JsonKey()
  final PromotionOutcome outcome;
  @override
  final AgentRankSummary? newRank;
  @override
  final PromotionRequestItem? request;

  @override
  String toString() {
    return 'PromotionRequestResult(outcome: $outcome, newRank: $newRank, request: $request)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PromotionRequestResultImpl &&
            (identical(other.outcome, outcome) || other.outcome == outcome) &&
            (identical(other.newRank, newRank) || other.newRank == newRank) &&
            (identical(other.request, request) || other.request == request));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, outcome, newRank, request);

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PromotionRequestResultImplCopyWith<_$PromotionRequestResultImpl>
      get copyWith => __$$PromotionRequestResultImplCopyWithImpl<
          _$PromotionRequestResultImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PromotionRequestResultImplToJson(
      this,
    );
  }
}

abstract class _PromotionRequestResult extends PromotionRequestResult {
  const factory _PromotionRequestResult(
      {final PromotionOutcome outcome,
      final AgentRankSummary? newRank,
      final PromotionRequestItem? request}) = _$PromotionRequestResultImpl;
  const _PromotionRequestResult._() : super._();

  factory _PromotionRequestResult.fromJson(Map<String, dynamic> json) =
      _$PromotionRequestResultImpl.fromJson;

  @override
  PromotionOutcome get outcome;
  @override
  AgentRankSummary? get newRank;
  @override
  PromotionRequestItem? get request;

  /// Create a copy of PromotionRequestResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PromotionRequestResultImplCopyWith<_$PromotionRequestResultImpl>
      get copyWith => throw _privateConstructorUsedError;
}
