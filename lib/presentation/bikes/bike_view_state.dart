import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:flutter/material.dart';

typedef BikeStatusView = ({String label, Color color});
typedef BikeColorView = ({String label, Color color});
typedef BikeStatusOption = ({BikeStatus value, String label});
typedef BikeColorOption = ({String value, String label});
typedef BikeFilterChip = ({BikeStatus? value, String label, bool selected});
typedef BikeClientRow = ({String id, String title, String username});

BikeStatusView bikeStatusView(BikeStatus status) => switch (status) {
  BikeStatus.available => (label: 'Available', color: Colors.green.shade800),
  BikeStatus.rented => (label: 'Rented', color: Colors.red.shade700),
  BikeStatus.unavailable => (
    label: 'Unavailable',
    color: Colors.amber.shade900,
  ),
  BikeStatus.sold => (label: 'Sold', color: Colors.grey.shade700),
};

BikeColorView bikeColorView(String color) => color == 'white'
    ? (label: 'White', color: Colors.white)
    : (label: 'Black', color: Colors.black);

const bikeSelectableStatuses = [
  (value: BikeStatus.available, label: 'Available'),
  (value: BikeStatus.unavailable, label: 'Unavailable'),
  (value: BikeStatus.sold, label: 'Sold'),
];

const bikeColorOptions = [
  (value: 'black', label: 'Black'),
  (value: 'white', label: 'White'),
];

List<BikeFilterChip> bikeFilterChips(BikeStatus? selected) => [
  (value: null, label: 'All', selected: selected == null),
  for (final value in BikeStatus.values)
    (
      value: value,
      label: bikeStatusView(value).label,
      selected: selected == value,
    ),
];

class BikeRowView {
  final Bike bike;
  const BikeRowView(this.bike);

  String get id => bike.id;
  String get batteryLabel => 'Battery: ${bike.mainBatteryId}';
  String get batteryId => bike.mainBatteryId;
  BikeStatusView get status => bikeStatusView(bike.status);
  BikeColorView get color => bikeColorView(bike.color);
  bool get hasNotes => bike.notes.isNotEmpty;
  bool get showAssignedClients => bike.status == BikeStatus.rented;
  String get notes => bike.notes;
  String get deleteTitle => 'Delete bike ${bike.id}?';
}

BikeClientRow bikeClientRow(ClientModel client) => (
  id: client.id,
  title: client.fullName.isEmpty ? client.username : client.fullName,
  username: client.username,
);
