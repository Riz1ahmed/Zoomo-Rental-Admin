import 'package:ebike_admin/domain/entities/record_instant.dart';

/// Inventory lifecycle. Rented bikes are changed through client assignment.
enum BikeStatus { available, rented, unavailable, sold }

class Bike {
  final String id;
  final String color;
  final String mainBatteryId;
  final BikeStatus status;
  final String notes;
  final RecordInstant? createdAt;
  final RecordInstant? updatedAt;

  const Bike({
    required this.id,
    required this.color,
    required this.mainBatteryId,
    required this.status,
    this.notes = '',
    this.createdAt,
    this.updatedAt,
  });
}
