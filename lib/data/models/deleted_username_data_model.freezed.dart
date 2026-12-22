// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deleted_username_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletedUsernameDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get clientId;
/// Create a copy of DeletedUsernameDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletedUsernameDataModelCopyWith<DeletedUsernameDataModel> get copyWith => _$DeletedUsernameDataModelCopyWithImpl<DeletedUsernameDataModel>(this as DeletedUsernameDataModel, _$identity);

  /// Serializes this DeletedUsernameDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletedUsernameDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletedUsernameDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletedUsernameDataModel;
  return Object.hash(runtimeType,_this.id,_this.clientId);
}

@override
String toString() {
  final _this = this as DeletedUsernameDataModel;
  return 'DeletedUsernameDataModel(id: ${_this.id}, clientId: ${_this.clientId})';
}


}

/// @nodoc
abstract mixin class $DeletedUsernameDataModelCopyWith<$Res>  {
  factory $DeletedUsernameDataModelCopyWith(DeletedUsernameDataModel value, $Res Function(DeletedUsernameDataModel) _then) = _$DeletedUsernameDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId
});




}
/// @nodoc
class _$DeletedUsernameDataModelCopyWithImpl<$Res>
    implements $DeletedUsernameDataModelCopyWith<$Res> {
  _$DeletedUsernameDataModelCopyWithImpl(this._self, this._then);

  final DeletedUsernameDataModel _self;
  final $Res Function(DeletedUsernameDataModel) _then;

/// Create a copy of DeletedUsernameDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,}) {
  return _then(DeletedUsernameDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletedUsernameDataModel].
extension DeletedUsernameDataModelPatterns on DeletedUsernameDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletedUsernameDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletedUsernameDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletedUsernameDataModel value)  $default,){
final _that = this;
switch (_that) {
case _DeletedUsernameDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletedUsernameDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _DeletedUsernameDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeletedUsernameDataModel() when $default != null:
return $default(_that.id,_that.clientId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId)  $default,) {final _that = this;
switch (_that) {
case _DeletedUsernameDataModel():
return $default(_that.id,_that.clientId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId)?  $default,) {final _that = this;
switch (_that) {
case _DeletedUsernameDataModel() when $default != null:
return $default(_that.id,_that.clientId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeletedUsernameDataModel implements DeletedUsernameDataModel {
  const _DeletedUsernameDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.clientId});
  factory _DeletedUsernameDataModel.fromJson(Map<String, dynamic> json) => _$DeletedUsernameDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? clientId;

/// Create a copy of DeletedUsernameDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletedUsernameDataModelCopyWith<_DeletedUsernameDataModel> get copyWith => __$DeletedUsernameDataModelCopyWithImpl<_DeletedUsernameDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletedUsernameDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletedUsernameDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientId);
}

@override
String toString() {
    return 'DeletedUsernameDataModel(id: $id, clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class _$DeletedUsernameDataModelCopyWith<$Res> implements $DeletedUsernameDataModelCopyWith<$Res> {
  factory _$DeletedUsernameDataModelCopyWith(_DeletedUsernameDataModel value, $Res Function(_DeletedUsernameDataModel) _then) = __$DeletedUsernameDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId
});




}
/// @nodoc
class __$DeletedUsernameDataModelCopyWithImpl<$Res>
    implements _$DeletedUsernameDataModelCopyWith<$Res> {
  __$DeletedUsernameDataModelCopyWithImpl(this._self, this._then);

  final _DeletedUsernameDataModel _self;
  final $Res Function(_DeletedUsernameDataModel) _then;

/// Create a copy of DeletedUsernameDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,}) {
  return _then(_DeletedUsernameDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
