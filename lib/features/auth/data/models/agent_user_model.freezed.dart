// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AgentUser _$AgentUserFromJson(Map<String, dynamic> json) {
  return _AgentUser.fromJson(json);
}

/// @nodoc
mixin _$AgentUser {
  int get id => throw _privateConstructorUsedError;
  String get agentId => throw _privateConstructorUsedError;
  String get memberCode => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
  AgentAccountStatus get status => throw _privateConstructorUsedError;
  String? get rejectionReason => throw _privateConstructorUsedError;
  String? get profileImageUrl => throw _privateConstructorUsedError;
  String? get place => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  DateTime get joiningDate => throw _privateConstructorUsedError;
  AgentRankSummary get rank => throw _privateConstructorUsedError;

  /// `null` -> the agent is a **Free Field** (cross branch) agent.
  BranchSummary? get branch => throw _privateConstructorUsedError;
  ParentAgentSummary? get parentAgent => throw _privateConstructorUsedError;
  ReportingStaffSummary? get reportingStaff =>
      throw _privateConstructorUsedError;
  int get unreadNotificationsCount => throw _privateConstructorUsedError;
  bool get pigmiEnabled => throw _privateConstructorUsedError;
  bool get isPigmiOnly => throw _privateConstructorUsedError;

  /// Serializes this AgentUser to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AgentUserCopyWith<AgentUser> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgentUserCopyWith<$Res> {
  factory $AgentUserCopyWith(AgentUser value, $Res Function(AgentUser) then) =
      _$AgentUserCopyWithImpl<$Res, AgentUser>;
  @useResult
  $Res call(
      {int id,
      String agentId,
      String memberCode,
      String name,
      String email,
      String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      AgentAccountStatus status,
      String? rejectionReason,
      String? profileImageUrl,
      String? place,
      String? address,
      DateTime joiningDate,
      AgentRankSummary rank,
      BranchSummary? branch,
      ParentAgentSummary? parentAgent,
      ReportingStaffSummary? reportingStaff,
      int unreadNotificationsCount,
      bool pigmiEnabled,
      bool isPigmiOnly});

  $AgentRankSummaryCopyWith<$Res> get rank;
  $BranchSummaryCopyWith<$Res>? get branch;
  $ParentAgentSummaryCopyWith<$Res>? get parentAgent;
  $ReportingStaffSummaryCopyWith<$Res>? get reportingStaff;
}

