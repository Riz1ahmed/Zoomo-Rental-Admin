// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bike_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BikeDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get color; String? get mainBatteryId; String? get status; String? get notes;@FirestoreTimestampConverter() Timestamp? get createdAt;@FirestoreTimestampConverter() Timestamp? get updatedAt;
/// Create a copy of BikeDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BikeDataModelCopyWith<BikeDataModel> get copyWith => _$BikeDataModelCopyWithImpl<BikeDataModel>(this as BikeDataModel, _$identity);

  /// Serializes this BikeDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BikeDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BikeDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.mainBatteryId, _this.mainBatteryId) || other.mainBatteryId == _this.mainBatteryId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BikeDataModel;
  return Object.hash(runtimeType,_this.id,_this.color,_this.mainBatteryId,_this.status,_this.notes,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as BikeDataModel;
  return 'BikeDataModel(id: ${_this.id}, color: ${_this.color}, mainBatteryId: ${_this.mainBatteryId}, status: ${_this.status}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $BikeDataModelCopyWith<$Res>  {
  factory $BikeDataModelCopyWith(BikeDataModel value, $Res Function(BikeDataModel) _then) = _$BikeDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? color, String? mainBatteryId, String? status, String? notes,@FirestoreTimestampConverter() Timestamp? createdAt,@FirestoreTimestampConverter() Timestamp? updatedAt
});




}
/// @nodoc
class _$BikeDataModelCopyWithImpl<$Res>
    implements $BikeDataModelCopyWith<$Res> {
  _$BikeDataModelCopyWithImpl(this._self, this._then);

  final BikeDataModel _self;
  final $Res Function(BikeDataModel) _then;

/// Create a copy of BikeDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? color = freezed,Object? mainBatteryId = freezed,Object? status = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(BikeDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,mainBatteryId: freezed == mainBatteryId ? _self.mainBatteryId : mainBatteryId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}

}


/// Adds pattern-matching-related methods to [BikeDataModel].
extension BikeDataModelPatterns on BikeDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BikeDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BikeDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BikeDataModel value)  $default,){
final _that = this;
switch (_that) {
case _BikeDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BikeDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _BikeDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? color,  String? mainBatteryId,  String? status,  String? notes, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BikeDataModel() when $default != null:
return $default(_that.id,_that.color,_that.mainBatteryId,_that.status,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? color,  String? mainBatteryId,  String? status,  String? notes, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _BikeDataModel():
return $default(_that.id,_that.color,_that.mainBatteryId,_that.status,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? color,  String? mainBatteryId,  String? status,  String? notes, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _BikeDataModel() when $default != null:
return $default(_that.id,_that.color,_that.mainBatteryId,_that.status,_that.notes,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BikeDataModel implements BikeDataModel {
  const _BikeDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.color, this.mainBatteryId, this.status, this.notes, @FirestoreTimestampConverter() this.createdAt, @FirestoreTimestampConverter() this.updatedAt});
  factory _BikeDataModel.fromJson(Map<String, dynamic> json) => _$BikeDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? color;
@override final  String? mainBatteryId;
@override final  String? status;
@override final  String? notes;
@override@FirestoreTimestampConverter() final  Timestamp? createdAt;
@override@FirestoreTimestampConverter() final  Timestamp? updatedAt;

/// Create a copy of BikeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BikeDataModelCopyWith<_BikeDataModel> get copyWith => __$BikeDataModelCopyWithImpl<_BikeDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BikeDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BikeDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.color, color) || other.color == color)&&(identical(other.mainBatteryId, mainBatteryId) || other.mainBatteryId == mainBatteryId)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,color,mainBatteryId,status,notes,createdAt,updatedAt);
}

@override
String toString() {
    return 'BikeDataModel(id: $id, color: $color, mainBatteryId: $mainBatteryId, status: $status, notes: $notes, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BikeDataModelCopyWith<$Res> implements $BikeDataModelCopyWith<$Res> {
  factory _$BikeDataModelCopyWith(_BikeDataModel value, $Res Function(_BikeDataModel) _then) = __$BikeDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? color, String? mainBatteryId, String? status, String? notes,@FirestoreTimestampConverter() Timestamp? createdAt,@FirestoreTimestampConverter() Timestamp? updatedAt
});




}
/// @nodoc
class __$BikeDataModelCopyWithImpl<$Res>
    implements _$BikeDataModelCopyWith<$Res> {
  __$BikeDataModelCopyWithImpl(this._self, this._then);

  final _BikeDataModel _self;
  final $Res Function(_BikeDataModel) _then;

/// Create a copy of BikeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? color = freezed,Object? mainBatteryId = freezed,Object? status = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_BikeDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,mainBatteryId: freezed == mainBatteryId ? _self.mainBatteryId : mainBatteryId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}


}

// dart format on
