// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'downline_agent_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DownlineAgentModel _$DownlineAgentModelFromJson(Map<String, dynamic> json) {
  return _DownlineAgentModel.fromJson(json);
}

/// @nodoc
mixin _$DownlineAgentModel {
  int get id => throw _privateConstructorUsedError;
  int get parentAgentId => throw _privateConstructorUsedError;
  String get agentId => throw _privateConstructorUsedError;
  String get memberCode => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
  AgentAccountStatus get status => throw _privateConstructorUsedError;
  AgentRankSummary get rank => throw _privateConstructorUsedError;

  /// `null` -> the downline is a **Free Field** agent.
  BranchSummary? get branch => throw _privateConstructorUsedError;
  String? get place => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  DateTime get joiningDate => throw _privateConstructorUsedError;
  String? get profileImageUrl => throw _privateConstructorUsedError;
  int get totalLeadsCount => throw _privateConstructorUsedError;
  int get convertedLeadsCount => throw _privateConstructorUsedError;
  double get totalCollectionAmount => throw _privateConstructorUsedError;

  /// Serializes this DownlineAgentModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DownlineAgentModelCopyWith<DownlineAgentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DownlineAgentModelCopyWith<$Res> {
  factory $DownlineAgentModelCopyWith(
          DownlineAgentModel value, $Res Function(DownlineAgentModel) then) =
      _$DownlineAgentModelCopyWithImpl<$Res, DownlineAgentModel>;
  @useResult
  $Res call(
      {int id,
      int parentAgentId,
      String agentId,
      String memberCode,
      String name,
      String email,
      String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      AgentAccountStatus status,
      AgentRankSummary rank,
      BranchSummary? branch,
      String? place,
      String? address,
      DateTime joiningDate,
      String? profileImageUrl,
      int totalLeadsCount,
      int convertedLeadsCount,
      double totalCollectionAmount});

  $AgentRankSummaryCopyWith<$Res> get rank;
  $BranchSummaryCopyWith<$Res>? get branch;
}

/// @nodoc
class _$DownlineAgentModelCopyWithImpl<$Res, $Val extends DownlineAgentModel>
    implements $DownlineAgentModelCopyWith<$Res> {
  _$DownlineAgentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentAgentId = null,
    Object? agentId = null,
    Object? memberCode = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? status = null,
    Object? rank = null,
    Object? branch = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? profileImageUrl = freezed,
    Object? totalLeadsCount = null,
    Object? convertedLeadsCount = null,
    Object? totalCollectionAmount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      parentAgentId: null == parentAgentId
          ? _value.parentAgentId
          : parentAgentId // ignore: cast_nullable_to_non_nullable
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
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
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
      profileImageUrl: freezed == profileImageUrl
          ? _value.profileImageUrl
          : profileImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      totalLeadsCount: null == totalLeadsCount
          ? _value.totalLeadsCount
          : totalLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      convertedLeadsCount: null == convertedLeadsCount
          ? _value.convertedLeadsCount
          : convertedLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalCollectionAmount: null == totalCollectionAmount
          ? _value.totalCollectionAmount
          : totalCollectionAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AgentRankSummaryCopyWith<$Res> get rank {
    return $AgentRankSummaryCopyWith<$Res>(_value.rank, (value) {
      return _then(_value.copyWith(rank: value) as $Val);
    });
  }

  /// Create a copy of DownlineAgentModel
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
}

/// @nodoc
abstract class _$$DownlineAgentModelImplCopyWith<$Res>
    implements $DownlineAgentModelCopyWith<$Res> {
  factory _$$DownlineAgentModelImplCopyWith(_$DownlineAgentModelImpl value,
          $Res Function(_$DownlineAgentModelImpl) then) =
      __$$DownlineAgentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int parentAgentId,
      String agentId,
      String memberCode,
      String name,
      String email,
      String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      AgentAccountStatus status,
      AgentRankSummary rank,
      BranchSummary? branch,
      String? place,
      String? address,
      DateTime joiningDate,
      String? profileImageUrl,
      int totalLeadsCount,
      int convertedLeadsCount,
      double totalCollectionAmount});

  @override
  $AgentRankSummaryCopyWith<$Res> get rank;
  @override
  $BranchSummaryCopyWith<$Res>? get branch;
}