/// @nodoc
class _$AgentUserCopyWithImpl<$Res, $Val extends AgentUser>
    implements $AgentUserCopyWith<$Res> {
  _$AgentUserCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? agentId = null,
    Object? memberCode = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? status = null,
    Object? rejectionReason = freezed,
    Object? profileImageUrl = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? rank = null,
    Object? branch = freezed,
    Object? parentAgent = freezed,
    Object? reportingStaff = freezed,
    Object? unreadNotificationsCount = null,
    Object? pigmiEnabled = null,
    Object? isPigmiOnly = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      memberCode: null == memberCode
          ? _value.memberCode
          : memberCode // ignore: cast_nullable_to_non_nullable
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
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as AgentAccountStatus,
      rejectionReason: freezed == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String?,
      profileImageUrl: freezed == profileImageUrl
          ? _value.profileImageUrl
          : profileImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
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
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
      parentAgent: freezed == parentAgent
          ? _value.parentAgent
          : parentAgent // ignore: cast_nullable_to_non_nullable
              as ParentAgentSummary?,
      reportingStaff: freezed == reportingStaff
          ? _value.reportingStaff
          : reportingStaff // ignore: cast_nullable_to_non_nullable
              as ReportingStaffSummary?,
      unreadNotificationsCount: null == unreadNotificationsCount
          ? _value.unreadNotificationsCount
          : unreadNotificationsCount // ignore: cast_nullable_to_non_nullable
              as int,
      pigmiEnabled: null == pigmiEnabled
          ? _value.pigmiEnabled
          : pigmiEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      isPigmiOnly: null == isPigmiOnly
          ? _value.isPigmiOnly
          : isPigmiOnly // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentRankSummaryCopyWith<$Res> get rank {
    return $AgentRankSummaryCopyWith<$Res>(_value.rank, (value) {
      return _then(_value.copyWith(rank: value) as $Val);
    });
  }

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BranchSummaryCopyWith<$Res>? get branch {
    if (_value.branch == null) {
      return null;
    }

    return $BranchSummaryCopyWith<$Res>(_value.branch!, (value) {
      return _then(_value.copyWith(branch: value) as $Val);
    });
  }

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ParentAgentSummaryCopyWith<$Res>? get parentAgent {
    if (_value.parentAgent == null) {
      return null;
    }

    return $ParentAgentSummaryCopyWith<$Res>(_value.parentAgent!, (value) {
      return _then(_value.copyWith(parentAgent: value) as $Val);
    });
  }

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReportingStaffSummaryCopyWith<$Res>? get reportingStaff {
    if (_value.reportingStaff == null) {
      return null;
    }

    return $ReportingStaffSummaryCopyWith<$Res>(_value.reportingStaff!,
        (value) {
      return _then(_value.copyWith(reportingStaff: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AgentUserImplCopyWith<$Res>
    implements $AgentUserCopyWith<$Res> {
  factory _$$AgentUserImplCopyWith(
          _$AgentUserImpl value, $Res Function(_$AgentUserImpl) then) =
      __$$AgentUserImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String agentId,
      String memberCode,
      String name,
      String email,
      String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      AgentAccountStatus status,
      String? rejectionReason,
      String? profileImageUrl,
      String? place,
      String? address,
      DateTime joiningDate,
      AgentRankSummary rank,
      BranchSummary? branch,
      ParentAgentSummary? parentAgent,
      ReportingStaffSummary? reportingStaff,
      int unreadNotificationsCount,
      bool pigmiEnabled,
      bool isPigmiOnly});

  @override
  $AgentRankSummaryCopyWith<$Res> get rank;
  @override
  $BranchSummaryCopyWith<$Res>? get branch;
  @override
  $ParentAgentSummaryCopyWith<$Res>? get parentAgent;
  @override
  $ReportingStaffSummaryCopyWith<$Res>? get reportingStaff;
}

/// @nodoc
class __$$AgentUserImplCopyWithImpl<$Res>
    extends _$AgentUserCopyWithImpl<$Res, _$AgentUserImpl>
    implements _$$AgentUserImplCopyWith<$Res> {
  __$$AgentUserImplCopyWithImpl(
      _$AgentUserImpl _value, $Res Function(_$AgentUserImpl) _then)
      : super(_value, _then);

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? agentId = null,
    Object? memberCode = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? status = null,
    Object? rejectionReason = freezed,
    Object? profileImageUrl = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? rank = null,
    Object? branch = freezed,
    Object? parentAgent = freezed,
    Object? reportingStaff = freezed,
    Object? unreadNotificationsCount = null,
    Object? pigmiEnabled = null,
    Object? isPigmiOnly = null,
  }) {
    return _then(_$AgentUserImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      memberCode: null == memberCode
          ? _value.memberCode
          : memberCode // ignore: cast_nullable_to_non_nullable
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
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as AgentAccountStatus,
      rejectionReason: freezed == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String?,
      profileImageUrl: freezed == profileImageUrl
          ? _value.profileImageUrl
          : profileImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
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
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
      parentAgent: freezed == parentAgent
          ? _value.parentAgent
          : parentAgent // ignore: cast_nullable_to_non_nullable
              as ParentAgentSummary?,
      reportingStaff: freezed == reportingStaff
          ? _value.reportingStaff
          : reportingStaff // ignore: cast_nullable_to_non_nullable
              as ReportingStaffSummary?,
      unreadNotificationsCount: null == unreadNotificationsCount
          ? _value.unreadNotificationsCount
          : unreadNotificationsCount // ignore: cast_nullable_to_non_nullable
              as int,
      pigmiEnabled: null == pigmiEnabled
          ? _value.pigmiEnabled
          : pigmiEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      isPigmiOnly: null == isPigmiOnly
          ? _value.isPigmiOnly
          : isPigmiOnly // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AgentUserImpl extends _AgentUser {
  const _$AgentUserImpl(
      {required this.id,
      required this.agentId,
      required this.memberCode,
      required this.name,
      required this.email,
      required this.phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      required this.status,
      this.rejectionReason,
      this.profileImageUrl,
      this.place,
      this.address,
      required this.joiningDate,
      required this.rank,
      this.branch,
      this.parentAgent,
      this.reportingStaff,
      this.unreadNotificationsCount = 0,
      this.pigmiEnabled = false,
      this.isPigmiOnly = false})
      : super._();

  factory _$AgentUserImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgentUserImplFromJson(json);

  @override
  final int id;
  @override
  final String agentId;
  @override
  final String memberCode;
  @override
  final String name;
  @override
  final String email;
  @override
  final String phone;
  @override
  @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
  final AgentAccountStatus status;
  @override
  final String? rejectionReason;
  @override
  final String? profileImageUrl;
  @override
  final String? place;
  @override
  final String? address;
  @override
  final DateTime joiningDate;
  @override
  final AgentRankSummary rank;

  /// `null` -> the agent is a **Free Field** (cross branch) agent.
  @override
  final BranchSummary? branch;
  @override
  final ParentAgentSummary? parentAgent;
  @override
  final ReportingStaffSummary? reportingStaff;
  @override
  @JsonKey()
  final int unreadNotificationsCount;
  @override
  @JsonKey()
  final bool pigmiEnabled;
  @override
  @JsonKey()
  final bool isPigmiOnly;

  @override
  String toString() {
    return 'AgentUser(id: $id, agentId: $agentId, memberCode: $memberCode, name: $name, email: $email, phone: $phone, status: $status, rejectionReason: $rejectionReason, profileImageUrl: $profileImageUrl, place: $place, address: $address, joiningDate: $joiningDate, rank: $rank, branch: $branch, parentAgent: $parentAgent, reportingStaff: $reportingStaff, unreadNotificationsCount: $unreadNotificationsCount, pigmiEnabled: $pigmiEnabled, isPigmiOnly: $isPigmiOnly)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgentUserImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.agentId, agentId) || other.agentId == agentId) &&
            (identical(other.memberCode, memberCode) ||
                other.memberCode == memberCode) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.rejectionReason, rejectionReason) ||
                other.rejectionReason == rejectionReason) &&
            (identical(other.profileImageUrl, profileImageUrl) ||
                other.profileImageUrl == profileImageUrl) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.joiningDate, joiningDate) ||
                other.joiningDate == joiningDate) &&
            (identical(other.rank, rank) || other.rank == rank) &&
            (identical(other.branch, branch) || other.branch == branch) &&
            (identical(other.parentAgent, parentAgent) ||
                other.parentAgent == parentAgent) &&
            (identical(other.reportingStaff, reportingStaff) ||
                other.reportingStaff == reportingStaff) &&
            (identical(
                    other.unreadNotificationsCount, unreadNotificationsCount) ||
                other.unreadNotificationsCount == unreadNotificationsCount) &&
            (identical(other.pigmiEnabled, pigmiEnabled) ||
                other.pigmiEnabled == pigmiEnabled) &&
            (identical(other.isPigmiOnly, isPigmiOnly) ||
                other.isPigmiOnly == isPigmiOnly));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        agentId,
        memberCode,
        name,
        email,
        phone,
        status,
        rejectionReason,
        profileImageUrl,
        place,
        address,
        joiningDate,
        rank,
        branch,
        parentAgent,
        reportingStaff,
        unreadNotificationsCount,
        pigmiEnabled,
        isPigmiOnly
      ]);

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AgentUserImplCopyWith<_$AgentUserImpl> get copyWith =>
      __$$AgentUserImplCopyWithImpl<_$AgentUserImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AgentUserImplToJson(
      this,
    );
  }
}

