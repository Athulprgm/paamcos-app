// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_notification_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AgentNotificationModel _$AgentNotificationModelFromJson(
    Map<String, dynamic> json) {
  return _AgentNotificationModel.fromJson(json);
}

/// @nodoc
mixin _$AgentNotificationModel {
  int get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get body => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
  NotificationCategory get category => throw _privateConstructorUsedError;
  bool get isRead => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// In-app route deep link (`/leads/12`, `/commissions/7`, ...).
  String? get linkRoute => throw _privateConstructorUsedError;
  String? get entityType => throw _privateConstructorUsedError;
  int? get entityId => throw _privateConstructorUsedError;
  String? get meta => throw _privateConstructorUsedError;

  /// Serializes this AgentNotificationModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AgentNotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AgentNotificationModelCopyWith<AgentNotificationModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgentNotificationModelCopyWith<$Res> {
  factory $AgentNotificationModelCopyWith(AgentNotificationModel value,
          $Res Function(AgentNotificationModel) then) =
      _$AgentNotificationModelCopyWithImpl<$Res, AgentNotificationModel>;
  @useResult
  $Res call(
      {int id,
      String title,
      String? body,
      @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
      NotificationCategory category,
      bool isRead,
      DateTime createdAt,
      String? linkRoute,
      String? entityType,
      int? entityId,
      String? meta});
}

/// @nodoc
class _$AgentNotificationModelCopyWithImpl<$Res,
        $Val extends AgentNotificationModel>
    implements $AgentNotificationModelCopyWith<$Res> {
  _$AgentNotificationModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AgentNotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = freezed,
    Object? category = null,
    Object? isRead = null,
    Object? createdAt = null,
    Object? linkRoute = freezed,
    Object? entityType = freezed,
    Object? entityId = freezed,
    Object? meta = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      body: freezed == body
          ? _value.body
          : body // ignore: cast_nullable_to_non_nullable
              as String?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as NotificationCategory,
      isRead: null == isRead
          ? _value.isRead
          : isRead // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      linkRoute: freezed == linkRoute
          ? _value.linkRoute
          : linkRoute // ignore: cast_nullable_to_non_nullable
              as String?,
      entityType: freezed == entityType
          ? _value.entityType
          : entityType // ignore: cast_nullable_to_non_nullable
              as String?,
      entityId: freezed == entityId
          ? _value.entityId
          : entityId // ignore: cast_nullable_to_non_nullable
              as int?,
      meta: freezed == meta
          ? _value.meta
          : meta // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AgentNotificationModelImplCopyWith<$Res>
    implements $AgentNotificationModelCopyWith<$Res> {
  factory _$$AgentNotificationModelImplCopyWith(
          _$AgentNotificationModelImpl value,
          $Res Function(_$AgentNotificationModelImpl) then) =
      __$$AgentNotificationModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String title,
      String? body,
      @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
      NotificationCategory category,
      bool isRead,
      DateTime createdAt,
      String? linkRoute,
      String? entityType,
      int? entityId,
      String? meta});
}

/// @nodoc
class __$$AgentNotificationModelImplCopyWithImpl<$Res>
    extends _$AgentNotificationModelCopyWithImpl<$Res,
        _$AgentNotificationModelImpl>
    implements _$$AgentNotificationModelImplCopyWith<$Res> {
  __$$AgentNotificationModelImplCopyWithImpl(
      _$AgentNotificationModelImpl _value,
      $Res Function(_$AgentNotificationModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of AgentNotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = freezed,
    Object? category = null,
    Object? isRead = null,
    Object? createdAt = null,
    Object? linkRoute = freezed,
    Object? entityType = freezed,
    Object? entityId = freezed,
    Object? meta = freezed,
  }) {
    return _then(_$AgentNotificationModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      body: freezed == body
          ? _value.body
          : body // ignore: cast_nullable_to_non_nullable
              as String?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as NotificationCategory,
      isRead: null == isRead
          ? _value.isRead
          : isRead // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      linkRoute: freezed == linkRoute
          ? _value.linkRoute
          : linkRoute // ignore: cast_nullable_to_non_nullable
              as String?,
      entityType: freezed == entityType
          ? _value.entityType
          : entityType // ignore: cast_nullable_to_non_nullable
              as String?,
      entityId: freezed == entityId
          ? _value.entityId
          : entityId // ignore: cast_nullable_to_non_nullable
              as int?,
      meta: freezed == meta
          ? _value.meta
          : meta // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AgentNotificationModelImpl extends _AgentNotificationModel {
  const _$AgentNotificationModelImpl(
      {required this.id,
      required this.title,
      this.body,
      @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
      required this.category,
      this.isRead = false,
      required this.createdAt,
      this.linkRoute,
      this.entityType,
      this.entityId,
      this.meta})
      : super._();

  factory _$AgentNotificationModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgentNotificationModelImplFromJson(json);

  @override
  final int id;
  @override
  final String title;
  @override
  final String? body;
  @override
  @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
  final NotificationCategory category;
  @override
  @JsonKey()
  final bool isRead;
  @override
  final DateTime createdAt;

  /// In-app route deep link (`/leads/12`, `/commissions/7`, ...).
  @override
  final String? linkRoute;
  @override
  final String? entityType;
  @override
  final int? entityId;
  @override
  final String? meta;

  @override
  String toString() {
    return 'AgentNotificationModel(id: $id, title: $title, body: $body, category: $category, isRead: $isRead, createdAt: $createdAt, linkRoute: $linkRoute, entityType: $entityType, entityId: $entityId, meta: $meta)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgentNotificationModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.isRead, isRead) || other.isRead == isRead) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.linkRoute, linkRoute) ||
                other.linkRoute == linkRoute) &&
            (identical(other.entityType, entityType) ||
                other.entityType == entityType) &&
            (identical(other.entityId, entityId) ||
                other.entityId == entityId) &&
            (identical(other.meta, meta) || other.meta == meta));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, body, category,
      isRead, createdAt, linkRoute, entityType, entityId, meta);

  /// Create a copy of AgentNotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AgentNotificationModelImplCopyWith<_$AgentNotificationModelImpl>
      get copyWith => __$$AgentNotificationModelImplCopyWithImpl<
          _$AgentNotificationModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AgentNotificationModelImplToJson(
      this,
    );
  }
}

abstract class _AgentNotificationModel extends AgentNotificationModel {
  const factory _AgentNotificationModel(
      {required final int id,
      required final String title,
      final String? body,
      @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
      required final NotificationCategory category,
      final bool isRead,
      required final DateTime createdAt,
      final String? linkRoute,
      final String? entityType,
      final int? entityId,
      final String? meta}) = _$AgentNotificationModelImpl;
  const _AgentNotificationModel._() : super._();

  factory _AgentNotificationModel.fromJson(Map<String, dynamic> json) =
      _$AgentNotificationModelImpl.fromJson;

  @override
  int get id;
  @override
  String get title;
  @override
  String? get body;
  @override
  @JsonKey(unknownEnumValue: NotificationCategory.branchNotices)
  NotificationCategory get category;
  @override
  bool get isRead;
  @override
  DateTime get createdAt;

  /// In-app route deep link (`/leads/12`, `/commissions/7`, ...).
  @override
  String? get linkRoute;
  @override
  String? get entityType;
  @override
  int? get entityId;
  @override
  String? get meta;

  /// Create a copy of AgentNotificationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AgentNotificationModelImplCopyWith<_$AgentNotificationModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
