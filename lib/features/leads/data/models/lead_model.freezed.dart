// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lead_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ConvertedCustomerSummary _$ConvertedCustomerSummaryFromJson(
    Map<String, dynamic> json) {
  return _ConvertedCustomerSummary.fromJson(json);
}

/// @nodoc
mixin _$ConvertedCustomerSummary {
  int get customerId => throw _privateConstructorUsedError;
  String get customerCode => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get mobile => throw _privateConstructorUsedError;
  DateTime? get kycVerifiedAt => throw _privateConstructorUsedError;

  /// Serializes this ConvertedCustomerSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConvertedCustomerSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConvertedCustomerSummaryCopyWith<ConvertedCustomerSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConvertedCustomerSummaryCopyWith<$Res> {
  factory $ConvertedCustomerSummaryCopyWith(ConvertedCustomerSummary value,
          $Res Function(ConvertedCustomerSummary) then) =
      _$ConvertedCustomerSummaryCopyWithImpl<$Res, ConvertedCustomerSummary>;
  @useResult
  $Res call(
      {int customerId,
      String customerCode,
      String name,
      String mobile,
      DateTime? kycVerifiedAt});
}

/// @nodoc
class _$ConvertedCustomerSummaryCopyWithImpl<$Res,
        $Val extends ConvertedCustomerSummary>
    implements $ConvertedCustomerSummaryCopyWith<$Res> {
  _$ConvertedCustomerSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConvertedCustomerSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? customerId = null,
    Object? customerCode = null,
    Object? name = null,
    Object? mobile = null,
    Object? kycVerifiedAt = freezed,
  }) {
    return _then(_value.copyWith(
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      customerCode: null == customerCode
          ? _value.customerCode
          : customerCode // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      kycVerifiedAt: freezed == kycVerifiedAt
          ? _value.kycVerifiedAt
          : kycVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ConvertedCustomerSummaryImplCopyWith<$Res>
    implements $ConvertedCustomerSummaryCopyWith<$Res> {
  factory _$$ConvertedCustomerSummaryImplCopyWith(
          _$ConvertedCustomerSummaryImpl value,
          $Res Function(_$ConvertedCustomerSummaryImpl) then) =
      __$$ConvertedCustomerSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int customerId,
      String customerCode,
      String name,
      String mobile,
      DateTime? kycVerifiedAt});
}

/// @nodoc
class __$$ConvertedCustomerSummaryImplCopyWithImpl<$Res>
    extends _$ConvertedCustomerSummaryCopyWithImpl<$Res,
        _$ConvertedCustomerSummaryImpl>
    implements _$$ConvertedCustomerSummaryImplCopyWith<$Res> {
  __$$ConvertedCustomerSummaryImplCopyWithImpl(
      _$ConvertedCustomerSummaryImpl _value,
      $Res Function(_$ConvertedCustomerSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of ConvertedCustomerSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? customerId = null,
    Object? customerCode = null,
    Object? name = null,
    Object? mobile = null,
    Object? kycVerifiedAt = freezed,
  }) {
    return _then(_$ConvertedCustomerSummaryImpl(
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      customerCode: null == customerCode
          ? _value.customerCode
          : customerCode // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      kycVerifiedAt: freezed == kycVerifiedAt
          ? _value.kycVerifiedAt
          : kycVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ConvertedCustomerSummaryImpl implements _ConvertedCustomerSummary {
  const _$ConvertedCustomerSummaryImpl(
      {required this.customerId,
      required this.customerCode,
      required this.name,
      required this.mobile,
      this.kycVerifiedAt});

  factory _$ConvertedCustomerSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConvertedCustomerSummaryImplFromJson(json);

  @override
  final int customerId;
  @override
  final String customerCode;
  @override
  final String name;
  @override
  final String mobile;
  @override
  final DateTime? kycVerifiedAt;

  @override
  String toString() {
    return 'ConvertedCustomerSummary(customerId: $customerId, customerCode: $customerCode, name: $name, mobile: $mobile, kycVerifiedAt: $kycVerifiedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConvertedCustomerSummaryImpl &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.customerCode, customerCode) ||
                other.customerCode == customerCode) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.mobile, mobile) || other.mobile == mobile) &&
            (identical(other.kycVerifiedAt, kycVerifiedAt) ||
                other.kycVerifiedAt == kycVerifiedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, customerId, customerCode, name, mobile, kycVerifiedAt);

  /// Create a copy of ConvertedCustomerSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConvertedCustomerSummaryImplCopyWith<_$ConvertedCustomerSummaryImpl>
      get copyWith => __$$ConvertedCustomerSummaryImplCopyWithImpl<
          _$ConvertedCustomerSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ConvertedCustomerSummaryImplToJson(
      this,
    );
  }
}

abstract class _ConvertedCustomerSummary implements ConvertedCustomerSummary {
  const factory _ConvertedCustomerSummary(
      {required final int customerId,
      required final String customerCode,
      required final String name,
      required final String mobile,
      final DateTime? kycVerifiedAt}) = _$ConvertedCustomerSummaryImpl;

  factory _ConvertedCustomerSummary.fromJson(Map<String, dynamic> json) =
      _$ConvertedCustomerSummaryImpl.fromJson;

  @override
  int get customerId;
  @override
  String get customerCode;
  @override
  String get name;
  @override
  String get mobile;
  @override
  DateTime? get kycVerifiedAt;

  /// Create a copy of ConvertedCustomerSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConvertedCustomerSummaryImplCopyWith<_$ConvertedCustomerSummaryImpl>
      get copyWith => throw _privateConstructorUsedError;
}

LinkedDepositSummary _$LinkedDepositSummaryFromJson(Map<String, dynamic> json) {
  return _LinkedDepositSummary.fromJson(json);
}

/// @nodoc
mixin _$LinkedDepositSummary {
  int get depositId => throw _privateConstructorUsedError;
  String get depositNumber => throw _privateConstructorUsedError;
  String get schemeName => throw _privateConstructorUsedError;

  /// `RD` | `FD`
  String get schemeType => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String? get status => throw _privateConstructorUsedError;
  DateTime? get openedAt => throw _privateConstructorUsedError;
  DateTime? get maturityDate => throw _privateConstructorUsedError;

  /// Serializes this LinkedDepositSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LinkedDepositSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LinkedDepositSummaryCopyWith<LinkedDepositSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LinkedDepositSummaryCopyWith<$Res> {
  factory $LinkedDepositSummaryCopyWith(LinkedDepositSummary value,
          $Res Function(LinkedDepositSummary) then) =
      _$LinkedDepositSummaryCopyWithImpl<$Res, LinkedDepositSummary>;
  @useResult
  $Res call(
      {int depositId,
      String depositNumber,
      String schemeName,
      String schemeType,
      double amount,
      String? status,
      DateTime? openedAt,
      DateTime? maturityDate});
}

/// @nodoc
class _$LinkedDepositSummaryCopyWithImpl<$Res,
        $Val extends LinkedDepositSummary>
    implements $LinkedDepositSummaryCopyWith<$Res> {
  _$LinkedDepositSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LinkedDepositSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? depositId = null,
    Object? depositNumber = null,
    Object? schemeName = null,
    Object? schemeType = null,
    Object? amount = null,
    Object? status = freezed,
    Object? openedAt = freezed,
    Object? maturityDate = freezed,
  }) {
    return _then(_value.copyWith(
      depositId: null == depositId
          ? _value.depositId
          : depositId // ignore: cast_nullable_to_non_nullable
              as int,
      depositNumber: null == depositNumber
          ? _value.depositNumber
          : depositNumber // ignore: cast_nullable_to_non_nullable
              as String,
      schemeName: null == schemeName
          ? _value.schemeName
          : schemeName // ignore: cast_nullable_to_non_nullable
              as String,
      schemeType: null == schemeType
          ? _value.schemeType
          : schemeType // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      openedAt: freezed == openedAt
          ? _value.openedAt
          : openedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      maturityDate: freezed == maturityDate
          ? _value.maturityDate
          : maturityDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LinkedDepositSummaryImplCopyWith<$Res>
    implements $LinkedDepositSummaryCopyWith<$Res> {
  factory _$$LinkedDepositSummaryImplCopyWith(_$LinkedDepositSummaryImpl value,
          $Res Function(_$LinkedDepositSummaryImpl) then) =
      __$$LinkedDepositSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int depositId,
      String depositNumber,
      String schemeName,
      String schemeType,
      double amount,
      String? status,
      DateTime? openedAt,
      DateTime? maturityDate});
}

/// @nodoc
class __$$LinkedDepositSummaryImplCopyWithImpl<$Res>
    extends _$LinkedDepositSummaryCopyWithImpl<$Res, _$LinkedDepositSummaryImpl>
    implements _$$LinkedDepositSummaryImplCopyWith<$Res> {
  __$$LinkedDepositSummaryImplCopyWithImpl(_$LinkedDepositSummaryImpl _value,
      $Res Function(_$LinkedDepositSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of LinkedDepositSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? depositId = null,
    Object? depositNumber = null,
    Object? schemeName = null,
    Object? schemeType = null,
    Object? amount = null,
    Object? status = freezed,
    Object? openedAt = freezed,
    Object? maturityDate = freezed,
  }) {
    return _then(_$LinkedDepositSummaryImpl(
      depositId: null == depositId
          ? _value.depositId
          : depositId // ignore: cast_nullable_to_non_nullable
              as int,
      depositNumber: null == depositNumber
          ? _value.depositNumber
          : depositNumber // ignore: cast_nullable_to_non_nullable
              as String,
      schemeName: null == schemeName
          ? _value.schemeName
          : schemeName // ignore: cast_nullable_to_non_nullable
              as String,
      schemeType: null == schemeType
          ? _value.schemeType
          : schemeType // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      openedAt: freezed == openedAt
          ? _value.openedAt
          : openedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      maturityDate: freezed == maturityDate
          ? _value.maturityDate
          : maturityDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LinkedDepositSummaryImpl extends _LinkedDepositSummary {
  const _$LinkedDepositSummaryImpl(
      {required this.depositId,
      required this.depositNumber,
      required this.schemeName,
      required this.schemeType,
      required this.amount,
      this.status,
      this.openedAt,
      this.maturityDate})
      : super._();

  factory _$LinkedDepositSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$LinkedDepositSummaryImplFromJson(json);

  @override
  final int depositId;
  @override
  final String depositNumber;
  @override
  final String schemeName;

  /// `RD` | `FD`
  @override
  final String schemeType;
  @override
  final double amount;
  @override
  final String? status;
  @override
  final DateTime? openedAt;
  @override
  final DateTime? maturityDate;

  @override
  String toString() {
    return 'LinkedDepositSummary(depositId: $depositId, depositNumber: $depositNumber, schemeName: $schemeName, schemeType: $schemeType, amount: $amount, status: $status, openedAt: $openedAt, maturityDate: $maturityDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LinkedDepositSummaryImpl &&
            (identical(other.depositId, depositId) ||
                other.depositId == depositId) &&
            (identical(other.depositNumber, depositNumber) ||
                other.depositNumber == depositNumber) &&
            (identical(other.schemeName, schemeName) ||
                other.schemeName == schemeName) &&
            (identical(other.schemeType, schemeType) ||
                other.schemeType == schemeType) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.openedAt, openedAt) ||
                other.openedAt == openedAt) &&
            (identical(other.maturityDate, maturityDate) ||
                other.maturityDate == maturityDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, depositId, depositNumber,
      schemeName, schemeType, amount, status, openedAt, maturityDate);

  /// Create a copy of LinkedDepositSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LinkedDepositSummaryImplCopyWith<_$LinkedDepositSummaryImpl>
      get copyWith =>
          __$$LinkedDepositSummaryImplCopyWithImpl<_$LinkedDepositSummaryImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LinkedDepositSummaryImplToJson(
      this,
    );
  }
}

abstract class _LinkedDepositSummary extends LinkedDepositSummary {
  const factory _LinkedDepositSummary(
      {required final int depositId,
      required final String depositNumber,
      required final String schemeName,
      required final String schemeType,
      required final double amount,
      final String? status,
      final DateTime? openedAt,
      final DateTime? maturityDate}) = _$LinkedDepositSummaryImpl;
  const _LinkedDepositSummary._() : super._();

  factory _LinkedDepositSummary.fromJson(Map<String, dynamic> json) =
      _$LinkedDepositSummaryImpl.fromJson;

  @override
  int get depositId;
  @override
  String get depositNumber;
  @override
  String get schemeName;

  /// `RD` | `FD`
  @override
  String get schemeType;
  @override
  double get amount;
  @override
  String? get status;
  @override
  DateTime? get openedAt;
  @override
  DateTime? get maturityDate;

  /// Create a copy of LinkedDepositSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LinkedDepositSummaryImplCopyWith<_$LinkedDepositSummaryImpl>
      get copyWith => throw _privateConstructorUsedError;
}

LeadModel _$LeadModelFromJson(Map<String, dynamic> json) {
  return _LeadModel.fromJson(json);
}

/// @nodoc
mixin _$LeadModel {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get mobile => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  BranchSummary? get branch => throw _privateConstructorUsedError;
  DepositSchemeSummary? get interestedScheme =>
      throw _privateConstructorUsedError;
  double get expectedAmount => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  LeadStatus get status => throw _privateConstructorUsedError;
  DateTime? get followUpDate => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  ConvertedCustomerSummary? get convertedCustomer =>
      throw _privateConstructorUsedError;
  List<LinkedDepositSummary> get deposits => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this LeadModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LeadModelCopyWith<LeadModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LeadModelCopyWith<$Res> {
  factory $LeadModelCopyWith(LeadModel value, $Res Function(LeadModel) then) =
      _$LeadModelCopyWithImpl<$Res, LeadModel>;
  @useResult
  $Res call(
      {int id,
      String name,
      String mobile,
      String? email,
      String? address,
      BranchSummary? branch,
      DepositSchemeSummary? interestedScheme,
      double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) LeadStatus status,
      DateTime? followUpDate,
      String? notes,
      ConvertedCustomerSummary? convertedCustomer,
      List<LinkedDepositSummary> deposits,
      DateTime createdAt});

  $BranchSummaryCopyWith<$Res>? get branch;
  $DepositSchemeSummaryCopyWith<$Res>? get interestedScheme;
  $ConvertedCustomerSummaryCopyWith<$Res>? get convertedCustomer;
}

/// @nodoc
class _$LeadModelCopyWithImpl<$Res, $Val extends LeadModel>
    implements $LeadModelCopyWith<$Res> {
  _$LeadModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? mobile = null,
    Object? email = freezed,
    Object? address = freezed,
    Object? branch = freezed,
    Object? interestedScheme = freezed,
    Object? expectedAmount = null,
    Object? status = null,
    Object? followUpDate = freezed,
    Object? notes = freezed,
    Object? convertedCustomer = freezed,
    Object? deposits = null,
    Object? createdAt = null,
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
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
      interestedScheme: freezed == interestedScheme
          ? _value.interestedScheme
          : interestedScheme // ignore: cast_nullable_to_non_nullable
              as DepositSchemeSummary?,
      expectedAmount: null == expectedAmount
          ? _value.expectedAmount
          : expectedAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus,
      followUpDate: freezed == followUpDate
          ? _value.followUpDate
          : followUpDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      convertedCustomer: freezed == convertedCustomer
          ? _value.convertedCustomer
          : convertedCustomer // ignore: cast_nullable_to_non_nullable
              as ConvertedCustomerSummary?,
      deposits: null == deposits
          ? _value.deposits
          : deposits // ignore: cast_nullable_to_non_nullable
              as List<LinkedDepositSummary>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }

  /// Create a copy of LeadModel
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

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DepositSchemeSummaryCopyWith<$Res>? get interestedScheme {
    if (_value.interestedScheme == null) {
      return null;
    }

    return $DepositSchemeSummaryCopyWith<$Res>(_value.interestedScheme!,
        (value) {
      return _then(_value.copyWith(interestedScheme: value) as $Val);
    });
  }

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ConvertedCustomerSummaryCopyWith<$Res>? get convertedCustomer {
    if (_value.convertedCustomer == null) {
      return null;
    }

    return $ConvertedCustomerSummaryCopyWith<$Res>(_value.convertedCustomer!,
        (value) {
      return _then(_value.copyWith(convertedCustomer: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$LeadModelImplCopyWith<$Res>
    implements $LeadModelCopyWith<$Res> {
  factory _$$LeadModelImplCopyWith(
          _$LeadModelImpl value, $Res Function(_$LeadModelImpl) then) =
      __$$LeadModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String mobile,
      String? email,
      String? address,
      BranchSummary? branch,
      DepositSchemeSummary? interestedScheme,
      double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) LeadStatus status,
      DateTime? followUpDate,
      String? notes,
      ConvertedCustomerSummary? convertedCustomer,
      List<LinkedDepositSummary> deposits,
      DateTime createdAt});

  @override
  $BranchSummaryCopyWith<$Res>? get branch;
  @override
  $DepositSchemeSummaryCopyWith<$Res>? get interestedScheme;
  @override
  $ConvertedCustomerSummaryCopyWith<$Res>? get convertedCustomer;
}

/// @nodoc
class __$$LeadModelImplCopyWithImpl<$Res>
    extends _$LeadModelCopyWithImpl<$Res, _$LeadModelImpl>
    implements _$$LeadModelImplCopyWith<$Res> {
  __$$LeadModelImplCopyWithImpl(
      _$LeadModelImpl _value, $Res Function(_$LeadModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? mobile = null,
    Object? email = freezed,
    Object? address = freezed,
    Object? branch = freezed,
    Object? interestedScheme = freezed,
    Object? expectedAmount = null,
    Object? status = null,
    Object? followUpDate = freezed,
    Object? notes = freezed,
    Object? convertedCustomer = freezed,
    Object? deposits = null,
    Object? createdAt = null,
  }) {
    return _then(_$LeadModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      branch: freezed == branch
          ? _value.branch
          : branch // ignore: cast_nullable_to_non_nullable
              as BranchSummary?,
      interestedScheme: freezed == interestedScheme
          ? _value.interestedScheme
          : interestedScheme // ignore: cast_nullable_to_non_nullable
              as DepositSchemeSummary?,
      expectedAmount: null == expectedAmount
          ? _value.expectedAmount
          : expectedAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus,
      followUpDate: freezed == followUpDate
          ? _value.followUpDate
          : followUpDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      convertedCustomer: freezed == convertedCustomer
          ? _value.convertedCustomer
          : convertedCustomer // ignore: cast_nullable_to_non_nullable
              as ConvertedCustomerSummary?,
      deposits: null == deposits
          ? _value._deposits
          : deposits // ignore: cast_nullable_to_non_nullable
              as List<LinkedDepositSummary>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LeadModelImpl extends _LeadModel {
  const _$LeadModelImpl(
      {required this.id,
      required this.name,
      required this.mobile,
      this.email,
      this.address,
      this.branch,
      this.interestedScheme,
      this.expectedAmount = 0.0,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) required this.status,
      this.followUpDate,
      this.notes,
      this.convertedCustomer,
      final List<LinkedDepositSummary> deposits =
          const <LinkedDepositSummary>[],
      required this.createdAt})
      : _deposits = deposits,
        super._();

  factory _$LeadModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$LeadModelImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String mobile;
  @override
  final String? email;
  @override
  final String? address;
  @override
  final BranchSummary? branch;
  @override
  final DepositSchemeSummary? interestedScheme;
  @override
  @JsonKey()
  final double expectedAmount;
  @override
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  final LeadStatus status;
  @override
  final DateTime? followUpDate;
  @override
  final String? notes;
  @override
  final ConvertedCustomerSummary? convertedCustomer;
  final List<LinkedDepositSummary> _deposits;
  @override
  @JsonKey()
  List<LinkedDepositSummary> get deposits {
    if (_deposits is EqualUnmodifiableListView) return _deposits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_deposits);
  }

  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'LeadModel(id: $id, name: $name, mobile: $mobile, email: $email, address: $address, branch: $branch, interestedScheme: $interestedScheme, expectedAmount: $expectedAmount, status: $status, followUpDate: $followUpDate, notes: $notes, convertedCustomer: $convertedCustomer, deposits: $deposits, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LeadModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.mobile, mobile) || other.mobile == mobile) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.branch, branch) || other.branch == branch) &&
            (identical(other.interestedScheme, interestedScheme) ||
                other.interestedScheme == interestedScheme) &&
            (identical(other.expectedAmount, expectedAmount) ||
                other.expectedAmount == expectedAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.followUpDate, followUpDate) ||
                other.followUpDate == followUpDate) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.convertedCustomer, convertedCustomer) ||
                other.convertedCustomer == convertedCustomer) &&
            const DeepCollectionEquality().equals(other._deposits, _deposits) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      mobile,
      email,
      address,
      branch,
      interestedScheme,
      expectedAmount,
      status,
      followUpDate,
      notes,
      convertedCustomer,
      const DeepCollectionEquality().hash(_deposits),
      createdAt);

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LeadModelImplCopyWith<_$LeadModelImpl> get copyWith =>
      __$$LeadModelImplCopyWithImpl<_$LeadModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LeadModelImplToJson(
      this,
    );
  }
}

abstract class _LeadModel extends LeadModel {
  const factory _LeadModel(
      {required final int id,
      required final String name,
      required final String mobile,
      final String? email,
      final String? address,
      final BranchSummary? branch,
      final DepositSchemeSummary? interestedScheme,
      final double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead)
      required final LeadStatus status,
      final DateTime? followUpDate,
      final String? notes,
      final ConvertedCustomerSummary? convertedCustomer,
      final List<LinkedDepositSummary> deposits,
      required final DateTime createdAt}) = _$LeadModelImpl;
  const _LeadModel._() : super._();

  factory _LeadModel.fromJson(Map<String, dynamic> json) =
      _$LeadModelImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get mobile;
  @override
  String? get email;
  @override
  String? get address;
  @override
  BranchSummary? get branch;
  @override
  DepositSchemeSummary? get interestedScheme;
  @override
  double get expectedAmount;
  @override
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  LeadStatus get status;
  @override
  DateTime? get followUpDate;
  @override
  String? get notes;
  @override
  ConvertedCustomerSummary? get convertedCustomer;
  @override
  List<LinkedDepositSummary> get deposits;
  @override
  DateTime get createdAt;

  /// Create a copy of LeadModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LeadModelImplCopyWith<_$LeadModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

LeadFormInput _$LeadFormInputFromJson(Map<String, dynamic> json) {
  return _LeadFormInput.fromJson(json);
}

/// @nodoc
mixin _$LeadFormInput {
  String? get name => throw _privateConstructorUsedError;
  String? get mobile => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  int? get branchId => throw _privateConstructorUsedError;
  int? get interestedSchemeId => throw _privateConstructorUsedError;
  double get expectedAmount => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  LeadStatus get status => throw _privateConstructorUsedError;
  DateTime? get followUpDate => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this LeadFormInput to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LeadFormInput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LeadFormInputCopyWith<LeadFormInput> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LeadFormInputCopyWith<$Res> {
  factory $LeadFormInputCopyWith(
          LeadFormInput value, $Res Function(LeadFormInput) then) =
      _$LeadFormInputCopyWithImpl<$Res, LeadFormInput>;
  @useResult
  $Res call(
      {String? name,
      String? mobile,
      String? email,
      String? address,
      int? branchId,
      int? interestedSchemeId,
      double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) LeadStatus status,
      DateTime? followUpDate,
      String? notes});
}

/// @nodoc
class _$LeadFormInputCopyWithImpl<$Res, $Val extends LeadFormInput>
    implements $LeadFormInputCopyWith<$Res> {
  _$LeadFormInputCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LeadFormInput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = freezed,
    Object? mobile = freezed,
    Object? email = freezed,
    Object? address = freezed,
    Object? branchId = freezed,
    Object? interestedSchemeId = freezed,
    Object? expectedAmount = null,
    Object? status = null,
    Object? followUpDate = freezed,
    Object? notes = freezed,
  }) {
    return _then(_value.copyWith(
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      mobile: freezed == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      interestedSchemeId: freezed == interestedSchemeId
          ? _value.interestedSchemeId
          : interestedSchemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      expectedAmount: null == expectedAmount
          ? _value.expectedAmount
          : expectedAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus,
      followUpDate: freezed == followUpDate
          ? _value.followUpDate
          : followUpDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LeadFormInputImplCopyWith<$Res>
    implements $LeadFormInputCopyWith<$Res> {
  factory _$$LeadFormInputImplCopyWith(
          _$LeadFormInputImpl value, $Res Function(_$LeadFormInputImpl) then) =
      __$$LeadFormInputImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? name,
      String? mobile,
      String? email,
      String? address,
      int? branchId,
      int? interestedSchemeId,
      double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) LeadStatus status,
      DateTime? followUpDate,
      String? notes});
}

/// @nodoc
class __$$LeadFormInputImplCopyWithImpl<$Res>
    extends _$LeadFormInputCopyWithImpl<$Res, _$LeadFormInputImpl>
    implements _$$LeadFormInputImplCopyWith<$Res> {
  __$$LeadFormInputImplCopyWithImpl(
      _$LeadFormInputImpl _value, $Res Function(_$LeadFormInputImpl) _then)
      : super(_value, _then);

  /// Create a copy of LeadFormInput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = freezed,
    Object? mobile = freezed,
    Object? email = freezed,
    Object? address = freezed,
    Object? branchId = freezed,
    Object? interestedSchemeId = freezed,
    Object? expectedAmount = null,
    Object? status = null,
    Object? followUpDate = freezed,
    Object? notes = freezed,
  }) {
    return _then(_$LeadFormInputImpl(
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      mobile: freezed == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      branchId: freezed == branchId
          ? _value.branchId
          : branchId // ignore: cast_nullable_to_non_nullable
              as int?,
      interestedSchemeId: freezed == interestedSchemeId
          ? _value.interestedSchemeId
          : interestedSchemeId // ignore: cast_nullable_to_non_nullable
              as int?,
      expectedAmount: null == expectedAmount
          ? _value.expectedAmount
          : expectedAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as LeadStatus,
      followUpDate: freezed == followUpDate
          ? _value.followUpDate
          : followUpDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LeadFormInputImpl implements _LeadFormInput {
  const _$LeadFormInputImpl(
      {this.name,
      this.mobile,
      this.email,
      this.address,
      this.branchId,
      this.interestedSchemeId,
      this.expectedAmount = 0.0,
      @JsonKey(unknownEnumValue: LeadStatus.newLead)
      this.status = LeadStatus.newLead,
      this.followUpDate,
      this.notes});

  factory _$LeadFormInputImpl.fromJson(Map<String, dynamic> json) =>
      _$$LeadFormInputImplFromJson(json);

  @override
  final String? name;
  @override
  final String? mobile;
  @override
  final String? email;
  @override
  final String? address;
  @override
  final int? branchId;
  @override
  final int? interestedSchemeId;
  @override
  @JsonKey()
  final double expectedAmount;
  @override
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  final LeadStatus status;
  @override
  final DateTime? followUpDate;
  @override
  final String? notes;

  @override
  String toString() {
    return 'LeadFormInput(name: $name, mobile: $mobile, email: $email, address: $address, branchId: $branchId, interestedSchemeId: $interestedSchemeId, expectedAmount: $expectedAmount, status: $status, followUpDate: $followUpDate, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LeadFormInputImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.mobile, mobile) || other.mobile == mobile) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.branchId, branchId) ||
                other.branchId == branchId) &&
            (identical(other.interestedSchemeId, interestedSchemeId) ||
                other.interestedSchemeId == interestedSchemeId) &&
            (identical(other.expectedAmount, expectedAmount) ||
                other.expectedAmount == expectedAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.followUpDate, followUpDate) ||
                other.followUpDate == followUpDate) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      name,
      mobile,
      email,
      address,
      branchId,
      interestedSchemeId,
      expectedAmount,
      status,
      followUpDate,
      notes);

  /// Create a copy of LeadFormInput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LeadFormInputImplCopyWith<_$LeadFormInputImpl> get copyWith =>
      __$$LeadFormInputImplCopyWithImpl<_$LeadFormInputImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LeadFormInputImplToJson(
      this,
    );
  }
}

abstract class _LeadFormInput implements LeadFormInput {
  const factory _LeadFormInput(
      {final String? name,
      final String? mobile,
      final String? email,
      final String? address,
      final int? branchId,
      final int? interestedSchemeId,
      final double expectedAmount,
      @JsonKey(unknownEnumValue: LeadStatus.newLead) final LeadStatus status,
      final DateTime? followUpDate,
      final String? notes}) = _$LeadFormInputImpl;

  factory _LeadFormInput.fromJson(Map<String, dynamic> json) =
      _$LeadFormInputImpl.fromJson;

  @override
  String? get name;
  @override
  String? get mobile;
  @override
  String? get email;
  @override
  String? get address;
  @override
  int? get branchId;
  @override
  int? get interestedSchemeId;
  @override
  double get expectedAmount;
  @override
  @JsonKey(unknownEnumValue: LeadStatus.newLead)
  LeadStatus get status;
  @override
  DateTime? get followUpDate;
  @override
  String? get notes;

  /// Create a copy of LeadFormInput
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LeadFormInputImplCopyWith<_$LeadFormInputImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