abstract class _AgentUser extends AgentUser {
  const factory _AgentUser(
      {required final int id,
      required final String agentId,
      required final String memberCode,
      required final String name,
      required final String email,
      required final String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      required final AgentAccountStatus status,
      final String? rejectionReason,
      final String? profileImageUrl,
      final String? place,
      final String? address,
      required final DateTime joiningDate,
      required final AgentRankSummary rank,
      final BranchSummary? branch,
      final ParentAgentSummary? parentAgent,
      final ReportingStaffSummary? reportingStaff,
      final int unreadNotificationsCount,
      final bool pigmiEnabled,
      final bool isPigmiOnly}) = _$AgentUserImpl;
  const _AgentUser._() : super._();

  factory _AgentUser.fromJson(Map<String, dynamic> json) =
      _$AgentUserImpl.fromJson;

  @override
  int get id;
  @override
  String get agentId;
  @override
  String get memberCode;
  @override
  String get name;
  @override
  String get email;
  @override
  String get phone;
  @override
  @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
  AgentAccountStatus get status;
  @override
  String? get rejectionReason;
  @override
  String? get profileImageUrl;
  @override
  String? get place;
  @override
  String? get address;
  @override
  DateTime get joiningDate;
  @override
  AgentRankSummary get rank;

  /// `null` -> the agent is a **Free Field** (cross branch) agent.
  @override
  BranchSummary? get branch;
  @override
  ParentAgentSummary? get parentAgent;
  @override
  ReportingStaffSummary? get reportingStaff;
  @override
  int get unreadNotificationsCount;
  @override
  bool get pigmiEnabled;
  @override
  bool get isPigmiOnly;

