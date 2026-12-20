import 'package:cloud_firestore/cloud_firestore.dart';

class Bike {
  final String id;
  final String color;
  final String mainBatteryId;
  final String status;
  final String notes;

  const Bike(
      {required this.id,
      required this.color,
      required this.mainBatteryId,
      required this.status,
      this.notes = ''});

  factory Bike.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Bike(
        id: doc.id,
        color: data['color'] ?? 'black',
        mainBatteryId: data['mainBatteryId'] ?? '',
        status: data['status'] ?? 'busy',
        notes: data['notes'] ?? '');
  }
}
