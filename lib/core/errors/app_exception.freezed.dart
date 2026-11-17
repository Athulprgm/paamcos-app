// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AppException {
  String? get message => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppExceptionCopyWith<AppException> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppExceptionCopyWith<$Res> {
  factory $AppExceptionCopyWith(
          AppException value, $Res Function(AppException) then) =
      _$AppExceptionCopyWithImpl<$Res, AppException>;
  @useResult
  $Res call({String? message});
}

/// @nodoc
class _$AppExceptionCopyWithImpl<$Res, $Val extends AppException>
    implements $AppExceptionCopyWith<$Res> {
  _$AppExceptionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_value.copyWith(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NetworkExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$NetworkExceptionImplCopyWith(_$NetworkExceptionImpl value,
          $Res Function(_$NetworkExceptionImpl) then) =
      __$$NetworkExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$NetworkExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$NetworkExceptionImpl>
    implements _$$NetworkExceptionImplCopyWith<$Res> {
  __$$NetworkExceptionImplCopyWithImpl(_$NetworkExceptionImpl _value,
      $Res Function(_$NetworkExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$NetworkExceptionImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$NetworkExceptionImpl extends NetworkException {
  const _$NetworkExceptionImpl({this.message}) : super._();

  @override
  final String? message;

  @override
  String toString() {
    return 'AppException.network(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetworkExceptionImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NetworkExceptionImplCopyWith<_$NetworkExceptionImpl> get copyWith =>
      __$$NetworkExceptionImplCopyWithImpl<_$NetworkExceptionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return network(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return network?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return network(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return network?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(this);
    }
    return orElse();
  }
}

abstract class NetworkException extends AppException {
  const factory NetworkException({final String? message}) =
      _$NetworkExceptionImpl;
  const NetworkException._() : super._();

  @override
  String? get message;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NetworkExceptionImplCopyWith<_$NetworkExceptionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UnauthorizedExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$UnauthorizedExceptionImplCopyWith(
          _$UnauthorizedExceptionImpl value,
          $Res Function(_$UnauthorizedExceptionImpl) then) =
      __$$UnauthorizedExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$UnauthorizedExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$UnauthorizedExceptionImpl>
    implements _$$UnauthorizedExceptionImplCopyWith<$Res> {
  __$$UnauthorizedExceptionImplCopyWithImpl(_$UnauthorizedExceptionImpl _value,
      $Res Function(_$UnauthorizedExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$UnauthorizedExceptionImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$UnauthorizedExceptionImpl extends UnauthorizedException {
  const _$UnauthorizedExceptionImpl({this.message}) : super._();

  @override
  final String? message;

  @override
  String toString() {
    return 'AppException.unauthorized(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnauthorizedExceptionImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UnauthorizedExceptionImplCopyWith<_$UnauthorizedExceptionImpl>
      get copyWith => __$$UnauthorizedExceptionImplCopyWithImpl<
          _$UnauthorizedExceptionImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return unauthorized(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return unauthorized?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return unauthorized(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return unauthorized?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized(this);
    }
    return orElse();
  }
}

abstract class UnauthorizedException extends AppException {
  const factory UnauthorizedException({final String? message}) =
      _$UnauthorizedExceptionImpl;
  const UnauthorizedException._() : super._();

  @override
  String? get message;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UnauthorizedExceptionImplCopyWith<_$UnauthorizedExceptionImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ForbiddenExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$ForbiddenExceptionImplCopyWith(_$ForbiddenExceptionImpl value,
          $Res Function(_$ForbiddenExceptionImpl) then) =
      __$$ForbiddenExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? message,
      AgentAccountStatus? forcedStatus,
      String? rejectionReason});
}

/// @nodoc
class __$$ForbiddenExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$ForbiddenExceptionImpl>
    implements _$$ForbiddenExceptionImplCopyWith<$Res> {
  __$$ForbiddenExceptionImplCopyWithImpl(_$ForbiddenExceptionImpl _value,
      $Res Function(_$ForbiddenExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
    Object? forcedStatus = freezed,
    Object? rejectionReason = freezed,
  }) {
    return _then(_$ForbiddenExceptionImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
      forcedStatus: freezed == forcedStatus
          ? _value.forcedStatus
          : forcedStatus // ignore: cast_nullable_to_non_nullable
              as AgentAccountStatus?,
      rejectionReason: freezed == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ForbiddenExceptionImpl extends ForbiddenException {
  const _$ForbiddenExceptionImpl(
      {this.message, this.forcedStatus, this.rejectionReason})
      : super._();

  @override
  final String? message;
  @override
  final AgentAccountStatus? forcedStatus;
  @override
  final String? rejectionReason;

  @override
  String toString() {
    return 'AppException.forbidden(message: $message, forcedStatus: $forcedStatus, rejectionReason: $rejectionReason)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ForbiddenExceptionImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.forcedStatus, forcedStatus) ||
                other.forcedStatus == forcedStatus) &&
            (identical(other.rejectionReason, rejectionReason) ||
                other.rejectionReason == rejectionReason));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, message, forcedStatus, rejectionReason);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ForbiddenExceptionImplCopyWith<_$ForbiddenExceptionImpl> get copyWith =>
      __$$ForbiddenExceptionImplCopyWithImpl<_$ForbiddenExceptionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return forbidden(message, forcedStatus, rejectionReason);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return forbidden?.call(message, forcedStatus, rejectionReason);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (forbidden != null) {
      return forbidden(message, forcedStatus, rejectionReason);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return forbidden(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return forbidden?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (forbidden != null) {
      return forbidden(this);
    }
    return orElse();
  }
}

abstract class ForbiddenException extends AppException {
  const factory ForbiddenException(
      {final String? message,
      final AgentAccountStatus? forcedStatus,
      final String? rejectionReason}) = _$ForbiddenExceptionImpl;
  const ForbiddenException._() : super._();

  @override
  String? get message;
  AgentAccountStatus? get forcedStatus;
  String? get rejectionReason;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ForbiddenExceptionImplCopyWith<_$ForbiddenExceptionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ValidationExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$ValidationExceptionImplCopyWith(_$ValidationExceptionImpl value,
          $Res Function(_$ValidationExceptionImpl) then) =
      __$$ValidationExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Map<String, String> fieldErrors, String? message});
}

/// @nodoc
class __$$ValidationExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$ValidationExceptionImpl>
    implements _$$ValidationExceptionImplCopyWith<$Res> {
  __$$ValidationExceptionImplCopyWithImpl(_$ValidationExceptionImpl _value,
      $Res Function(_$ValidationExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fieldErrors = null,
    Object? message = freezed,
  }) {
    return _then(_$ValidationExceptionImpl(
      fieldErrors: null == fieldErrors
          ? _value._fieldErrors
          : fieldErrors // ignore: cast_nullable_to_non_nullable
              as Map<String, String>,
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ValidationExceptionImpl extends ValidationException {
  const _$ValidationExceptionImpl(
      {final Map<String, String> fieldErrors = const <String, String>{},
      this.message})
      : _fieldErrors = fieldErrors,
        super._();

  final Map<String, String> _fieldErrors;
  @override
  @JsonKey()
  Map<String, String> get fieldErrors {
    if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_fieldErrors);
  }

  @override
  final String? message;

  @override
  String toString() {
    return 'AppException.validation(fieldErrors: $fieldErrors, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationExceptionImpl &&
            const DeepCollectionEquality()
                .equals(other._fieldErrors, _fieldErrors) &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_fieldErrors), message);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationExceptionImplCopyWith<_$ValidationExceptionImpl> get copyWith =>
      __$$ValidationExceptionImplCopyWithImpl<_$ValidationExceptionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return validation(fieldErrors, message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return validation?.call(fieldErrors, message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(fieldErrors, message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return validation(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return validation?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(this);
    }
    return orElse();
  }
}

abstract class ValidationException extends AppException {
  const factory ValidationException(
      {final Map<String, String> fieldErrors,
      final String? message}) = _$ValidationExceptionImpl;
  const ValidationException._() : super._();

  Map<String, String> get fieldErrors;
  @override
  String? get message;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ValidationExceptionImplCopyWith<_$ValidationExceptionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BusinessExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$BusinessExceptionImplCopyWith(_$BusinessExceptionImpl value,
          $Res Function(_$BusinessExceptionImpl) then) =
      __$$BusinessExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? message});
}

/// @nodoc
class __$$BusinessExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$BusinessExceptionImpl>
    implements _$$BusinessExceptionImplCopyWith<$Res> {
  __$$BusinessExceptionImplCopyWithImpl(_$BusinessExceptionImpl _value,
      $Res Function(_$BusinessExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
  }) {
    return _then(_$BusinessExceptionImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$BusinessExceptionImpl extends BusinessException {
  const _$BusinessExceptionImpl({this.message}) : super._();

  @override
  final String? message;

  @override
  String toString() {
    return 'AppException.businessRule(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BusinessExceptionImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BusinessExceptionImplCopyWith<_$BusinessExceptionImpl> get copyWith =>
      __$$BusinessExceptionImplCopyWithImpl<_$BusinessExceptionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return businessRule(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return businessRule?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (businessRule != null) {
      return businessRule(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return businessRule(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return businessRule?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (businessRule != null) {
      return businessRule(this);
    }
    return orElse();
  }
}

abstract class BusinessException extends AppException {
  const factory BusinessException({final String? message}) =
      _$BusinessExceptionImpl;
  const BusinessException._() : super._();

  @override
  String? get message;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BusinessExceptionImplCopyWith<_$BusinessExceptionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ServerExceptionImplCopyWith<$Res>
    implements $AppExceptionCopyWith<$Res> {
  factory _$$ServerExceptionImplCopyWith(_$ServerExceptionImpl value,
          $Res Function(_$ServerExceptionImpl) then) =
      __$$ServerExceptionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? message, int? statusCode});
}

/// @nodoc
class __$$ServerExceptionImplCopyWithImpl<$Res>
    extends _$AppExceptionCopyWithImpl<$Res, _$ServerExceptionImpl>
    implements _$$ServerExceptionImplCopyWith<$Res> {
  __$$ServerExceptionImplCopyWithImpl(
      _$ServerExceptionImpl _value, $Res Function(_$ServerExceptionImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = freezed,
    Object? statusCode = freezed,
  }) {
    return _then(_$ServerExceptionImpl(
      message: freezed == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String?,
      statusCode: freezed == statusCode
          ? _value.statusCode
          : statusCode // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$ServerExceptionImpl extends ServerException {
  const _$ServerExceptionImpl({this.message, this.statusCode}) : super._();

  @override
  final String? message;
  @override
  final int? statusCode;

  @override
  String toString() {
    return 'AppException.server(message: $message, statusCode: $statusCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerExceptionImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, statusCode);

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerExceptionImplCopyWith<_$ServerExceptionImpl> get copyWith =>
      __$$ServerExceptionImplCopyWithImpl<_$ServerExceptionImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String? message) network,
    required TResult Function(String? message) unauthorized,
    required TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)
        forbidden,
    required TResult Function(Map<String, String> fieldErrors, String? message)
        validation,
    required TResult Function(String? message) businessRule,
    required TResult Function(String? message, int? statusCode) server,
  }) {
    return server(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String? message)? network,
    TResult? Function(String? message)? unauthorized,
    TResult? Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult? Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult? Function(String? message)? businessRule,
    TResult? Function(String? message, int? statusCode)? server,
  }) {
    return server?.call(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String? message)? network,
    TResult Function(String? message)? unauthorized,
    TResult Function(String? message, AgentAccountStatus? forcedStatus,
            String? rejectionReason)?
        forbidden,
    TResult Function(Map<String, String> fieldErrors, String? message)?
        validation,
    TResult Function(String? message)? businessRule,
    TResult Function(String? message, int? statusCode)? server,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(message, statusCode);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkException value) network,
    required TResult Function(UnauthorizedException value) unauthorized,
    required TResult Function(ForbiddenException value) forbidden,
    required TResult Function(ValidationException value) validation,
    required TResult Function(BusinessException value) businessRule,
    required TResult Function(ServerException value) server,
  }) {
    return server(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkException value)? network,
    TResult? Function(UnauthorizedException value)? unauthorized,
    TResult? Function(ForbiddenException value)? forbidden,
    TResult? Function(ValidationException value)? validation,
    TResult? Function(BusinessException value)? businessRule,
    TResult? Function(ServerException value)? server,
  }) {
    return server?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkException value)? network,
    TResult Function(UnauthorizedException value)? unauthorized,
    TResult Function(ForbiddenException value)? forbidden,
    TResult Function(ValidationException value)? validation,
    TResult Function(BusinessException value)? businessRule,
    TResult Function(ServerException value)? server,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(this);
    }
    return orElse();
  }
}

abstract class ServerException extends AppException {
  const factory ServerException(
      {final String? message, final int? statusCode}) = _$ServerExceptionImpl;
  const ServerException._() : super._();

  @override
  String? get message;
  int? get statusCode;

  /// Create a copy of AppException
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServerExceptionImplCopyWith<_$ServerExceptionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
