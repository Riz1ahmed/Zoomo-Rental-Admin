// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bike_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BikeDataModel _$BikeDataModelFromJson(
  Map<String, dynamic> json,
) => _BikeDataModel(
  color: json['color'] as String?,
  mainBatteryId: json['mainBatteryId'] as String?,
  status: json['status'] as String?,
  notes: json['notes'] as String?,
  createdAt: const FirestoreTimestampConverter().fromJson(json['createdAt']),
  updatedAt: const FirestoreTimestampConverter().fromJson(json['updatedAt']),
);

Map<String, dynamic> _$BikeDataModelToJson(
  _BikeDataModel instance,
) => <String, dynamic>{
  'color': ?instance.color,
  'mainBatteryId': ?instance.mainBatteryId,
  'status': ?instance.status,
  'notes': ?instance.notes,
  'createdAt': ?const FirestoreTimestampConverter().toJson(instance.createdAt),
  'updatedAt': ?const FirestoreTimestampConverter().toJson(instance.updatedAt),
};
