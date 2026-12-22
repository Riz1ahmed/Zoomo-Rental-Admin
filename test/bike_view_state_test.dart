import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/bikes/bike_change_notifier.dart';
import 'package:ebike_admin/presentation/bikes/bike_editor_notifier.dart';
import 'package:ebike_admin/presentation/bikes/bike_view_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bike = Bike(
    id: 'A',
    color: 'white',
    mainBatteryId: 'B',
    status: BikeStatus.rented,
  );
  test('rented row provides existing visual mapping and assigned section', () {
    const row = BikeRowView(bike);
    expect(row.status.label, 'Rented');
    expect(row.status.color, Colors.red.shade700);
    expect(row.showAssignedClients, isTrue);
    expect(row.color.label, 'White');
    expect(row.batteryLabel, 'Battery: B');
    expect(row.hasNotes, isFalse);
  });

  test('status options exclude rented, and filters keep inventory order', () {
    expect(bikeSelectableStatuses.map((item) => item.value), [
      BikeStatus.available,
      BikeStatus.unavailable,
      BikeStatus.sold,
    ]);
    final chips = bikeFilterChips(BikeStatus.sold);
    expect(chips.map((item) => item.label), [
      'All',
      'Available',
      'Rented',
      'Unavailable',
      'Sold',
    ]);
    expect(chips.where((item) => item.selected).single.value, BikeStatus.sold);
  });

  test(
    'editor state keeps status read-only and availability feedback separate',
    () {
      const editor = BikeEditorState(
        editing: true,
        color: 'white',
        status: BikeStatus.rented,
      );
      expect(editor.idReadOnly, isTrue);
      expect(editor.statusReadOnly, isTrue);
      expect(editor.canSave, isTrue);
      final existing = editor.copyWith(idRequest: const AsyncData(false));
      expect(existing.canSave, isFalse);
      expect(existing.availabilityColor, Colors.red);
      expect(
        existing.availability,
        'Already exists. Please use a different ID.',
      );
      final saving = editor.copyWith(saveRequest: const AsyncLoading<void>());
      expect(saving.canSave, isFalse);
      expect(saving.fieldsEnabled, isFalse);
      expect(saving.saveLabel, 'Saving…');
    },
  );

  test(
    'change state prepares return vs assignment prompts and disabled state',
    () {
      final client = ClientModel(
        id: 'a',
        username: 'alice',
        password: '',
        bikeNumber: 'OLD-1',
      );
      final change = BikeChangeState(client: client, selected: bike);
      expect(change.prompt, 'Assign A to alice?');
      expect(change.showReturnedStatus, isTrue);
      expect(change.returnedBikeLabel, 'Returned bike: OLD-1');
      final returning = BikeChangeState(client: client, selected: null);
      expect(returning.title, 'Return Bike');
      expect(returning.prompt, 'Return OLD-1?');
      expect(
        returning.copyWith(request: const AsyncLoading<void>()).canInteract,
        isFalse,
      );
    },
  );
}
