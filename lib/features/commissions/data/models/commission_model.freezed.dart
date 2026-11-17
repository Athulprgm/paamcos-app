// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commission_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CommissionModel _$CommissionModelFromJson(Map<String, dynamic> json) {
  return _CommissionModel.fromJson(json);
}

/// @nodoc
mixin _$CommissionModel {
  int get id => throw _privateConstructorUsedError;
  String get commissionNumber => throw _privateConstructorUsedError;
  String get depositNumber => throw _privateConstructorUsedError;
  String get customerOrLeadName => throw _privateConstructorUsedError;
  DepositSchemeSummary get scheme => throw _privateConstructorUsedError;
  double get baseAmount => throw _privateConstructorUsedError;
  double get ratePercentage => throw _privateConstructorUsedError;
  double get commissionAmount => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: CommissionStatus.pending)
  CommissionStatus get status => throw _privateConstructorUsedError;

  /// `YYYY-MM`
  String get period => throw _privateConstructorUsedError;
  DateTime? get approvedAt => throw _privateConstructorUsedError;
  DateTime? get paymentDate => throw _privateConstructorUsedError;
  String? get paymentMethod => throw _privateConstructorUsedError;
  String? get paymentReference => throw _privateConstructorUsedError;
  String? get referenceNumber => throw _privateConstructorUsedError;
  String? get paymentNotes => throw _privateConstructorUsedError;
  String? get rejectionReason => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this CommissionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommissionModelCopyWith<CommissionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommissionModelCopyWith<$Res> {
  factory $CommissionModelCopyWith(
          CommissionModel value, $Res Function(CommissionModel) then) =
      _$CommissionModelCopyWithImpl<$Res, CommissionModel>;
  @useResult
  $Res call(
      {int id,
      String commissionNumber,
      String depositNumber,
      String customerOrLeadName,
      DepositSchemeSummary scheme,
      double baseAmount,
      double ratePercentage,
      double commissionAmount,
      @JsonKey(unknownEnumValue: CommissionStatus.pending)
      CommissionStatus status,
      String period,
      DateTime? approvedAt,
      DateTime? paymentDate,
      String? paymentMethod,
      String? paymentReference,
      String? referenceNumber,
      String? paymentNotes,
      String? rejectionReason,
      DateTime createdAt});

  $DepositSchemeSummaryCopyWith<$Res> get scheme;
}

