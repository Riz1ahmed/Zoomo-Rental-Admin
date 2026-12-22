// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentDataModel _$PaymentDataModelFromJson(Map<String, dynamic> json) =>
    _PaymentDataModel(
      clientId: json['clientId'] as String?,
      username: json['username'] as String?,
      clientName: json['clientName'] as String?,
      billingMonth: json['billingMonth'] as String?,
      amount: json['amount'] as String?,
      notificationId: json['notificationId'] as String?,
      dueDate: const FirestoreTimestampConverter().fromJson(json['dueDate']),
      confirmedAt: const FirestoreTimestampConverter().fromJson(
        json['confirmedAt'],
      ),
      nextPaymentDate: const FirestoreTimestampConverter().fromJson(
        json['nextPaymentDate'],
      ),
    );

Map<String, dynamic> _$PaymentDataModelToJson(_PaymentDataModel instance) =>
    <String, dynamic>{
      'clientId': ?instance.clientId,
      'username': ?instance.username,
      'clientName': ?instance.clientName,
      'billingMonth': ?instance.billingMonth,
      'amount': ?instance.amount,
      'notificationId': ?instance.notificationId,
      'dueDate': ?const FirestoreTimestampConverter().toJson(instance.dueDate),
      'confirmedAt': ?const FirestoreTimestampConverter().toJson(
        instance.confirmedAt,
      ),
      'nextPaymentDate': ?const FirestoreTimestampConverter().toJson(
        instance.nextPaymentDate,
      ),
    };
