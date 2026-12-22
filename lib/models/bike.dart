import 'package:cloud_firestore/cloud_firestore.dart';

class Bike {
  static String normalizeStatus(String? status) => switch (status) {
        'free' || 'available' => 'available',
        'assigned' || 'rented' => 'rented',
        'sold' => 'sold',
        _ => 'unavailable',
      };

  final String id;
  final String color;
  final String mainBatteryId;
  final String status;
  final String notes;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const Bike(
      {required this.id,
      required this.color,
      required this.mainBatteryId,
      required this.status,
      this.notes = '', this.createdAt, this.updatedAt});

  factory Bike.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Bike(
        id: doc.id,
        color: data['color'] ?? 'black',
        mainBatteryId: data['mainBatteryId'] ?? '',
        status: normalizeStatus(data['status'] as String?),
        notes: data['notes'] ?? '', createdAt: data['createdAt'] as Timestamp?, updatedAt: data['updatedAt'] as Timestamp?);
  }
}