  /// Create a copy of AgentUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AgentUserImplCopyWith<_$AgentUserImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ParentAgentSummary _$ParentAgentSummaryFromJson(Map<String, dynamic> json) {
  return _ParentAgentSummary.fromJson(json);
}

/// @nodoc
mixin _$ParentAgentSummary {
  int get id => throw _privateConstructorUsedError;
  String get agentId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get rankName => throw _privateConstructorUsedError;

  /// Serializes this ParentAgentSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ParentAgentSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ParentAgentSummaryCopyWith<ParentAgentSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ParentAgentSummaryCopyWith<$Res> {
  factory $ParentAgentSummaryCopyWith(
          ParentAgentSummary value, $Res Function(ParentAgentSummary) then) =
      _$ParentAgentSummaryCopyWithImpl<$Res, ParentAgentSummary>;
  @useResult
  $Res call(
      {int id, String agentId, String name, String? phone, String? rankName});
}

/// @nodoc
class _$ParentAgentSummaryCopyWithImpl<$Res, $Val extends ParentAgentSummary>
    implements $ParentAgentSummaryCopyWith<$Res> {
  _$ParentAgentSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ParentAgentSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? agentId = null,
    Object? name = null,
    Object? phone = freezed,
    Object? rankName = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      rankName: freezed == rankName
          ? _value.rankName
          : rankName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ParentAgentSummaryImplCopyWith<$Res>
    implements $ParentAgentSummaryCopyWith<$Res> {
  factory _$$ParentAgentSummaryImplCopyWith(_$ParentAgentSummaryImpl value,
          $Res Function(_$ParentAgentSummaryImpl) then) =
      __$$ParentAgentSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id, String agentId, String name, String? phone, String? rankName});
}

