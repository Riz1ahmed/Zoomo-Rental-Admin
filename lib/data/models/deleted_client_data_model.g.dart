// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deleted_client_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeletedClientDataModel _$DeletedClientDataModelFromJson(
  Map<String, dynamic> json,
) => _DeletedClientDataModel(
  cleanupStatus: json['cleanupStatus'] as String?,
  deletedAt: const FirestoreTimestampConverter().fromJson(json['deletedAt']),
  cleanedAt: const FirestoreTimestampConverter().fromJson(json['cleanedAt']),
);

Map<String, dynamic> _$DeletedClientDataModelToJson(
  _DeletedClientDataModel instance,
) => <String, dynamic>{
  'cleanupStatus': ?instance.cleanupStatus,
  'deletedAt': ?const FirestoreTimestampConverter().toJson(instance.deletedAt),
  'cleanedAt': ?const FirestoreTimestampConverter().toJson(instance.cleanedAt),
};
