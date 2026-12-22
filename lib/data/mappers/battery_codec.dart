import 'package:ebike_admin/domain/entities/battery.dart';

/// Flat Firestore list uses a reserved leading # marker for a main battery.
List<Battery> decodeBatteries(List<String> stored) {
  final decoded = stored.map((value) {
    final main = value.startsWith('#');
    return Battery(id: main ? value.substring(1) : value, isMain: main);
  }).toList();
  // Persisted malformed values are not silently dropped or reclassified.
  final validated = validateBatteries(decoded);
  if (!sameBatteries(decoded, validated)) {
    throw const FormatException('Invalid saved battery list.');
  }
  return validated;
}

List<String> encodeBatteries(List<Battery> batteries) =>
    validateBatteries(batteries)
        .map((battery) => battery.isMain ? '#${battery.id}' : battery.id)
        .toList();

/// Until backfill is verified, fallback only when the new field is absent.
/// The old first slot is not evidence that the battery is main.
List<Battery> decodeLegacyBatteries(String? first, String? second) =>
    List.unmodifiable([
      for (final id in [first, second])
        if (id != null && id.trim().isNotEmpty) Battery(id: id.trim()),
    ]);

/// Distinguish an absent field (rollout fallback) from a corrupt present
/// field; never replace the latter with old slots or silently coerce it.
Object? readBatteryList(Map<dynamic, dynamic> json, String key) {
  if (!json.containsKey(key)) return null;
  final value = json[key];
  if (value is! List || value.any((item) => item is! String)) {
    throw const FormatException('Invalid saved battery list.');
  }
  return value;
}
