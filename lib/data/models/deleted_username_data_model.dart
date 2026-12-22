import 'package:freezed_annotation/freezed_annotation.dart';

part 'deleted_username_data_model.freezed.dart';
part 'deleted_username_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class DeletedUsernameDataModel with _$DeletedUsernameDataModel {
  const factory DeletedUsernameDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? clientId,
  }) = _DeletedUsernameDataModel;

  factory DeletedUsernameDataModel.fromJson(Map<String, dynamic> json) =>
      _$DeletedUsernameDataModelFromJson(json);
}
