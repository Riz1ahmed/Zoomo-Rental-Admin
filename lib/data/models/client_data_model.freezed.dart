// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientDataModel {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String? get username; String? get password; String? get fullName; String? get phone; String? get bikeNumber; String? get battery1; String? get battery2;@JsonKey(readValue: readBatteryList) List<String>? get batteries; String? get rentalAmount; String? get referrerName; String? get referrerPhone; String? get address; String? get passportUrl; String? get recepisseUrl; String? get domicileUrl; String? get status; String? get inactivePreviousStatus;@JsonKey(fromJson: legacyBoolean) bool? get showRentalAmount;@JsonKey(fromJson: strictOptionalInt) int? get paymentDayOfMonth;@FirestoreTimestampConverter() Timestamp? get nextPaymentDate;@FirestoreTimestampConverter() Timestamp? get createdAt;@FirestoreTimestampConverter() Timestamp? get infoUpdatedAt;@FirestoreTimestampConverter() Timestamp? get inactivatedAt;@FirestoreTimestampConverter() Timestamp? get reactivatedAt;
/// Create a copy of ClientDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientDataModelCopyWith<ClientDataModel> get copyWith => _$ClientDataModelCopyWithImpl<ClientDataModel>(this as ClientDataModel, _$identity);

  /// Serializes this ClientDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.bikeNumber, _this.bikeNumber) || other.bikeNumber == _this.bikeNumber)&&(identical(other.battery1, _this.battery1) || other.battery1 == _this.battery1)&&(identical(other.battery2, _this.battery2) || other.battery2 == _this.battery2)&&const DeepCollectionEquality().equals(other.batteries, _this.batteries)&&(identical(other.rentalAmount, _this.rentalAmount) || other.rentalAmount == _this.rentalAmount)&&(identical(other.referrerName, _this.referrerName) || other.referrerName == _this.referrerName)&&(identical(other.referrerPhone, _this.referrerPhone) || other.referrerPhone == _this.referrerPhone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.passportUrl, _this.passportUrl) || other.passportUrl == _this.passportUrl)&&(identical(other.recepisseUrl, _this.recepisseUrl) || other.recepisseUrl == _this.recepisseUrl)&&(identical(other.domicileUrl, _this.domicileUrl) || other.domicileUrl == _this.domicileUrl)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.inactivePreviousStatus, _this.inactivePreviousStatus) || other.inactivePreviousStatus == _this.inactivePreviousStatus)&&(identical(other.showRentalAmount, _this.showRentalAmount) || other.showRentalAmount == _this.showRentalAmount)&&(identical(other.paymentDayOfMonth, _this.paymentDayOfMonth) || other.paymentDayOfMonth == _this.paymentDayOfMonth)&&(identical(other.nextPaymentDate, _this.nextPaymentDate) || other.nextPaymentDate == _this.nextPaymentDate)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.infoUpdatedAt, _this.infoUpdatedAt) || other.infoUpdatedAt == _this.infoUpdatedAt)&&(identical(other.inactivatedAt, _this.inactivatedAt) || other.inactivatedAt == _this.inactivatedAt)&&(identical(other.reactivatedAt, _this.reactivatedAt) || other.reactivatedAt == _this.reactivatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientDataModel;
  return Object.hashAll([runtimeType,_this.id,_this.username,_this.password,_this.fullName,_this.phone,_this.bikeNumber,_this.battery1,_this.battery2,const DeepCollectionEquality().hash(_this.batteries),_this.rentalAmount,_this.referrerName,_this.referrerPhone,_this.address,_this.passportUrl,_this.recepisseUrl,_this.domicileUrl,_this.status,_this.inactivePreviousStatus,_this.showRentalAmount,_this.paymentDayOfMonth,_this.nextPaymentDate,_this.createdAt,_this.infoUpdatedAt,_this.inactivatedAt,_this.reactivatedAt]);
}

