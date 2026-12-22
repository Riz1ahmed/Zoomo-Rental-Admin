import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/data/mappers/record_codecs.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ebike_admin/data/mappers/firestore_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'message_data_model.freezed.dart';
part 'message_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class MessageDataModel with _$MessageDataModel {
  const factory MessageDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? clientId,
    String? username,
    String? clientName,
    String? title,
    String? message,
    @JsonKey(fromJson: optionalString) String? type,
    String? oldBikeNumber,
    String? newBikeNumber,
    String? returnedStatus,
    bool? pushRequested,
    @FirestoreTimestampConverter() Timestamp? createdAt,
    String? legacyNotificationId,
    String? legacyPath,
  }) = _MessageDataModel;

  factory MessageDataModel.fromJson(Map<String, dynamic> json) =>
      _$MessageDataModelFromJson(json);
}

extension MessageDataModelEntity on MessageDataModel {
  ClientNotification toEntity({String? clientId, PageCursor? cursor}) {
    return ClientNotification(
      id: id,
      clientId: clientId ?? this.clientId ?? '',
      title: title ?? '',
      message: message ?? '',
      createdAt: recordInstant(createdAt),
      cursor: cursor,
      username: username,
      clientName: clientName ?? '',
    );
  }
}

ClientNotification notificationFromDoc(
  String clientId,
  QueryDocumentSnapshot<Map<String, dynamic>> doc,
) =>
    MessageDataModel.fromJson(doc.data())
        .copyWith(id: doc.id)
        .toEntity(clientId: clientId, cursor: FirestorePageCursor(doc));
