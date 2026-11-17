// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recruit_agent_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RecruitAgentRequest _$RecruitAgentRequestFromJson(Map<String, dynamic> json) {
  return _RecruitAgentRequest.fromJson(json);
}

/// @nodoc
mixin _$RecruitAgentRequest {
  String get agentId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;

  /// Optional - minimum 6 characters when provided.
  String? get password => throw _privateConstructorUsedError;
  int get rankId => throw _privateConstructorUsedError;

  /// `null` -> Free Field downline.
  int? get branchId => throw _privateConstructorUsedError;
  String? get place => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  DateTime get joiningDate => throw _privateConstructorUsedError;

  /// Local path of the cropped 1:1 profile image (optional).
  String? get profileImagePath => throw _privateConstructorUsedError;
  bool get sendWelcomeEmail => throw _privateConstructorUsedError;

  /// Serializes this RecruitAgentRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecruitAgentRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecruitAgentRequestCopyWith<RecruitAgentRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecruitAgentRequestCopyWith<$Res> {
  factory $RecruitAgentRequestCopyWith(
          RecruitAgentRequest value, $Res Function(RecruitAgentRequest) then) =
      _$RecruitAgentRequestCopyWithImpl<$Res, RecruitAgentRequest>;
  @useResult
  $Res call(
      {String agentId,
      String name,
      String email,
      String phone,
      String? password,
      int rankId,
      int? branchId,
      String? place,
      String? address,
      DateTime joiningDate,
      String? profileImagePath,
      bool sendWelcomeEmail});
}