@override
String toString() {
  final _this = this as ClientDataModel;
  return 'ClientDataModel(id: ${_this.id}, username: ${_this.username}, password: ${_this.password}, fullName: ${_this.fullName}, phone: ${_this.phone}, bikeNumber: ${_this.bikeNumber}, battery1: ${_this.battery1}, battery2: ${_this.battery2}, batteries: ${_this.batteries}, rentalAmount: ${_this.rentalAmount}, referrerName: ${_this.referrerName}, referrerPhone: ${_this.referrerPhone}, address: ${_this.address}, passportUrl: ${_this.passportUrl}, recepisseUrl: ${_this.recepisseUrl}, domicileUrl: ${_this.domicileUrl}, status: ${_this.status}, inactivePreviousStatus: ${_this.inactivePreviousStatus}, showRentalAmount: ${_this.showRentalAmount}, paymentDayOfMonth: ${_this.paymentDayOfMonth}, nextPaymentDate: ${_this.nextPaymentDate}, createdAt: ${_this.createdAt}, infoUpdatedAt: ${_this.infoUpdatedAt}, inactivatedAt: ${_this.inactivatedAt}, reactivatedAt: ${_this.reactivatedAt})';
}


}

/// @nodoc
abstract mixin class $ClientDataModelCopyWith<$Res>  {
  factory $ClientDataModelCopyWith(ClientDataModel value, $Res Function(ClientDataModel) _then) = _$ClientDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? username, String? password, String? fullName, String? phone, String? bikeNumber, String? battery1, String? battery2,@JsonKey(readValue: readBatteryList) List<String>? batteries, String? rentalAmount, String? referrerName, String? referrerPhone, String? address, String? passportUrl, String? recepisseUrl, String? domicileUrl, String? status, String? inactivePreviousStatus,@JsonKey(fromJson: legacyBoolean) bool? showRentalAmount,@JsonKey(fromJson: strictOptionalInt) int? paymentDayOfMonth,@FirestoreTimestampConverter() Timestamp? nextPaymentDate,@FirestoreTimestampConverter() Timestamp? createdAt,@FirestoreTimestampConverter() Timestamp? infoUpdatedAt,@FirestoreTimestampConverter() Timestamp? inactivatedAt,@FirestoreTimestampConverter() Timestamp? reactivatedAt
});




}
/// @nodoc
class _$ClientDataModelCopyWithImpl<$Res>
    implements $ClientDataModelCopyWith<$Res> {
  _$ClientDataModelCopyWithImpl(this._self, this._then);

  final ClientDataModel _self;
  final $Res Function(ClientDataModel) _then;

/// Create a copy of ClientDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? username = freezed,Object? password = freezed,Object? fullName = freezed,Object? phone = freezed,Object? bikeNumber = freezed,Object? battery1 = freezed,Object? battery2 = freezed,Object? batteries = freezed,Object? rentalAmount = freezed,Object? referrerName = freezed,Object? referrerPhone = freezed,Object? address = freezed,Object? passportUrl = freezed,Object? recepisseUrl = freezed,Object? domicileUrl = freezed,Object? status = freezed,Object? inactivePreviousStatus = freezed,Object? showRentalAmount = freezed,Object? paymentDayOfMonth = freezed,Object? nextPaymentDate = freezed,Object? createdAt = freezed,Object? infoUpdatedAt = freezed,Object? inactivatedAt = freezed,Object? reactivatedAt = freezed,}) {
  return _then(ClientDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,bikeNumber: freezed == bikeNumber ? _self.bikeNumber : bikeNumber // ignore: cast_nullable_to_non_nullable
as String?,battery1: freezed == battery1 ? _self.battery1 : battery1 // ignore: cast_nullable_to_non_nullable
as String?,battery2: freezed == battery2 ? _self.battery2 : battery2 // ignore: cast_nullable_to_non_nullable
as String?,batteries: freezed == batteries ? _self.batteries : batteries // ignore: cast_nullable_to_non_nullable
as List<String>?,rentalAmount: freezed == rentalAmount ? _self.rentalAmount : rentalAmount // ignore: cast_nullable_to_non_nullable
as String?,referrerName: freezed == referrerName ? _self.referrerName : referrerName // ignore: cast_nullable_to_non_nullable
as String?,referrerPhone: freezed == referrerPhone ? _self.referrerPhone : referrerPhone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,passportUrl: freezed == passportUrl ? _self.passportUrl : passportUrl // ignore: cast_nullable_to_non_nullable
as String?,recepisseUrl: freezed == recepisseUrl ? _self.recepisseUrl : recepisseUrl // ignore: cast_nullable_to_non_nullable
as String?,domicileUrl: freezed == domicileUrl ? _self.domicileUrl : domicileUrl // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,inactivePreviousStatus: freezed == inactivePreviousStatus ? _self.inactivePreviousStatus : inactivePreviousStatus // ignore: cast_nullable_to_non_nullable
as String?,showRentalAmount: freezed == showRentalAmount ? _self.showRentalAmount : showRentalAmount // ignore: cast_nullable_to_non_nullable
as bool?,paymentDayOfMonth: freezed == paymentDayOfMonth ? _self.paymentDayOfMonth : paymentDayOfMonth // ignore: cast_nullable_to_non_nullable
as int?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,infoUpdatedAt: freezed == infoUpdatedAt ? _self.infoUpdatedAt : infoUpdatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,inactivatedAt: freezed == inactivatedAt ? _self.inactivatedAt : inactivatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reactivatedAt: freezed == reactivatedAt ? _self.reactivatedAt : reactivatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientDataModel].
extension ClientDataModelPatterns on ClientDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientDataModel value)  $default,){
final _that = this;
switch (_that) {
case _ClientDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _ClientDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password,  String? fullName,  String? phone,  String? bikeNumber,  String? battery1,  String? battery2, @JsonKey(readValue: readBatteryList)  List<String>? batteries,  String? rentalAmount,  String? referrerName,  String? referrerPhone,  String? address,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl,  String? status,  String? inactivePreviousStatus, @JsonKey(fromJson: legacyBoolean)  bool? showRentalAmount, @JsonKey(fromJson: strictOptionalInt)  int? paymentDayOfMonth, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? infoUpdatedAt, @FirestoreTimestampConverter()  Timestamp? inactivatedAt, @FirestoreTimestampConverter()  Timestamp? reactivatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientDataModel() when $default != null:
return $default(_that.id,_that.username,_that.password,_that.fullName,_that.phone,_that.bikeNumber,_that.battery1,_that.battery2,_that.batteries,_that.rentalAmount,_that.referrerName,_that.referrerPhone,_that.address,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl,_that.status,_that.inactivePreviousStatus,_that.showRentalAmount,_that.paymentDayOfMonth,_that.nextPaymentDate,_that.createdAt,_that.infoUpdatedAt,_that.inactivatedAt,_that.reactivatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password,  String? fullName,  String? phone,  String? bikeNumber,  String? battery1,  String? battery2, @JsonKey(readValue: readBatteryList)  List<String>? batteries,  String? rentalAmount,  String? referrerName,  String? referrerPhone,  String? address,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl,  String? status,  String? inactivePreviousStatus, @JsonKey(fromJson: legacyBoolean)  bool? showRentalAmount, @JsonKey(fromJson: strictOptionalInt)  int? paymentDayOfMonth, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? infoUpdatedAt, @FirestoreTimestampConverter()  Timestamp? inactivatedAt, @FirestoreTimestampConverter()  Timestamp? reactivatedAt)  $default,) {final _that = this;
switch (_that) {
case _ClientDataModel():
return $default(_that.id,_that.username,_that.password,_that.fullName,_that.phone,_that.bikeNumber,_that.battery1,_that.battery2,_that.batteries,_that.rentalAmount,_that.referrerName,_that.referrerPhone,_that.address,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl,_that.status,_that.inactivePreviousStatus,_that.showRentalAmount,_that.paymentDayOfMonth,_that.nextPaymentDate,_that.createdAt,_that.infoUpdatedAt,_that.inactivatedAt,_that.reactivatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String? username,  String? password,  String? fullName,  String? phone,  String? bikeNumber,  String? battery1,  String? battery2, @JsonKey(readValue: readBatteryList)  List<String>? batteries,  String? rentalAmount,  String? referrerName,  String? referrerPhone,  String? address,  String? passportUrl,  String? recepisseUrl,  String? domicileUrl,  String? status,  String? inactivePreviousStatus, @JsonKey(fromJson: legacyBoolean)  bool? showRentalAmount, @JsonKey(fromJson: strictOptionalInt)  int? paymentDayOfMonth, @FirestoreTimestampConverter()  Timestamp? nextPaymentDate, @FirestoreTimestampConverter()  Timestamp? createdAt, @FirestoreTimestampConverter()  Timestamp? infoUpdatedAt, @FirestoreTimestampConverter()  Timestamp? inactivatedAt, @FirestoreTimestampConverter()  Timestamp? reactivatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ClientDataModel() when $default != null:
return $default(_that.id,_that.username,_that.password,_that.fullName,_that.phone,_that.bikeNumber,_that.battery1,_that.battery2,_that.batteries,_that.rentalAmount,_that.referrerName,_that.referrerPhone,_that.address,_that.passportUrl,_that.recepisseUrl,_that.domicileUrl,_that.status,_that.inactivePreviousStatus,_that.showRentalAmount,_that.paymentDayOfMonth,_that.nextPaymentDate,_that.createdAt,_that.infoUpdatedAt,_that.inactivatedAt,_that.reactivatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientDataModel implements ClientDataModel {
  const _ClientDataModel({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', this.username, this.password, this.fullName, this.phone, this.bikeNumber, this.battery1, this.battery2, @JsonKey(readValue: readBatteryList)  List<String>? batteries, this.rentalAmount, this.referrerName, this.referrerPhone, this.address, this.passportUrl, this.recepisseUrl, this.domicileUrl, this.status, this.inactivePreviousStatus, @JsonKey(fromJson: legacyBoolean) this.showRentalAmount, @JsonKey(fromJson: strictOptionalInt) this.paymentDayOfMonth, @FirestoreTimestampConverter() this.nextPaymentDate, @FirestoreTimestampConverter() this.createdAt, @FirestoreTimestampConverter() this.infoUpdatedAt, @FirestoreTimestampConverter() this.inactivatedAt, @FirestoreTimestampConverter() this.reactivatedAt}): _batteries = batteries;
  factory _ClientDataModel.fromJson(Map<String, dynamic> json) => _$ClientDataModelFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String? username;
@override final  String? password;
@override final  String? fullName;
@override final  String? phone;
@override final  String? bikeNumber;
@override final  String? battery1;
@override final  String? battery2;
 final  List<String>? _batteries;
@override@JsonKey(readValue: readBatteryList) List<String>? get batteries {
  final value = _batteries;
  if (value == null) return null;
  if (_batteries is EqualUnmodifiableListView) return _batteries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? rentalAmount;
@override final  String? referrerName;
@override final  String? referrerPhone;
@override final  String? address;
@override final  String? passportUrl;
@override final  String? recepisseUrl;
@override final  String? domicileUrl;
@override final  String? status;
@override final  String? inactivePreviousStatus;
@override@JsonKey(fromJson: legacyBoolean) final  bool? showRentalAmount;
@override@JsonKey(fromJson: strictOptionalInt) final  int? paymentDayOfMonth;
@override@FirestoreTimestampConverter() final  Timestamp? nextPaymentDate;
@override@FirestoreTimestampConverter() final  Timestamp? createdAt;
@override@FirestoreTimestampConverter() final  Timestamp? infoUpdatedAt;
@override@FirestoreTimestampConverter() final  Timestamp? inactivatedAt;
@override@FirestoreTimestampConverter() final  Timestamp? reactivatedAt;

/// Create a copy of ClientDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientDataModelCopyWith<_ClientDataModel> get copyWith => __$ClientDataModelCopyWithImpl<_ClientDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.bikeNumber, bikeNumber) || other.bikeNumber == bikeNumber)&&(identical(other.battery1, battery1) || other.battery1 == battery1)&&(identical(other.battery2, battery2) || other.battery2 == battery2)&&const DeepCollectionEquality().equals(other.batteries, _batteries)&&(identical(other.rentalAmount, rentalAmount) || other.rentalAmount == rentalAmount)&&(identical(other.referrerName, referrerName) || other.referrerName == referrerName)&&(identical(other.referrerPhone, referrerPhone) || other.referrerPhone == referrerPhone)&&(identical(other.address, address) || other.address == address)&&(identical(other.passportUrl, passportUrl) || other.passportUrl == passportUrl)&&(identical(other.recepisseUrl, recepisseUrl) || other.recepisseUrl == recepisseUrl)&&(identical(other.domicileUrl, domicileUrl) || other.domicileUrl == domicileUrl)&&(identical(other.status, status) || other.status == status)&&(identical(other.inactivePreviousStatus, inactivePreviousStatus) || other.inactivePreviousStatus == inactivePreviousStatus)&&(identical(other.showRentalAmount, showRentalAmount) || other.showRentalAmount == showRentalAmount)&&(identical(other.paymentDayOfMonth, paymentDayOfMonth) || other.paymentDayOfMonth == paymentDayOfMonth)&&(identical(other.nextPaymentDate, nextPaymentDate) || other.nextPaymentDate == nextPaymentDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.infoUpdatedAt, infoUpdatedAt) || other.infoUpdatedAt == infoUpdatedAt)&&(identical(other.inactivatedAt, inactivatedAt) || other.inactivatedAt == inactivatedAt)&&(identical(other.reactivatedAt, reactivatedAt) || other.reactivatedAt == reactivatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,username,password,fullName,phone,bikeNumber,battery1,battery2,const DeepCollectionEquality().hash(_batteries),rentalAmount,referrerName,referrerPhone,address,passportUrl,recepisseUrl,domicileUrl,status,inactivePreviousStatus,showRentalAmount,paymentDayOfMonth,nextPaymentDate,createdAt,infoUpdatedAt,inactivatedAt,reactivatedAt]);
}

@override
String toString() {
    return 'ClientDataModel(id: $id, username: $username, password: $password, fullName: $fullName, phone: $phone, bikeNumber: $bikeNumber, battery1: $battery1, battery2: $battery2, batteries: $batteries, rentalAmount: $rentalAmount, referrerName: $referrerName, referrerPhone: $referrerPhone, address: $address, passportUrl: $passportUrl, recepisseUrl: $recepisseUrl, domicileUrl: $domicileUrl, status: $status, inactivePreviousStatus: $inactivePreviousStatus, showRentalAmount: $showRentalAmount, paymentDayOfMonth: $paymentDayOfMonth, nextPaymentDate: $nextPaymentDate, createdAt: $createdAt, infoUpdatedAt: $infoUpdatedAt, inactivatedAt: $inactivatedAt, reactivatedAt: $reactivatedAt)';
}


}

/// @nodoc
abstract mixin class _$ClientDataModelCopyWith<$Res> implements $ClientDataModelCopyWith<$Res> {
  factory _$ClientDataModelCopyWith(_ClientDataModel value, $Res Function(_ClientDataModel) _then) = __$ClientDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String? username, String? password, String? fullName, String? phone, String? bikeNumber, String? battery1, String? battery2,@JsonKey(readValue: readBatteryList) List<String>? batteries, String? rentalAmount, String? referrerName, String? referrerPhone, String? address, String? passportUrl, String? recepisseUrl, String? domicileUrl, String? status, String? inactivePreviousStatus,@JsonKey(fromJson: legacyBoolean) bool? showRentalAmount,@JsonKey(fromJson: strictOptionalInt) int? paymentDayOfMonth,@FirestoreTimestampConverter() Timestamp? nextPaymentDate,@FirestoreTimestampConverter() Timestamp? createdAt,@FirestoreTimestampConverter() Timestamp? infoUpdatedAt,@FirestoreTimestampConverter() Timestamp? inactivatedAt,@FirestoreTimestampConverter() Timestamp? reactivatedAt
});




}
/// @nodoc
class __$ClientDataModelCopyWithImpl<$Res>
    implements _$ClientDataModelCopyWith<$Res> {
  __$ClientDataModelCopyWithImpl(this._self, this._then);

  final _ClientDataModel _self;
  final $Res Function(_ClientDataModel) _then;

/// Create a copy of ClientDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? username = freezed,Object? password = freezed,Object? fullName = freezed,Object? phone = freezed,Object? bikeNumber = freezed,Object? battery1 = freezed,Object? battery2 = freezed,Object? batteries = freezed,Object? rentalAmount = freezed,Object? referrerName = freezed,Object? referrerPhone = freezed,Object? address = freezed,Object? passportUrl = freezed,Object? recepisseUrl = freezed,Object? domicileUrl = freezed,Object? status = freezed,Object? inactivePreviousStatus = freezed,Object? showRentalAmount = freezed,Object? paymentDayOfMonth = freezed,Object? nextPaymentDate = freezed,Object? createdAt = freezed,Object? infoUpdatedAt = freezed,Object? inactivatedAt = freezed,Object? reactivatedAt = freezed,}) {
  return _then(_ClientDataModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,bikeNumber: freezed == bikeNumber ? _self.bikeNumber : bikeNumber // ignore: cast_nullable_to_non_nullable
as String?,battery1: freezed == battery1 ? _self.battery1 : battery1 // ignore: cast_nullable_to_non_nullable
as String?,battery2: freezed == battery2 ? _self.battery2 : battery2 // ignore: cast_nullable_to_non_nullable
as String?,batteries: freezed == batteries ? _self._batteries : batteries // ignore: cast_nullable_to_non_nullable
as List<String>?,rentalAmount: freezed == rentalAmount ? _self.rentalAmount : rentalAmount // ignore: cast_nullable_to_non_nullable
as String?,referrerName: freezed == referrerName ? _self.referrerName : referrerName // ignore: cast_nullable_to_non_nullable
as String?,referrerPhone: freezed == referrerPhone ? _self.referrerPhone : referrerPhone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,passportUrl: freezed == passportUrl ? _self.passportUrl : passportUrl // ignore: cast_nullable_to_non_nullable
as String?,recepisseUrl: freezed == recepisseUrl ? _self.recepisseUrl : recepisseUrl // ignore: cast_nullable_to_non_nullable
as String?,domicileUrl: freezed == domicileUrl ? _self.domicileUrl : domicileUrl // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,inactivePreviousStatus: freezed == inactivePreviousStatus ? _self.inactivePreviousStatus : inactivePreviousStatus // ignore: cast_nullable_to_non_nullable
as String?,showRentalAmount: freezed == showRentalAmount ? _self.showRentalAmount : showRentalAmount // ignore: cast_nullable_to_non_nullable
as bool?,paymentDayOfMonth: freezed == paymentDayOfMonth ? _self.paymentDayOfMonth : paymentDayOfMonth // ignore: cast_nullable_to_non_nullable
as int?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as Timestamp?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,infoUpdatedAt: freezed == infoUpdatedAt ? _self.infoUpdatedAt : infoUpdatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,inactivatedAt: freezed == inactivatedAt ? _self.inactivatedAt : inactivatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,reactivatedAt: freezed == reactivatedAt ? _self.reactivatedAt : reactivatedAt // ignore: cast_nullable_to_non_nullable
as Timestamp?,
  ));
}


}

// dart format on
