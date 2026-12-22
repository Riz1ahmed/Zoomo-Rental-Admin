// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MessageDataModel _$MessageDataModelFromJson(Map<String, dynamic> json) =>
    _MessageDataModel(
      clientId: json['clientId'] as String?,
      username: json['username'] as String?,
      clientName: json['clientName'] as String?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      type: optionalString(json['type']),
      oldBikeNumber: json['oldBikeNumber'] as String?,
      newBikeNumber: json['newBikeNumber'] as String?,
      returnedStatus: json['returnedStatus'] as String?,
      pushRequested: json['pushRequested'] as bool?,
      createdAt: const FirestoreTimestampConverter().fromJson(
        json['createdAt'],
      ),
      legacyNotificationId: json['legacyNotificationId'] as String?,
      legacyPath: json['legacyPath'] as String?,
    );

Map<String, dynamic> _$MessageDataModelToJson(
  _MessageDataModel instance,
) => <String, dynamic>{
  'clientId': ?instance.clientId,
  'username': ?instance.username,
  'clientName': ?instance.clientName,
  'title': ?instance.title,
  'message': ?instance.message,
  'type': ?instance.type,
  'oldBikeNumber': ?instance.oldBikeNumber,
  'newBikeNumber': ?instance.newBikeNumber,
  'returnedStatus': ?instance.returnedStatus,
  'pushRequested': ?instance.pushRequested,
  'createdAt': ?const FirestoreTimestampConverter().toJson(instance.createdAt),
  'legacyNotificationId': ?instance.legacyNotificationId,
  'legacyPath': ?instance.legacyPath,
};
