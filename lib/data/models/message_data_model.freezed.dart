// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MessageDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get clientId; String? get username; String? get clientName; String? get title; String? get message;@JsonKey(fromJson: optionalString) String? get type; String? get oldBikeNumber; String? get newBikeNumber; String? get returnedStatus; bool? get pushRequested;@FirestoreTimestampConverter() Timestamp? get createdAt; String? get legacyNotificationId; String? get legacyPath;
/// Create a copy of MessageDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessageDataModelCopyWith<MessageDataModel> get copyWith => _$MessageDataModelCopyWithImpl<MessageDataModel>(this as MessageDataModel, _$identity);

  /// Serializes this MessageDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MessageDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessageDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.oldBikeNumber, _this.oldBikeNumber) || other.oldBikeNumber == _this.oldBikeNumber)&&(identical(other.newBikeNumber, _this.newBikeNumber) || other.newBikeNumber == _this.newBikeNumber)&&(identical(other.returnedStatus, _this.returnedStatus) || other.returnedStatus == _this.returnedStatus)&&(identical(other.pushRequested, _this.pushRequested) || other.pushRequested == _this.pushRequested)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.legacyNotificationId, _this.legacyNotificationId) || other.legacyNotificationId == _this.legacyNotificationId)&&(identical(other.legacyPath, _this.legacyPath) || other.legacyPath == _this.legacyPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MessageDataModel;
  return Object.hash(runtimeType,_this.id,_this.clientId,_this.username,_this.clientName,_this.title,_this.message,_this.type,_this.oldBikeNumber,_this.newBikeNumber,_this.returnedStatus,_this.pushRequested,_this.createdAt,_this.legacyNotificationId,_this.legacyPath);
}

@override
String toString() {
  final _this = this as MessageDataModel;
  return 'MessageDataModel(id: ${_this.id}, clientId: ${_this.clientId}, username: ${_this.username}, clientName: ${_this.clientName}, title: ${_this.title}, message: ${_this.message}, type: ${_this.type}, oldBikeNumber: ${_this.oldBikeNumber}, newBikeNumber: ${_this.newBikeNumber}, returnedStatus: ${_this.returnedStatus}, pushRequested: ${_this.pushRequested}, createdAt: ${_this.createdAt}, legacyNotificationId: ${_this.legacyNotificationId}, legacyPath: ${_this.legacyPath})';
}


}

/// @nodoc
abstract mixin class $MessageDataModelCopyWith<$Res>  {
  factory $MessageDataModelCopyWith(MessageDataModel value, $Res Function(MessageDataModel) _then) = _$MessageDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? username, String? clientName, String? title, String? message,@JsonKey(fromJson: optionalString) String? type, String? oldBikeNumber, String? newBikeNumber, String? returnedStatus, bool? pushRequested,@FirestoreTimestampConverter() Timestamp? createdAt, String? legacyNotificationId, String? legacyPath
});




}
/// @nodoc
class _$MessageDataModelCopyWithImpl<$Res>
    implements $MessageDataModelCopyWith<$Res> {
  _$MessageDataModelCopyWithImpl(this._self, this._then);

  final MessageDataModel _self;
  final $Res Function(MessageDataModel) _then;

/// Create a copy of MessageDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? username = freezed,Object? clientName = freezed,Object? title = freezed,Object? message = freezed,Object? type = freezed,Object? oldBikeNumber = freezed,Object? newBikeNumber = freezed,Object? returnedStatus = freezed,Object? pushRequested = freezed,Object? createdAt = freezed,Object? legacyNotificationId = freezed,Object? legacyPath = freezed,}) {
  return _then(MessageDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,oldBikeNumber: freezed == oldBikeNumber ? _self.oldBikeNumber : oldBikeNumber // ignore: cast_nullable_to_non_nullable
as String?,newBikeNumber: freezed == newBikeNumber ? _self.newBikeNumber : newBikeNumber // ignore: cast_nullable_to_non_nullable
as String?,returnedStatus: freezed == returnedStatus ? _self.returnedStatus : returnedStatus // ignore: cast_nullable_to_non_nullable
as String?,pushRequested: freezed == pushRequested ? _self.pushRequested : pushRequested // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,legacyNotificationId: freezed == legacyNotificationId ? _self.legacyNotificationId : legacyNotificationId // ignore: cast_nullable_to_non_nullable
as String?,legacyPath: freezed == legacyPath ? _self.legacyPath : legacyPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MessageDataModel].
extension MessageDataModelPatterns on MessageDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessageDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessageDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessageDataModel value)  $default,){
final _that = this;
switch (_that) {
case _MessageDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessageDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _MessageDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? title,  String? message, @JsonKey(fromJson: optionalString)  String? type,  String? oldBikeNumber,  String? newBikeNumber,  String? returnedStatus,  bool? pushRequested, @FirestoreTimestampConverter()  Timestamp? createdAt,  String? legacyNotificationId,  String? legacyPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessageDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.title,_that.message,_that.type,_that.oldBikeNumber,_that.newBikeNumber,_that.returnedStatus,_that.pushRequested,_that.createdAt,_that.legacyNotificationId,_that.legacyPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? title,  String? message, @JsonKey(fromJson: optionalString)  String? type,  String? oldBikeNumber,  String? newBikeNumber,  String? returnedStatus,  bool? pushRequested, @FirestoreTimestampConverter()  Timestamp? createdAt,  String? legacyNotificationId,  String? legacyPath)  $default,) {final _that = this;
switch (_that) {
case _MessageDataModel():
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.title,_that.message,_that.type,_that.oldBikeNumber,_that.newBikeNumber,_that.returnedStatus,_that.pushRequested,_that.createdAt,_that.legacyNotificationId,_that.legacyPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? title,  String? message, @JsonKey(fromJson: optionalString)  String? type,  String? oldBikeNumber,  String? newBikeNumber,  String? returnedStatus,  bool? pushRequested, @FirestoreTimestampConverter()  Timestamp? createdAt,  String? legacyNotificationId,  String? legacyPath)?  $default,) {final _that = this;
switch (_that) {
case _MessageDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.title,_that.message,_that.type,_that.oldBikeNumber,_that.newBikeNumber,_that.returnedStatus,_that.pushRequested,_that.createdAt,_that.legacyNotificationId,_that.legacyPath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MessageDataModel implements MessageDataModel {
  const _MessageDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.clientId, this.username, this.clientName, this.title, this.message, @JsonKey(fromJson: optionalString) this.type, this.oldBikeNumber, this.newBikeNumber, this.returnedStatus, this.pushRequested, @FirestoreTimestampConverter() this.createdAt, this.legacyNotificationId, this.legacyPath});
  factory _MessageDataModel.fromJson(Map<String, dynamic> json) => _$MessageDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? clientId;
@override final  String? username;
@override final  String? clientName;
@override final  String? title;
@override final  String? message;
@override@JsonKey(fromJson: optionalString) final  String? type;
@override final  String? oldBikeNumber;
@override final  String? newBikeNumber;
@override final  String? returnedStatus;
@override final  bool? pushRequested;
@override@FirestoreTimestampConverter() final  Timestamp? createdAt;
@override final  String? legacyNotificationId;
@override final  String? legacyPath;

/// Create a copy of MessageDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessageDataModelCopyWith<_MessageDataModel> get copyWith => __$MessageDataModelCopyWithImpl<_MessageDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessageDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessageDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.username, username) || other.username == username)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.type, type) || other.type == type)&&(identical(other.oldBikeNumber, oldBikeNumber) || other.oldBikeNumber == oldBikeNumber)&&(identical(other.newBikeNumber, newBikeNumber) || other.newBikeNumber == newBikeNumber)&&(identical(other.returnedStatus, returnedStatus) || other.returnedStatus == returnedStatus)&&(identical(other.pushRequested, pushRequested) || other.pushRequested == pushRequested)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.legacyNotificationId, legacyNotificationId) || other.legacyNotificationId == legacyNotificationId)&&(identical(other.legacyPath, legacyPath) || other.legacyPath == legacyPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientId,username,clientName,title,message,type,oldBikeNumber,newBikeNumber,returnedStatus,pushRequested,createdAt,legacyNotificationId,legacyPath);
}