/// @nodoc
class __$$DownlineAgentModelImplCopyWithImpl<$Res>
    extends _$DownlineAgentModelCopyWithImpl<$Res, _$DownlineAgentModelImpl>
    implements _$$DownlineAgentModelImplCopyWith<$Res> {
  __$$DownlineAgentModelImplCopyWithImpl(_$DownlineAgentModelImpl _value,
      $Res Function(_$DownlineAgentModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentAgentId = null,
    Object? agentId = null,
    Object? memberCode = null,
    Object? name = null,
    Object? email = null,
    Object? phone = null,
    Object? status = null,
    Object? rank = null,
    Object? branch = freezed,
    Object? place = freezed,
    Object? address = freezed,
    Object? joiningDate = null,
    Object? profileImageUrl = freezed,
    Object? totalLeadsCount = null,
    Object? convertedLeadsCount = null,
    Object? totalCollectionAmount = null,
  }) {
    return _then(_$DownlineAgentModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      parentAgentId: null == parentAgentId
          ? _value.parentAgentId
          : parentAgentId // ignore: cast_nullable_to_non_nullable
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
      rank: null == rank
          ? _value.rank
          : rank // ignore: cast_nullable_to_non_nullable
              as AgentRankSummary,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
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
      profileImageUrl: freezed == profileImageUrl
          ? _value.profileImageUrl
          : profileImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      totalLeadsCount: null == totalLeadsCount
          ? _value.totalLeadsCount
          : totalLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      convertedLeadsCount: null == convertedLeadsCount
          ? _value.convertedLeadsCount
          : convertedLeadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalCollectionAmount: null == totalCollectionAmount
          ? _value.totalCollectionAmount
          : totalCollectionAmount // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DownlineAgentModelImpl extends _DownlineAgentModel {
  const _$DownlineAgentModelImpl(
      {required this.id,
      required this.parentAgentId,
      required this.agentId,
      required this.memberCode,
      required this.name,
      required this.email,
      required this.phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      required this.status,
      required this.rank,
      this.branch,
      this.place,
      this.address,
      required this.joiningDate,
      this.profileImageUrl,
      this.totalLeadsCount = 0,
      this.convertedLeadsCount = 0,
      this.totalCollectionAmount = 0.0})
      : super._();

  factory _$DownlineAgentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DownlineAgentModelImplFromJson(json);

  @override
  final int id;
  @override
  final int parentAgentId;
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
  final AgentRankSummary rank;

  /// `null` -> the downline is a **Free Field** agent.
  @override
  final BranchSummary? branch;
  @override
  final String? place;
  @override
  final String? address;
  @override
  final DateTime joiningDate;
  @override
  final String? profileImageUrl;
  @override
  @JsonKey()
  final int totalLeadsCount;
  @override
  @JsonKey()
  final int convertedLeadsCount;
  @override
  @JsonKey()
  final double totalCollectionAmount;

  @override
  String toString() {
    return 'DownlineAgentModel(id: $id, parentAgentId: $parentAgentId, agentId: $agentId, memberCode: $memberCode, name: $name, email: $email, phone: $phone, status: $status, rank: $rank, branch: $branch, place: $place, address: $address, joiningDate: $joiningDate, profileImageUrl: $profileImageUrl, totalLeadsCount: $totalLeadsCount, convertedLeadsCount: $convertedLeadsCount, totalCollectionAmount: $totalCollectionAmount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DownlineAgentModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.parentAgentId, parentAgentId) ||
                other.parentAgentId == parentAgentId) &&
            (identical(other.agentId, agentId) || other.agentId == agentId) &&
            (identical(other.memberCode, memberCode) ||
                other.memberCode == memberCode) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.rank, rank) || other.rank == rank) &&
            (identical(other.branch, branch) || other.branch == branch) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.joiningDate, joiningDate) ||
                other.joiningDate == joiningDate) &&
            (identical(other.profileImageUrl, profileImageUrl) ||
                other.profileImageUrl == profileImageUrl) &&
            (identical(other.totalLeadsCount, totalLeadsCount) ||
                other.totalLeadsCount == totalLeadsCount) &&
            (identical(other.convertedLeadsCount, convertedLeadsCount) ||
                other.convertedLeadsCount == convertedLeadsCount) &&
            (identical(other.totalCollectionAmount, totalCollectionAmount) ||
                other.totalCollectionAmount == totalCollectionAmount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      parentAgentId,
      agentId,
      memberCode,
      name,
      email,
      phone,
      status,
      rank,
      branch,
      place,
      address,
      joiningDate,
      profileImageUrl,
      totalLeadsCount,
      convertedLeadsCount,
      totalCollectionAmount);

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DownlineAgentModelImplCopyWith<_$DownlineAgentModelImpl> get copyWith =>
      __$$DownlineAgentModelImplCopyWithImpl<_$DownlineAgentModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DownlineAgentModelImplToJson(
      this,
    );
  }
}

abstract class _DownlineAgentModel extends DownlineAgentModel {
  const factory _DownlineAgentModel(
      {required final int id,
      required final int parentAgentId,
      required final String agentId,
      required final String memberCode,
      required final String name,
      required final String email,
      required final String phone,
      @JsonKey(unknownEnumValue: AgentAccountStatus.inactive)
      required final AgentAccountStatus status,
      required final AgentRankSummary rank,
      final BranchSummary? branch,
      final String? place,
      final String? address,
      required final DateTime joiningDate,
      final String? profileImageUrl,
      final int totalLeadsCount,
      final int convertedLeadsCount,
      final double totalCollectionAmount}) = _$DownlineAgentModelImpl;
  const _DownlineAgentModel._() : super._();

  factory _DownlineAgentModel.fromJson(Map<String, dynamic> json) =
      _$DownlineAgentModelImpl.fromJson;

  @override
  int get id;
  @override
  int get parentAgentId;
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
  AgentRankSummary get rank;

  /// `null` -> the downline is a **Free Field** agent.
  @override
  BranchSummary? get branch;
  @override
  String? get place;
  @override
  String? get address;
  @override
  DateTime get joiningDate;
  @override
  String? get profileImageUrl;
  @override
  int get totalLeadsCount;
  @override
  int get convertedLeadsCount;
  @override
  double get totalCollectionAmount;

  /// Create a copy of DownlineAgentModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DownlineAgentModelImplCopyWith<_$DownlineAgentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
