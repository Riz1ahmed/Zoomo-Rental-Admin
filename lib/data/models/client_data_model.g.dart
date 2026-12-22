// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientDataModel _$ClientDataModelFromJson(Map<String, dynamic> json) =>
    _ClientDataModel(
      username: json['username'] as String?,
      password: json['password'] as String?,
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      bikeNumber: json['bikeNumber'] as String?,
      battery1: json['battery1'] as String?,
      battery2: json['battery2'] as String?,
      batteries: (readBatteryList(json, 'batteries') as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      rentalAmount: json['rentalAmount'] as String?,
      referrerName: json['referrerName'] as String?,
      referrerPhone: json['referrerPhone'] as String?,
      address: json['address'] as String?,
      passportUrl: json['passportUrl'] as String?,
      recepisseUrl: json['recepisseUrl'] as String?,
      domicileUrl: json['domicileUrl'] as String?,
      status: json['status'] as String?,
      inactivePreviousStatus: json['inactivePreviousStatus'] as String?,
      showRentalAmount: legacyBoolean(json['showRentalAmount']),
      paymentDayOfMonth: strictOptionalInt(json['paymentDayOfMonth']),
      nextPaymentDate: const FirestoreTimestampConverter().fromJson(
        json['nextPaymentDate'],
      ),
      createdAt: const FirestoreTimestampConverter().fromJson(
        json['createdAt'],
      ),
      infoUpdatedAt: const FirestoreTimestampConverter().fromJson(
        json['infoUpdatedAt'],
      ),
      inactivatedAt: const FirestoreTimestampConverter().fromJson(
        json['inactivatedAt'],
      ),
      reactivatedAt: const FirestoreTimestampConverter().fromJson(
        json['reactivatedAt'],
      ),
    );

Map<String, dynamic> _$ClientDataModelToJson(
  _ClientDataModel instance,
) => <String, dynamic>{
  'username': ?instance.username,
  'password': ?instance.password,
  'fullName': ?instance.fullName,
  'phone': ?instance.phone,
  'bikeNumber': ?instance.bikeNumber,
  'battery1': ?instance.battery1,
  'battery2': ?instance.battery2,
  'batteries': ?instance.batteries,
  'rentalAmount': ?instance.rentalAmount,
  'referrerName': ?instance.referrerName,
  'referrerPhone': ?instance.referrerPhone,
  'address': ?instance.address,
  'passportUrl': ?instance.passportUrl,
  'recepisseUrl': ?instance.recepisseUrl,
  'domicileUrl': ?instance.domicileUrl,
  'status': ?instance.status,
  'inactivePreviousStatus': ?instance.inactivePreviousStatus,
  'showRentalAmount': ?instance.showRentalAmount,
  'paymentDayOfMonth': ?instance.paymentDayOfMonth,
  'nextPaymentDate': ?const FirestoreTimestampConverter().toJson(
    instance.nextPaymentDate,
  ),
  'createdAt': ?const FirestoreTimestampConverter().toJson(instance.createdAt),
  'infoUpdatedAt': ?const FirestoreTimestampConverter().toJson(
    instance.infoUpdatedAt,
  ),
  'inactivatedAt': ?const FirestoreTimestampConverter().toJson(
    instance.inactivatedAt,
  ),
  'reactivatedAt': ?const FirestoreTimestampConverter().toJson(
    instance.reactivatedAt,
  ),
};
