// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get username; String? get password;
/// Create a copy of AdminDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDataModelCopyWith<AdminDataModel> get copyWith => _$AdminDataModelCopyWithImpl<AdminDataModel>(this as AdminDataModel, _$identity);

  /// Serializes this AdminDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.password, _this.password) || other.password == _this.password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminDataModel;
  return Object.hash(runtimeType,_this.id,_this.username,_this.password);
}

@override
String toString() {
  final _this = this as AdminDataModel;
  return 'AdminDataModel(id: ${_this.id}, username: ${_this.username}, password: ${_this.password})';
}


}

/// @nodoc
abstract mixin class $AdminDataModelCopyWith<$Res>  {
  factory $AdminDataModelCopyWith(AdminDataModel value, $Res Function(AdminDataModel) _then) = _$AdminDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? username, String? password
});




}
/// @nodoc
class _$AdminDataModelCopyWithImpl<$Res>
    implements $AdminDataModelCopyWith<$Res> {
  _$AdminDataModelCopyWithImpl(this._self, this._then);

  final AdminDataModel _self;
  final $Res Function(AdminDataModel) _then;

/// Create a copy of AdminDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? username = freezed,Object? password = freezed,}) {
  return _then(AdminDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminDataModel].
extension AdminDataModelPatterns on AdminDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDataModel value)  $default,){
final _that = this;
switch (_that) {
case _AdminDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDataModel() when $default != null:
return $default(_that.id,_that.username,_that.password);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password)  $default,) {final _that = this;
switch (_that) {
case _AdminDataModel():
return $default(_that.id,_that.username,_that.password);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password)?  $default,) {final _that = this;
switch (_that) {
case _AdminDataModel() when $default != null:
return $default(_that.id,_that.username,_that.password);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDataModel implements AdminDataModel {
  const _AdminDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.username, this.password});
  factory _AdminDataModel.fromJson(Map<String, dynamic> json) => _$AdminDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? username;
@override final  String? password;

/// Create a copy of AdminDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDataModelCopyWith<_AdminDataModel> get copyWith => __$AdminDataModelCopyWithImpl<_AdminDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,username,password);
}

@override
String toString() {
    return 'AdminDataModel(id: $id, username: $username, password: $password)';
}


}

/// @nodoc
abstract mixin class _$AdminDataModelCopyWith<$Res> implements $AdminDataModelCopyWith<$Res> {
  factory _$AdminDataModelCopyWith(_AdminDataModel value, $Res Function(_AdminDataModel) _then) = __$AdminDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? username, String? password
});




}
/// @nodoc
class __$AdminDataModelCopyWithImpl<$Res>
    implements _$AdminDataModelCopyWith<$Res> {
  __$AdminDataModelCopyWithImpl(this._self, this._then);

  final _AdminDataModel _self;
  final $Res Function(_AdminDataModel) _then;

/// Create a copy of AdminDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? username = freezed,Object? password = freezed,}) {
  return _then(_AdminDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