/// @nodoc
class _$RecruitAgentRequestCopyWithImpl<$Res, $Val extends RecruitAgentRequest>
    implements $RecruitAgentRequestCopyWith<$Res> {
  _$RecruitAgentRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecruitAgentRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? agentId = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? password = freezed,
    Object? rankId = null,
    Object? branchId = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? profileImagePath = freezed,
    Object? sendWelcomeEmail = null,
  }) {
    return _then(_value.copyWith(
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      password: freezed == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String?,
      rankId: null == rankId
          ? _value.rankId
          : rankId // ignore: cast_nullable_to_non_nullable
              as int,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      place: freezed == place
          ? _value.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      joiningDate: null == joiningDate
          ? _value.joiningDate
          : joiningDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      profileImagePath: freezed == profileImagePath
          ? _value.profileImagePath
          : profileImagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      sendWelcomeEmail: null == sendWelcomeEmail
          ? _value.sendWelcomeEmail
          : sendWelcomeEmail // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RecruitAgentRequestImplCopyWith<$Res>
    implements $RecruitAgentRequestCopyWith<$Res> {
  factory _$$RecruitAgentRequestImplCopyWith(_$RecruitAgentRequestImpl value,
          $Res Function(_$RecruitAgentRequestImpl) then) =
      __$$RecruitAgentRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String agentId,
      String name,
      String email,
      String phone,
      String? password,
      int rankId,
      int? branchId,
      String? place,
      String? address,
      DateTime joiningDate,
      String? profileImagePath,
      bool sendWelcomeEmail});
}

/// @nodoc
class __$$RecruitAgentRequestImplCopyWithImpl<$Res>
    extends _$RecruitAgentRequestCopyWithImpl<$Res, _$RecruitAgentRequestImpl>
    implements _$$RecruitAgentRequestImplCopyWith<$Res> {
  __$$RecruitAgentRequestImplCopyWithImpl(_$RecruitAgentRequestImpl _value,
      $Res Function(_$RecruitAgentRequestImpl) _then)
      : super(_value, _then);

  /// Create a copy of RecruitAgentRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? agentId = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? password = freezed,
    Object? rankId = null,
    Object? branchId = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? profileImagePath = freezed,
    Object? sendWelcomeEmail = null,
  }) {
    return _then(_$RecruitAgentRequestImpl(
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      password: freezed == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String?,
      rankId: null == rankId
          ? _value.rankId
          : rankId // ignore: cast_nullable_to_non_nullable
              as int,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      place: freezed == place
          ? _value.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      joiningDate: null == joiningDate
          ? _value.joiningDate
          : joiningDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      profileImagePath: freezed == profileImagePath
          ? _value.profileImagePath
          : profileImagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      sendWelcomeEmail: null == sendWelcomeEmail
          ? _value.sendWelcomeEmail
          : sendWelcomeEmail // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RecruitAgentRequestImpl implements _RecruitAgentRequest {
  const _$RecruitAgentRequestImpl(
      {required this.agentId,
      required this.name,
      required this.email,
      required this.phone,
      this.password,
      required this.rankId,
      this.branchId,
      this.place,
      this.address,
      required this.joiningDate,
      this.profileImagePath,
      this.sendWelcomeEmail = true});

  factory _$RecruitAgentRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$RecruitAgentRequestImplFromJson(json);

  @override
  final String agentId;
  @override
  final String name;
  @override
  final String email;
  @override
  final String phone;

  /// Optional - minimum 6 characters when provided.
  @override
  final String? password;
  @override
  final int rankId;

  /// `null` -> Free Field downline.
  @override
  final int? branchId;
  @override
  final String? place;
  @override
  final String? address;
  @override
  final DateTime joiningDate;

  /// Local path of the cropped 1:1 profile image (optional).
  @override
  final String? profileImagePath;
  @override
  @JsonKey()
  final bool sendWelcomeEmail;

  @override
  String toString() {
    return 'RecruitAgentRequest(agentId: $agentId, name: $name, email: $email, phone: $phone, password: $password, rankId: $rankId, branchId: $branchId, place: $place, address: $address, joiningDate: $joiningDate, profileImagePath: $profileImagePath, sendWelcomeEmail: $sendWelcomeEmail)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecruitAgentRequestImpl &&
            (identical(other.agentId, agentId) || other.agentId == agentId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.rankId, rankId) || other.rankId == rankId) &&
            (identical(other.branchId, branchId) ||
                other.branchId == branchId) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.joiningDate, joiningDate) ||
                other.joiningDate == joiningDate) &&
            (identical(other.profileImagePath, profileImagePath) ||
                other.profileImagePath == profileImagePath) &&
            (identical(other.sendWelcomeEmail, sendWelcomeEmail) ||
                other.sendWelcomeEmail == sendWelcomeEmail));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      agentId,
      name,
      email,
      phone,
      password,
      rankId,
      branchId,
      place,
      address,
      joiningDate,
      profileImagePath,
      sendWelcomeEmail);

  /// Create a copy of RecruitAgentRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecruitAgentRequestImplCopyWith<_$RecruitAgentRequestImpl> get copyWith =>
      __$$RecruitAgentRequestImplCopyWithImpl<_$RecruitAgentRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RecruitAgentRequestImplToJson(
      this,
    );
  }
}

abstract class _RecruitAgentRequest implements RecruitAgentRequest {
  const factory _RecruitAgentRequest(
      {required final String agentId,
      required final String name,
      required final String email,
      required final String phone,
      final String? password,
      required final int rankId,
      final int? branchId,
      final String? place,
      final String? address,
      required final DateTime joiningDate,
      final String? profileImagePath,
      final bool sendWelcomeEmail}) = _$RecruitAgentRequestImpl;

  factory _RecruitAgentRequest.fromJson(Map<String, dynamic> json) =
      _$RecruitAgentRequestImpl.fromJson;

  @override
  String get agentId;
  @override
  String get name;
  @override
  String get email;
  @override
  String get phone;

  /// Optional - minimum 6 characters when provided.
  @override
  String? get password;
  @override
  int get rankId;

  /// `null` -> Free Field downline.
  @override
  int? get branchId;
  @override
  String? get place;
  @override
  String? get address;
  @override
  DateTime get joiningDate;

  /// Local path of the cropped 1:1 profile image (optional).
  @override
  String? get profileImagePath;
  @override
  bool get sendWelcomeEmail;

  /// Create a copy of RecruitAgentRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecruitAgentRequestImplCopyWith<_$RecruitAgentRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
