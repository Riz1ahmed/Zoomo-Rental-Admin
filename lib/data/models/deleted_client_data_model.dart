import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ebike_admin/data/mappers/firestore_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'deleted_client_data_model.freezed.dart';
part 'deleted_client_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class DeletedClientDataModel with _$DeletedClientDataModel {
  const factory DeletedClientDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? cleanupStatus,
    @FirestoreTimestampConverter() Timestamp? deletedAt,
    @FirestoreTimestampConverter() Timestamp? cleanedAt,
  }) = _DeletedClientDataModel;

  factory DeletedClientDataModel.fromJson(Map<String, dynamic> json) =>
      _$DeletedClientDataModelFromJson(json);
}
