import 'package:ebike_admin/core/utils/bike_id_utils.dart';
import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';

typedef BikeStatusView = ({String label, Color color, Color background});
typedef BikeColorView = ({
  String label,
  Color color,
  Color background,
  Color? borderColor,
});
typedef BikeStatusOption = ({BikeStatus value, String label});
typedef BikeColorOption = ({String value, String label});
typedef BikeFilterChip = ({BikeStatus? value, String label, bool selected});
typedef BikeClientRow = ({
  String id,
  String title,
  String username,
  bool usernameOnly,
});

BikeStatusView bikeStatusView(BikeStatus status) => switch (status) {
  BikeStatus.available => (
    label: 'Available',
    color: Colors.green.shade800,
    background: const Color(0xFFE4F1E6),
  ),
  BikeStatus.rented => (
    label: 'Rented',
    color: Colors.red.shade700,
    background: const Color(0xFFFCE8E6),
  ),
  BikeStatus.unavailable => (
    label: 'Unavailable',
    color: Colors.amber.shade900,
    background: const Color(0xFFFFF4D9),
  ),
  BikeStatus.sold => (
    label: 'Sold',
    color: Colors.grey.shade700,
    background: const Color(0xFFF0F1EE),
  ),
};

BikeColorView bikeColorView(String color) => color == 'white'
    ? (
        label: 'White',
        color: Colors.white,
        background: RentalDesign.ink,
        borderColor: null,
      )
    : (
        label: 'Black',
        color: Colors.black,
        background: RentalDesign.background,
        borderColor: RentalDesign.muted.withValues(alpha: 0.45),
      );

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

/// Join the same complete rider snapshot used by the rest of the Admin app.
/// Ambiguous records (even when one username is blank) never produce a handle.
Map<String, String> assignedBikeHandles(List<ClientModel> riders) {
  final byBike = <String, String?>{};
  for (final rider in riders) {
    final id = normalizeBikeId(rider.bikeNumber);
    if (id.isEmpty) continue;
    if (byBike.containsKey(id)) {
      byBike[id] = null;
    } else {
      byBike[id] = usernameDisplay(rider.username);
    }
  }
  return {
    for (final entry in byBike.entries)
      if (entry.value != null && entry.value!.isNotEmpty)
        entry.key: entry.value!,
  };
}

class BikeRowView {
  final Bike bike;
  final String? assignedUsername;
  const BikeRowView(this.bike, {this.assignedUsername});

  factory BikeRowView.inList(Bike bike, Map<String, String> assigned) =>
      BikeRowView(
        bike,
        assignedUsername: bike.status == BikeStatus.rented
            ? assigned[normalizeBikeId(bike.id)]
            : null,
      );

  String get id => bike.id;
  BikeStatusView get status => bikeStatusView(bike.status);
  BikeColorView get color => bikeColorView(bike.color);
  bool get hasNotes => bike.notes.isNotEmpty;
  bool get canChangeStatus => BikeUseCases.canChangeStatus(bike);
  List<BikeStatusOption> get statusOptions => bikeSelectableStatuses;
  bool isCurrentStatus(BikeStatus value) => bike.status == value;
  bool get showAssignedClients => bike.status == BikeStatus.rented;
  String get notes => hasNotes ? bike.notes : 'No notes added';
  ({String title, String message}) statusConfirmation(BikeStatus target) =>
      switch (target) {
        BikeStatus.available => (
          title: 'Mark bike as available?',
          message: '$id will be available for rental.',
        ),
        BikeStatus.unavailable => (
          title: 'Mark bike as unavailable?',
          message: '$id will not be available for rental.',
        ),
        BikeStatus.sold => (
          title: 'Mark bike as sold?',
          message: '$id will no longer be available for rental.',
        ),
        BikeStatus.rented => throw ArgumentError('Assign the bike to rent it.'),
      };
  String get deleteTitle => 'Delete bike ${bike.id}?';
}

BikeClientRow bikeClientRow(ClientModel client) => (
  id: client.id,
  title: client.fullName.isEmpty ? client.username : client.fullName,
  username: client.username,
  usernameOnly: client.fullName.isEmpty,
);
