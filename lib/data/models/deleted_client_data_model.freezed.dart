// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deleted_client_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletedClientDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get cleanupStatus;@FirestoreTimestampConverter() Timestamp? get deletedAt;@FirestoreTimestampConverter() Timestamp? get cleanedAt;
/// Create a copy of DeletedClientDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletedClientDataModelCopyWith<DeletedClientDataModel> get copyWith => _$DeletedClientDataModelCopyWithImpl<DeletedClientDataModel>(this as DeletedClientDataModel, _$identity);

  /// Serializes this DeletedClientDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletedClientDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletedClientDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.cleanupStatus, _this.cleanupStatus) || other.cleanupStatus == _this.cleanupStatus)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.cleanedAt, _this.cleanedAt) || other.cleanedAt == _this.cleanedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletedClientDataModel;
  return Object.hash(runtimeType,_this.id,_this.cleanupStatus,_this.deletedAt,_this.cleanedAt);
}

@override
String toString() {
  final _this = this as DeletedClientDataModel;
  return 'DeletedClientDataModel(id: ${_this.id}, cleanupStatus: ${_this.cleanupStatus}, deletedAt: ${_this.deletedAt}, cleanedAt: ${_this.cleanedAt})';
}


}

/// @nodoc
abstract mixin class $DeletedClientDataModelCopyWith<$Res>  {
  factory $DeletedClientDataModelCopyWith(DeletedClientDataModel value, $Res Function(DeletedClientDataModel) _then) = _$DeletedClientDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? cleanupStatus,@FirestoreTimestampConverter() Timestamp? deletedAt,@FirestoreTimestampConverter() Timestamp? cleanedAt
});




}
/// @nodoc
class _$DeletedClientDataModelCopyWithImpl<$Res>
    implements $DeletedClientDataModelCopyWith<$Res> {
  _$DeletedClientDataModelCopyWithImpl(this._self, this._then);

  final DeletedClientDataModel _self;
  final $Res Function(DeletedClientDataModel) _then;

/// Create a copy of DeletedClientDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cleanupStatus = freezed,Object? deletedAt = freezed,Object? cleanedAt = freezed,}) {
  return _then(DeletedClientDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cleanupStatus: freezed == cleanupStatus ? _self.cleanupStatus : cleanupStatus // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,cleanedAt: freezed == cleanedAt ? _self.cleanedAt : cleanedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletedClientDataModel].
extension DeletedClientDataModelPatterns on DeletedClientDataModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletedClientDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletedClientDataModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletedClientDataModel value)  $default,){
final _that = this;
switch (_that) {
case _DeletedClientDataModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletedClientDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _DeletedClientDataModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? cleanupStatus, @FirestoreTimestampConverter()  Timestamp? deletedAt, @FirestoreTimestampConverter()  Timestamp? cleanedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeletedClientDataModel() when $default != null:
return $default(_that.id,_that.cleanupStatus,_that.deletedAt,_that.cleanedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? cleanupStatus, @FirestoreTimestampConverter()  Timestamp? deletedAt, @FirestoreTimestampConverter()  Timestamp? cleanedAt)  $default,) {final _that = this;
switch (_that) {
case _DeletedClientDataModel():
return $default(_that.id,_that.cleanupStatus,_that.deletedAt,_that.cleanedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? cleanupStatus, @FirestoreTimestampConverter()  Timestamp? deletedAt, @FirestoreTimestampConverter()  Timestamp? cleanedAt)?  $default,) {final _that = this;
switch (_that) {
case _DeletedClientDataModel() when $default != null:
return $default(_that.id,_that.cleanupStatus,_that.deletedAt,_that.cleanedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeletedClientDataModel implements DeletedClientDataModel {
  const _DeletedClientDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.cleanupStatus, @FirestoreTimestampConverter() this.deletedAt, @FirestoreTimestampConverter() this.cleanedAt});
  factory _DeletedClientDataModel.fromJson(Map<String, dynamic> json) => _$DeletedClientDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? cleanupStatus;
@override@FirestoreTimestampConverter() final  Timestamp? deletedAt;
@override@FirestoreTimestampConverter() final  Timestamp? cleanedAt;

/// Create a copy of DeletedClientDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletedClientDataModelCopyWith<_DeletedClientDataModel> get copyWith => __$DeletedClientDataModelCopyWithImpl<_DeletedClientDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletedClientDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletedClientDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.cleanupStatus, cleanupStatus) || other.cleanupStatus == cleanupStatus)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.cleanedAt, cleanedAt) || other.cleanedAt == cleanedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,cleanupStatus,deletedAt,cleanedAt);
}

@override
String toString() {
    return 'DeletedClientDataModel(id: $id, cleanupStatus: $cleanupStatus, deletedAt: $deletedAt, cleanedAt: $cleanedAt)';
}


}

/// @nodoc
abstract mixin class _$DeletedClientDataModelCopyWith<$Res> implements $DeletedClientDataModelCopyWith<$Res> {
  factory _$DeletedClientDataModelCopyWith(_DeletedClientDataModel value, $Res Function(_DeletedClientDataModel) _then) = __$DeletedClientDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? cleanupStatus,@FirestoreTimestampConverter() Timestamp? deletedAt,@FirestoreTimestampConverter() Timestamp? cleanedAt
});




}
/// @nodoc
class __$DeletedClientDataModelCopyWithImpl<$Res>
    implements _$DeletedClientDataModelCopyWith<$Res> {
  __$DeletedClientDataModelCopyWithImpl(this._self, this._then);

  final _DeletedClientDataModel _self;
  final $Res Function(_DeletedClientDataModel) _then;

/// Create a copy of DeletedClientDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cleanupStatus = freezed,Object? deletedAt = freezed,Object? cleanedAt = freezed,}) {
  return _then(_DeletedClientDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cleanupStatus: freezed == cleanupStatus ? _self.cleanupStatus : cleanupStatus // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,cleanedAt: freezed == cleanedAt ? _self.cleanedAt : cleanedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}


}

// dart format on
