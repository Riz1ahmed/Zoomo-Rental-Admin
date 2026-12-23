import 'package:ebike_admin/core/errors/user_visible_error.dart';

/// A client's battery, independent of the database marker encoding.
class Battery {
  final String id;
  final bool isMain;
  const Battery({required this.id, this.isMain = false});

  @override
  bool operator ==(Object other) =>
      other is Battery && id == other.id && isMain == other.isMain;

  @override
  int get hashCode => Object.hash(id, isMain);
}

bool sameBatteries(List<Battery> a, List<Battery> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// New edits may not contain blank IDs, duplicate IDs, or the storage marker.
List<Battery> validateBatteries(List<Battery> values) {
  final ids = <String>{};
  final result = <Battery>[];
  for (final battery in values) {
    final id = battery.id.trim();
    if (id.isEmpty) {
      throw const UserVisibleFormatException(
        'Enter a battery ID or remove the empty row.',
      );
    }
    if (id.startsWith('#')) {
      throw const UserVisibleFormatException(
        'Battery IDs cannot start with #.',
      );
    }
    if (!ids.add(id)) {
      throw const UserVisibleFormatException('Battery IDs must be unique.');
    }
    result.add(Battery(id: id, isMain: battery.isMain));
  }
  return List.unmodifiable(result);
}

/// Human-readable receipt for the resulting assigned list (no storage marker).
String batteryUpdateMessage(List<Battery> batteries) {
  if (batteries.isEmpty) return 'No batteries assigned.';
  return 'Assigned batteries: ${batteries.map((battery) => battery.isMain ? '${battery.id} (Main)' : battery.id).join(', ')}.';
}
