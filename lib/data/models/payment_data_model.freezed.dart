// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get clientId; String? get username; String? get clientName; String? get billingMonth; String? get amount; String? get notificationId;@FirestoreTimestampConverter() Timestamp? get dueDate;@FirestoreTimestampConverter() Timestamp? get confirmedAt;@FirestoreTimestampConverter() Timestamp? get nextPaymentDate;
/// Create a copy of PaymentDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentDataModelCopyWith<PaymentDataModel> get copyWith => _$PaymentDataModelCopyWithImpl<PaymentDataModel>(this as PaymentDataModel, _$identity);

  /// Serializes this PaymentDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaymentDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.billingMonth, _this.billingMonth) || other.billingMonth == _this.billingMonth)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.confirmedAt, _this.confirmedAt) || other.confirmedAt == _this.confirmedAt)&&(identical(other.nextPaymentDate, _this.nextPaymentDate) || other.nextPaymentDate == _this.nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentDataModel;
  return Object.hash(runtimeType,_this.id,_this.clientId,_this.username,_this.clientName,_this.billingMonth,_this.amount,_this.notificationId,_this.dueDate,_this.confirmedAt,_this.nextPaymentDate);
}

@override
String toString() {
  final _this = this as PaymentDataModel;
  return 'PaymentDataModel(id: ${_this.id}, clientId: ${_this.clientId}, username: ${_this.username}, clientName: ${_this.clientName}, billingMonth: ${_this.billingMonth}, amount: ${_this.amount}, notificationId: ${_this.notificationId}, dueDate: ${_this.dueDate}, confirmedAt: ${_this.confirmedAt}, nextPaymentDate: ${_this.nextPaymentDate})';
}


}

/// @nodoc
abstract mixin class $PaymentDataModelCopyWith<$Res>  {
  factory $PaymentDataModelCopyWith(PaymentDataModel value, $Res Function(PaymentDataModel) _then) = _$PaymentDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? username, String? clientName, String? billingMonth, String? amount, String? notificationId,@FirestoreTimestampConverter() Timestamp? dueDate,@FirestoreTimestampConverter() Timestamp? confirmedAt,@FirestoreTimestampConverter() Timestamp? nextPaymentDate
});




}
/// @nodoc
class _$PaymentDataModelCopyWithImpl<$Res>
    implements $PaymentDataModelCopyWith<$Res> {
  _$PaymentDataModelCopyWithImpl(this._self, this._then);

  final PaymentDataModel _self;
  final $Res Function(PaymentDataModel) _then;

/// Create a copy of PaymentDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? username = freezed,Object? clientName = freezed,Object? billingMonth = freezed,Object? amount = freezed,Object? notificationId = freezed,Object? dueDate = freezed,Object? confirmedAt = freezed,Object? nextPaymentDate = freezed,}) {
  return _then(PaymentDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,billingMonth: freezed == billingMonth ? _self.billingMonth : billingMonth // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentDataModel].
extension PaymentDataModelPatterns on PaymentDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentDataModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? billingMonth,  String? amount,  String? notificationId, @FirestoreTimestampConverter()  Timestamp? dueDate, @FirestoreTimestampConverter()  Timestamp? confirmedAt, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.billingMonth,_that.amount,_that.notificationId,_that.dueDate,_that.confirmedAt,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? billingMonth,  String? amount,  String? notificationId, @FirestoreTimestampConverter()  Timestamp? dueDate, @FirestoreTimestampConverter()  Timestamp? confirmedAt, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate)  $default,) {final _that = this;
switch (_that) {
case _PaymentDataModel():
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.billingMonth,_that.amount,_that.notificationId,_that.dueDate,_that.confirmedAt,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? clientId,  String? username,  String? clientName,  String? billingMonth,  String? amount,  String? notificationId, @FirestoreTimestampConverter()  Timestamp? dueDate, @FirestoreTimestampConverter()  Timestamp? confirmedAt, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate)?  $default,) {final _that = this;
switch (_that) {
case _PaymentDataModel() when $default != null:
return $default(_that.id,_that.clientId,_that.username,_that.clientName,_that.billingMonth,_that.amount,_that.notificationId,_that.dueDate,_that.confirmedAt,_that.nextPaymentDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentDataModel implements PaymentDataModel {
  const _PaymentDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.clientId, this.username, this.clientName, this.billingMonth, this.amount, this.notificationId, @FirestoreTimestampConverter() this.dueDate, @FirestoreTimestampConverter() this.confirmedAt, @FirestoreTimestampConverter() this.nextPaymentDate});
  factory _PaymentDataModel.fromJson(Map<String, dynamic> json) => _$PaymentDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? clientId;
@override final  String? username;
@override final  String? clientName;
@override final  String? billingMonth;
@override final  String? amount;
@override final  String? notificationId;
@override@FirestoreTimestampConverter() final  Timestamp? dueDate;
@override@FirestoreTimestampConverter() final  Timestamp? confirmedAt;
@override@FirestoreTimestampConverter() final  Timestamp? nextPaymentDate;

/// Create a copy of PaymentDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentDataModelCopyWith<_PaymentDataModel> get copyWith => __$PaymentDataModelCopyWithImpl<_PaymentDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.username, username) || other.username == username)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.billingMonth, billingMonth) || other.billingMonth == billingMonth)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.nextPaymentDate, nextPaymentDate) || other.nextPaymentDate == nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientId,username,clientName,billingMonth,amount,notificationId,dueDate,confirmedAt,nextPaymentDate);
}

@override
String toString() {
    return 'PaymentDataModel(id: $id, clientId: $clientId, username: $username, clientName: $clientName, billingMonth: $billingMonth, amount: $amount, notificationId: $notificationId, dueDate: $dueDate, confirmedAt: $confirmedAt, nextPaymentDate: $nextPaymentDate)';
}


}

/// @nodoc
abstract mixin class _$PaymentDataModelCopyWith<$Res> implements $PaymentDataModelCopyWith<$Res> {
  factory _$PaymentDataModelCopyWith(_PaymentDataModel value, $Res Function(_PaymentDataModel) _then) = __$PaymentDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? clientId, String? username, String? clientName, String? billingMonth, String? amount, String? notificationId,@FirestoreTimestampConverter() Timestamp? dueDate,@FirestoreTimestampConverter() Timestamp? confirmedAt,@FirestoreTimestampConverter() Timestamp? nextPaymentDate
});




}
/// @nodoc
class __$PaymentDataModelCopyWithImpl<$Res>
    implements _$PaymentDataModelCopyWith<$Res> {
  __$PaymentDataModelCopyWithImpl(this._self, this._then);

  final _PaymentDataModel _self;
  final $Res Function(_PaymentDataModel) _then;

/// Create a copy of PaymentDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? username = freezed,Object? clientName = freezed,Object? billingMonth = freezed,Object? amount = freezed,Object? notificationId = freezed,Object? dueDate = freezed,Object? confirmedAt = freezed,Object? nextPaymentDate = freezed,}) {
  return _then(_PaymentDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,billingMonth: freezed == billingMonth ? _self.billingMonth : billingMonth // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}


}

// dart format on
