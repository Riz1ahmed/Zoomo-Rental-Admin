import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/data/models/record_codecs.dart';

class BikeMapper {
  /// Keep prior legacy aliases and fail-closed fallback for unknown/missing values.
  static BikeStatus statusFromString(String? value) => switch (value) {
    'free' || 'available' => BikeStatus.available,
    'assigned' || 'rented' => BikeStatus.rented,
    'sold' => BikeStatus.sold,
    _ => BikeStatus.unavailable,
  };

  static String statusToString(BikeStatus status) => status.name;

  static Bike fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Bike(
      id: doc.id,
      color: data['color'] ?? 'black',
      mainBatteryId: data['mainBatteryId'] ?? '',
      status: statusFromString(data['status'] as String?),
      notes: data['notes'] ?? '',
      createdAt: recordInstant(data['createdAt'] as Timestamp?),
      updatedAt: recordInstant(data['updatedAt'] as Timestamp?),
    );
  }
}
