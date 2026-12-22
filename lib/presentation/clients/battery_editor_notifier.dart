import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/battery.dart';

typedef BatteryDraft = ({Object key, Battery battery});
typedef BatteryEditorArgs = (Object, List<Battery>);

final batteryEditorProvider = NotifierProvider.autoDispose
    .family<BatteryEditorNotifier, List<BatteryDraft>, BatteryEditorArgs>(
      BatteryEditorNotifier.new,
    );

class BatteryEditorNotifier extends Notifier<List<BatteryDraft>> {
  final BatteryEditorArgs args;
  BatteryEditorNotifier(this.args);
  @override
  List<BatteryDraft> build() =>
      args.$2.map((battery) => (key: Object(), battery: battery)).toList();

  void add() =>
      state = [...state, (key: Object(), battery: const Battery(id: ''))];
  void remove(Object key) =>
      state = state.where((row) => row.key != key).toList();
  void editId(Object key, String id) => state = [
    for (final row in state)
      if (row.key == key)
        (key: key, battery: Battery(id: id, isMain: row.battery.isMain))
      else
        row,
  ];
  void setMain(Object key, bool main) => state = [
    for (final row in state)
      if (row.key == key)
        (key: key, battery: Battery(id: row.battery.id, isMain: main))
      else
        row,
  ];
}
