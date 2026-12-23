import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/bikes/bike_change_notifier.dart';
import 'package:ebike_admin/presentation/bikes/bike_editor_notifier.dart';
import 'package:ebike_admin/presentation/bikes/bike_list_notifier.dart';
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
  test('Bike handle index skips empty and ambiguous records and only used for rented bikes', () {
    final riders = [
      ClientModel(id: 'r', username: '@rider', bikeNumber: 'a'),
      ClientModel(id: 'b1', username: 'one', bikeNumber: 'B'),
      ClientModel(id: 'b2', username: '', bikeNumber: 'b'),
      ClientModel(id: 'c', username: '', bikeNumber: 'C'),
    ];
    final index = assignedBikeHandles(riders);
    expect(index, {'A': '@rider'});
    expect(BikeRowView.inList(bike, index).assignedUsername, '@rider');
    expect(
      BikeRowView.inList(
        const Bike(
          id: 'A',
          color: 'white',
          mainBatteryId: '',
          status: BikeStatus.available,
        ),
        index,
      ).assignedUsername,
      isNull,
    );
  });
  test('rented row provides existing visual mapping and assigned section', () {
    const row = BikeRowView(bike);
    expect(row.status.label, 'Rented');
    expect(row.status.color, Colors.red.shade700);
    expect(row.showAssignedClients, isTrue);
    expect(row.color.label, 'White');
    expect(row.hasNotes, isFalse);
    expect(row.notes, 'No notes added');
  });

  test('white and black artwork contrast; unrecognized colors retain black fallback', () {
    expect(bikeColorView('white'), (
      label: 'White',
      color: Colors.white,
      background: RentalDesign.ink,
      borderColor: null,
    ));
    expect(bikeColorView('black'), (
      label: 'Black',
      color: Colors.black,
      background: RentalDesign.background,
      borderColor: RentalDesign.muted.withValues(alpha: 0.45),
    ));
    expect(bikeColorView('unknown'), bikeColorView('black'));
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

  test('inventory header reflects filtered count and picker mode', () {
    const inventory = BikeListViewState(
      picking: false,
      status: BikeStatus.rented,
      rows: AsyncData([BikeRowView(bike)]),
    );
    expect(inventory.title, 'Bikes');
    expect(inventory.subtitle, 'Manage your fleet');
    expect(inventory.countLabel, '1 bike');
    expect(inventory.showActions, isTrue);
    const picker = BikeListViewState(
      picking: true,
      status: null,
      rows: AsyncData([]),
    );
    expect(picker.countLabel, '0 bikes');
    expect(picker.subtitle, isNull);
    expect(picker.showActions, isFalse);
    expect(picker.title, 'Choose an Available Bike');
  });

  test('add-bike state keeps availability feedback and saving separate', () {
    const editor = BikeEditorState(
      color: 'white',
      status: BikeStatus.available,
    );
    expect(editor.idReadOnly, isFalse);
    expect(editor.canSave, isTrue);
    final existing = editor.copyWith(idRequest: const AsyncData(false));
    expect(existing.canSave, isFalse);
    expect(existing.availabilityColor, Colors.red);
    expect(existing.availability, 'Already exists. Please use a different ID.');
    final saving = editor.copyWith(saveRequest: const AsyncLoading<void>());
    expect(saving.canSave, isFalse);
    expect(saving.fieldsEnabled, isFalse);
    expect(saving.saveLabel, 'Saving…');
  });

  test(
    'change state prepares return vs assignment prompts and disabled state',
    () {
      final client = ClientModel(
        id: 'a',
        username: 'alice',

        bikeNumber: 'OLD-1',
      );
      final change = BikeChangeState(client: client, selected: bike);
      expect(change.prompt, 'Assign A to alice?');
      expect(change.showReturnedStatus, isTrue);
      expect(change.returnedBikeLabel, 'Returned bike: OLD-1');
      final returning = BikeChangeState(client: client, selected: null);
      expect(returning.title, 'Return Bike');
      expect(returning.prompt, isNull);
      expect(returning.returnedBikeLabel, 'Bike ID: OLD-1');
      expect(
        returning.notificationHint,
        'The rider will receive a notification after the bike is returned.',
      );
      expect(
        returning.copyWith(request: const AsyncLoading<void>()).canInteract,
        isFalse,
      );
    },
  );
}