/// @nodoc
class __$$ParentAgentSummaryImplCopyWithImpl<$Res>
    extends _$ParentAgentSummaryCopyWithImpl<$Res, _$ParentAgentSummaryImpl>
    implements _$$ParentAgentSummaryImplCopyWith<$Res> {
  __$$ParentAgentSummaryImplCopyWithImpl(_$ParentAgentSummaryImpl _value,
      $Res Function(_$ParentAgentSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of ParentAgentSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? agentId = null,
    Object? name = null,
    Object? phone = freezed,
    Object? rankName = freezed,
  }) {
    return _then(_$ParentAgentSummaryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      agentId: null == agentId
          ? _value.agentId
          : agentId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      rankName: freezed == rankName
          ? _value.rankName
          : rankName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ParentAgentSummaryImpl implements _ParentAgentSummary {
  const _$ParentAgentSummaryImpl(
      {required this.id,
      required this.agentId,
      required this.name,
      this.phone,
      this.rankName});

  factory _$ParentAgentSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ParentAgentSummaryImplFromJson(json);

  @override
  final int id;
  @override
  final String agentId;
  @override
  final String name;
  @override
  final String? phone;
  @override
  final String? rankName;

  @override
  String toString() {
    return 'ParentAgentSummary(id: $id, agentId: $agentId, name: $name, phone: $phone, rankName: $rankName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParentAgentSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.agentId, agentId) || other.agentId == agentId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.rankName, rankName) ||
                other.rankName == rankName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, agentId, name, phone, rankName);

  /// Create a copy of ParentAgentSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ParentAgentSummaryImplCopyWith<_$ParentAgentSummaryImpl> get copyWith =>
      __$$ParentAgentSummaryImplCopyWithImpl<_$ParentAgentSummaryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ParentAgentSummaryImplToJson(
      this,
    );
  }
}

abstract class _ParentAgentSummary implements ParentAgentSummary {
  const factory _ParentAgentSummary(
      {required final int id,
      required final String agentId,
      required final String name,
      final String? phone,
      final String? rankName}) = _$ParentAgentSummaryImpl;

  factory _ParentAgentSummary.fromJson(Map<String, dynamic> json) =
      _$ParentAgentSummaryImpl.fromJson;

  @override
  int get id;
  @override
  String get agentId;
  @override
  String get name;
  @override
  String? get phone;
  @override
  String? get rankName;

  /// Create a copy of ParentAgentSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ParentAgentSummaryImplCopyWith<_$ParentAgentSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ReportingStaffSummary _$ReportingStaffSummaryFromJson(
    Map<String, dynamic> json) {
  return _ReportingStaffSummary.fromJson(json);
}

/// @nodoc
mixin _$ReportingStaffSummary {
  int get id => throw _privateConstructorUsedError;
  String get staffCode => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get designation => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get branchName => throw _privateConstructorUsedError;

  /// Serializes this ReportingStaffSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReportingStaffSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportingStaffSummaryCopyWith<ReportingStaffSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportingStaffSummaryCopyWith<$Res> {
  factory $ReportingStaffSummaryCopyWith(ReportingStaffSummary value,
          $Res Function(ReportingStaffSummary) then) =
      _$ReportingStaffSummaryCopyWithImpl<$Res, ReportingStaffSummary>;
  @useResult
  $Res call(
      {int id,
      String staffCode,
      String name,
      String? designation,
      String? phone,
      String? branchName});
}

/// @nodoc
class _$ReportingStaffSummaryCopyWithImpl<$Res,
        $Val extends ReportingStaffSummary>
    implements $ReportingStaffSummaryCopyWith<$Res> {
  _$ReportingStaffSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportingStaffSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? staffCode = null,
    Object? name = null,
    Object? designation = freezed,
    Object? phone = freezed,
    Object? branchName = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      staffCode: null == staffCode
          ? _value.staffCode
          : staffCode // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      designation: freezed == designation
          ? _value.designation
          : designation // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      branchName: freezed == branchName
          ? _value.branchName
          : branchName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReportingStaffSummaryImplCopyWith<$Res>
    implements $ReportingStaffSummaryCopyWith<$Res> {
  factory _$$ReportingStaffSummaryImplCopyWith(
          _$ReportingStaffSummaryImpl value,
          $Res Function(_$ReportingStaffSummaryImpl) then) =
      __$$ReportingStaffSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String staffCode,
      String name,
      String? designation,
      String? phone,
      String? branchName});
}

/// @nodoc
class __$$ReportingStaffSummaryImplCopyWithImpl<$Res>
    extends _$ReportingStaffSummaryCopyWithImpl<$Res,
        _$ReportingStaffSummaryImpl>
    implements _$$ReportingStaffSummaryImplCopyWith<$Res> {
  __$$ReportingStaffSummaryImplCopyWithImpl(_$ReportingStaffSummaryImpl _value,
      $Res Function(_$ReportingStaffSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReportingStaffSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? staffCode = null,
    Object? name = null,
    Object? designation = freezed,
    Object? phone = freezed,
    Object? branchName = freezed,
  }) {
    return _then(_$ReportingStaffSummaryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      staffCode: null == staffCode
          ? _value.staffCode
          : staffCode // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      designation: freezed == designation
          ? _value.designation
          : designation // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      branchName: freezed == branchName
          ? _value.branchName
          : branchName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportingStaffSummaryImpl implements _ReportingStaffSummary {
  const _$ReportingStaffSummaryImpl(
      {required this.id,
      required this.staffCode,
      required this.name,
      this.designation,
      this.phone,
      this.branchName});

  factory _$ReportingStaffSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportingStaffSummaryImplFromJson(json);

  @override
  final int id;
  @override
  final String staffCode;
  @override
  final String name;
  @override
  final String? designation;
  @override
  final String? phone;
  @override
  final String? branchName;

  @override
  String toString() {
    return 'ReportingStaffSummary(id: $id, staffCode: $staffCode, name: $name, designation: $designation, phone: $phone, branchName: $branchName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportingStaffSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.staffCode, staffCode) ||
                other.staffCode == staffCode) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.designation, designation) ||
                other.designation == designation) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.branchName, branchName) ||
                other.branchName == branchName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, staffCode, name, designation, phone, branchName);

  /// Create a copy of ReportingStaffSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportingStaffSummaryImplCopyWith<_$ReportingStaffSummaryImpl>
      get copyWith => __$$ReportingStaffSummaryImplCopyWithImpl<
          _$ReportingStaffSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportingStaffSummaryImplToJson(
      this,
    );
  }
}

abstract class _ReportingStaffSummary implements ReportingStaffSummary {
  const factory _ReportingStaffSummary(
      {required final int id,
      required final String staffCode,
      required final String name,
      final String? designation,
      final String? phone,
      final String? branchName}) = _$ReportingStaffSummaryImpl;

  factory _ReportingStaffSummary.fromJson(Map<String, dynamic> json) =
      _$ReportingStaffSummaryImpl.fromJson;

  @override
  int get id;
  @override
  String get staffCode;
  @override
  String get name;
  @override
  String? get designation;
  @override
  String? get phone;
  @override
  String? get branchName;

  /// Create a copy of ReportingStaffSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportingStaffSummaryImplCopyWith<_$ReportingStaffSummaryImpl>
      get copyWith => throw _privateConstructorUsedError;
}