@override
String toString() {
    return 'MessageDataModel(id: $id, clientId: $clientId, username: $username, clientName: $clientName, title: $title, message: $message, type: $type, oldBikeNumber: $oldBikeNumber, newBikeNumber: $newBikeNumber, returnedStatus: $returnedStatus, pushRequested: $pushRequested, createdAt: $createdAt, legacyNotificationId: $legacyNotificationId, legacyPath: $legacyPath)';
}


}

/// @nodoc
abstract mixin class _$MessageDataModelCopyWith<$Res> implements $MessageDataModelCopyWith<$Res> {
  factory _$MessageDataModelCopyWith(_MessageDataModel value, $Res Function(_MessageDataModel) _then) = __$MessageDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? username, String? clientName, String? title, String? message,@JsonKey(fromJson: optionalString) String? type, String? oldBikeNumber, String? newBikeNumber, String? returnedStatus, bool? pushRequested,@FirestoreTimestampConverter() Timestamp? createdAt, String? legacyNotificationId, String? legacyPath
});




}
/// @nodoc
class __$MessageDataModelCopyWithImpl<$Res>
    implements _$MessageDataModelCopyWith<$Res> {
  __$MessageDataModelCopyWithImpl(this._self, this._then);

  final _MessageDataModel _self;
  final $Res Function(_MessageDataModel) _then;

/// Create a copy of MessageDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? username = freezed,Object? clientName = freezed,Object? title = freezed,Object? message = freezed,Object? type = freezed,Object? oldBikeNumber = freezed,Object? newBikeNumber = freezed,Object? returnedStatus = freezed,Object? pushRequested = freezed,Object? createdAt = freezed,Object? legacyNotificationId = freezed,Object? legacyPath = freezed,}) {
  return _then(_MessageDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,oldBikeNumber: freezed == oldBikeNumber ? _self.oldBikeNumber : oldBikeNumber // ignore: cast_nullable_to_non_nullable
as String?,newBikeNumber: freezed == newBikeNumber ? _self.newBikeNumber : newBikeNumber // ignore: cast_nullable_to_non_nullable
as String?,returnedStatus: freezed == returnedStatus ? _self.returnedStatus : returnedStatus // ignore: cast_nullable_to_non_nullable
as String?,pushRequested: freezed == pushRequested ? _self.pushRequested : pushRequested // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,legacyNotificationId: freezed == legacyNotificationId ? _self.legacyNotificationId : legacyNotificationId // ignore: cast_nullable_to_non_nullable
as String?,legacyPath: freezed == legacyPath ? _self.legacyPath : legacyPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
