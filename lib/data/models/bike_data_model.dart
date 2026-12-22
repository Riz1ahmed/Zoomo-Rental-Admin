import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/data/mappers/record_codecs.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ebike_admin/data/mappers/firestore_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bike_data_model.freezed.dart';
part 'bike_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class BikeDataModel with _$BikeDataModel {
  const factory BikeDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? color,
    String? mainBatteryId,
    String? status,
    String? notes,
    @FirestoreTimestampConverter() Timestamp? createdAt,
    @FirestoreTimestampConverter() Timestamp? updatedAt,
  }) = _BikeDataModel;

  factory BikeDataModel.fromJson(Map<String, dynamic> json) =>
      _$BikeDataModelFromJson(json);
}

BikeStatus bikeStatusFromString(String? value) => switch (value) {
  'free' || 'available' => BikeStatus.available,
  'assigned' || 'rented' => BikeStatus.rented,
  'sold' => BikeStatus.sold,
  _ => BikeStatus.unavailable,
};

String bikeStatusToString(BikeStatus status) => status.name;

extension BikeDataModelEntity on BikeDataModel {
  Bike toEntity() {
    return Bike(
      id: id,
      color: color ?? 'black',
      mainBatteryId: mainBatteryId ?? '',
      status: bikeStatusFromString(status),
      notes: notes ?? '',
      createdAt: recordInstant(createdAt),
      updatedAt: recordInstant(updatedAt),
    );
  }
}

Bike bikeFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
    BikeDataModel.fromJson(doc.data()!).copyWith(id: doc.id).toEntity();