/// @nodoc
class _$CommissionModelCopyWithImpl<$Res, $Val extends CommissionModel>
    implements $CommissionModelCopyWith<$Res> {
  _$CommissionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? commissionNumber = null,
    Object? depositNumber = null,
    Object? customerOrLeadName = null,
    Object? scheme = null,
    Object? baseAmount = null,
    Object? ratePercentage = null,
    Object? commissionAmount = null,
    Object? status = null,
    Object? period = null,
    Object? approvedAt = freezed,
    Object? paymentDate = freezed,
    Object? paymentMethod = freezed,
    Object? paymentReference = freezed,
    Object? referenceNumber = freezed,
    Object? paymentNotes = freezed,
    Object? rejectionReason = freezed,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      commissionNumber: null == commissionNumber
          ? _value.commissionNumber
          : commissionNumber // ignore: cast_nullable_to_non_nullable
              as String,
      depositNumber: null == depositNumber
          ? _value.depositNumber
          : depositNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerOrLeadName: null == customerOrLeadName
          ? _value.customerOrLeadName
          : customerOrLeadName // ignore: cast_nullable_to_non_nullable
              as String,
      scheme: null == scheme
          ? _value.scheme
          : scheme // ignore: cast_nullable_to_non_nullable
              as DepositSchemeSummary,
      baseAmount: null == baseAmount
          ? _value.baseAmount
          : baseAmount // ignore: cast_nullable_to_non_nullable
              as double,
      ratePercentage: null == ratePercentage
          ? _value.ratePercentage
          : ratePercentage // ignore: cast_nullable_to_non_nullable
              as double,
      commissionAmount: null == commissionAmount
          ? _value.commissionAmount
          : commissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CommissionStatus,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      approvedAt: freezed == approvedAt
          ? _value.approvedAt
          : approvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      paymentDate: freezed == paymentDate
          ? _value.paymentDate
          : paymentDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      paymentMethod: freezed == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as String?,
      paymentReference: freezed == paymentReference
          ? _value.paymentReference
          : paymentReference // ignore: cast_nullable_to_non_nullable
              as String?,
      referenceNumber: freezed == referenceNumber
          ? _value.referenceNumber
          : referenceNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      paymentNotes: freezed == paymentNotes
          ? _value.paymentNotes
          : paymentNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      rejectionReason: freezed == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DepositSchemeSummaryCopyWith<$Res> get scheme {
    return $DepositSchemeSummaryCopyWith<$Res>(_value.scheme, (value) {
      return _then(_value.copyWith(scheme: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CommissionModelImplCopyWith<$Res>
    implements $CommissionModelCopyWith<$Res> {
  factory _$$CommissionModelImplCopyWith(_$CommissionModelImpl value,
          $Res Function(_$CommissionModelImpl) then) =
      __$$CommissionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String commissionNumber,
      String depositNumber,
      String customerOrLeadName,
      DepositSchemeSummary scheme,
      double baseAmount,
      double ratePercentage,
      double commissionAmount,
      @JsonKey(unknownEnumValue: CommissionStatus.pending)
      CommissionStatus status,
      String period,
      DateTime? approvedAt,
      DateTime? paymentDate,
      String? paymentMethod,
      String? paymentReference,
      String? referenceNumber,
      String? paymentNotes,
      String? rejectionReason,
      DateTime createdAt});

  @override
  $DepositSchemeSummaryCopyWith<$Res> get scheme;
}

/// @nodoc
class __$$CommissionModelImplCopyWithImpl<$Res>
    extends _$CommissionModelCopyWithImpl<$Res, _$CommissionModelImpl>
    implements _$$CommissionModelImplCopyWith<$Res> {
  __$$CommissionModelImplCopyWithImpl(
      _$CommissionModelImpl _value, $Res Function(_$CommissionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? commissionNumber = null,
    Object? depositNumber = null,
    Object? customerOrLeadName = null,
    Object? scheme = null,
    Object? baseAmount = null,
    Object? ratePercentage = null,
    Object? commissionAmount = null,
    Object? status = null,
    Object? period = null,
    Object? approvedAt = freezed,
    Object? paymentDate = freezed,
    Object? paymentMethod = freezed,
    Object? paymentReference = freezed,
    Object? referenceNumber = freezed,
    Object? paymentNotes = freezed,
    Object? rejectionReason = freezed,
    Object? createdAt = null,
  }) {
    return _then(_$CommissionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      commissionNumber: null == commissionNumber
          ? _value.commissionNumber
          : commissionNumber // ignore: cast_nullable_to_non_nullable
              as String,
      depositNumber: null == depositNumber
          ? _value.depositNumber
          : depositNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerOrLeadName: null == customerOrLeadName
          ? _value.customerOrLeadName
          : customerOrLeadName // ignore: cast_nullable_to_non_nullable
              as String,
      scheme: null == scheme
          ? _value.scheme
          : scheme // ignore: cast_nullable_to_non_nullable
              as DepositSchemeSummary,
      baseAmount: null == baseAmount
          ? _value.baseAmount
          : baseAmount // ignore: cast_nullable_to_non_nullable
              as double,
      ratePercentage: null == ratePercentage
          ? _value.ratePercentage
          : ratePercentage // ignore: cast_nullable_to_non_nullable
              as double,
      commissionAmount: null == commissionAmount
          ? _value.commissionAmount
          : commissionAmount // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CommissionStatus,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      approvedAt: freezed == approvedAt
          ? _value.approvedAt
          : approvedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      paymentDate: freezed == paymentDate
          ? _value.paymentDate
          : paymentDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      paymentMethod: freezed == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as String?,
      paymentReference: freezed == paymentReference
          ? _value.paymentReference
          : paymentReference // ignore: cast_nullable_to_non_nullable
              as String?,
      referenceNumber: freezed == referenceNumber
          ? _value.referenceNumber
          : referenceNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      paymentNotes: freezed == paymentNotes
          ? _value.paymentNotes
          : paymentNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      rejectionReason: freezed == rejectionReason
          ? _value.rejectionReason
          : rejectionReason // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CommissionModelImpl extends _CommissionModel {
  const _$CommissionModelImpl(
      {required this.id,
      required this.commissionNumber,
      required this.depositNumber,
      required this.customerOrLeadName,
      required this.scheme,
      this.baseAmount = 0.0,
      this.ratePercentage = 0.0,
      this.commissionAmount = 0.0,
      @JsonKey(unknownEnumValue: CommissionStatus.pending) required this.status,
      required this.period,
      this.approvedAt,
      this.paymentDate,
      this.paymentMethod,
      this.paymentReference,
      this.referenceNumber,
      this.paymentNotes,
      this.rejectionReason,
      required this.createdAt})
      : super._();

  factory _$CommissionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CommissionModelImplFromJson(json);

  @override
  final int id;
  @override
  final String commissionNumber;
  @override
  final String depositNumber;
  @override
  final String customerOrLeadName;
  @override
  final DepositSchemeSummary scheme;
  @override
  @JsonKey()
  final double baseAmount;
  @override
  @JsonKey()
  final double ratePercentage;
  @override
  @JsonKey()
  final double commissionAmount;
  @override
  @JsonKey(unknownEnumValue: CommissionStatus.pending)
  final CommissionStatus status;

  /// `YYYY-MM`
  @override
  final String period;
  @override
  final DateTime? approvedAt;
  @override
  final DateTime? paymentDate;
  @override
  final String? paymentMethod;
  @override
  final String? paymentReference;
  @override
  final String? referenceNumber;
  @override
  final String? paymentNotes;
  @override
  final String? rejectionReason;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'CommissionModel(id: $id, commissionNumber: $commissionNumber, depositNumber: $depositNumber, customerOrLeadName: $customerOrLeadName, scheme: $scheme, baseAmount: $baseAmount, ratePercentage: $ratePercentage, commissionAmount: $commissionAmount, status: $status, period: $period, approvedAt: $approvedAt, paymentDate: $paymentDate, paymentMethod: $paymentMethod, paymentReference: $paymentReference, referenceNumber: $referenceNumber, paymentNotes: $paymentNotes, rejectionReason: $rejectionReason, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommissionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.commissionNumber, commissionNumber) ||
                other.commissionNumber == commissionNumber) &&
            (identical(other.depositNumber, depositNumber) ||
                other.depositNumber == depositNumber) &&
            (identical(other.customerOrLeadName, customerOrLeadName) ||
                other.customerOrLeadName == customerOrLeadName) &&
            (identical(other.scheme, scheme) || other.scheme == scheme) &&
            (identical(other.baseAmount, baseAmount) ||
                other.baseAmount == baseAmount) &&
            (identical(other.ratePercentage, ratePercentage) ||
                other.ratePercentage == ratePercentage) &&
            (identical(other.commissionAmount, commissionAmount) ||
                other.commissionAmount == commissionAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.approvedAt, approvedAt) ||
                other.approvedAt == approvedAt) &&
            (identical(other.paymentDate, paymentDate) ||
                other.paymentDate == paymentDate) &&
            (identical(other.paymentMethod, paymentMethod) ||
                other.paymentMethod == paymentMethod) &&
            (identical(other.paymentReference, paymentReference) ||
                other.paymentReference == paymentReference) &&
            (identical(other.referenceNumber, referenceNumber) ||
                other.referenceNumber == referenceNumber) &&
            (identical(other.paymentNotes, paymentNotes) ||
                other.paymentNotes == paymentNotes) &&
            (identical(other.rejectionReason, rejectionReason) ||
                other.rejectionReason == rejectionReason) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      commissionNumber,
      depositNumber,
      customerOrLeadName,
      scheme,
      baseAmount,
      ratePercentage,
      commissionAmount,
      status,
      period,
      approvedAt,
      paymentDate,
      paymentMethod,
      paymentReference,
      referenceNumber,
      paymentNotes,
      rejectionReason,
      createdAt);

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommissionModelImplCopyWith<_$CommissionModelImpl> get copyWith =>
      __$$CommissionModelImplCopyWithImpl<_$CommissionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CommissionModelImplToJson(
      this,
    );
  }
}

abstract class _CommissionModel extends CommissionModel {
  const factory _CommissionModel(
      {required final int id,
      required final String commissionNumber,
      required final String depositNumber,
      required final String customerOrLeadName,
      required final DepositSchemeSummary scheme,
      final double baseAmount,
      final double ratePercentage,
      final double commissionAmount,
      @JsonKey(unknownEnumValue: CommissionStatus.pending)
      required final CommissionStatus status,
      required final String period,
      final DateTime? approvedAt,
      final DateTime? paymentDate,
      final String? paymentMethod,
      final String? paymentReference,
      final String? referenceNumber,
      final String? paymentNotes,
      final String? rejectionReason,
      required final DateTime createdAt}) = _$CommissionModelImpl;
  const _CommissionModel._() : super._();

  factory _CommissionModel.fromJson(Map<String, dynamic> json) =
      _$CommissionModelImpl.fromJson;

  @override
  int get id;
  @override
  String get commissionNumber;
  @override
  String get depositNumber;
  @override
  String get customerOrLeadName;
  @override
  DepositSchemeSummary get scheme;
  @override
  double get baseAmount;
  @override
  double get ratePercentage;
  @override
  double get commissionAmount;
  @override
  @JsonKey(unknownEnumValue: CommissionStatus.pending)
  CommissionStatus get status;

  /// `YYYY-MM`
  @override
  String get period;
  @override
  DateTime? get approvedAt;
  @override
  DateTime? get paymentDate;
  @override
  String? get paymentMethod;
  @override
  String? get paymentReference;
  @override
  String? get referenceNumber;
  @override
  String? get paymentNotes;
  @override
  String? get rejectionReason;
  @override
  DateTime get createdAt;

  /// Create a copy of CommissionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommissionModelImplCopyWith<_$CommissionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
