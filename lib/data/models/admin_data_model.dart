import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_data_model.freezed.dart';
part 'admin_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class AdminDataModel with _$AdminDataModel {
  const factory AdminDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? username,
    String? password,
  }) = _AdminDataModel;

  factory AdminDataModel.fromJson(Map<String, dynamic> json) =>
      _$AdminDataModelFromJson(json);
}
