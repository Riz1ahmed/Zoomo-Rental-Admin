import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';
import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

class _Bikes extends BikeService {
  _Bikes() : super(MemoryFirestore());
  final items = const [
    Bike(
      id: 'FREE-1',
      color: 'white',
      mainBatteryId: 'BAT-1',
      status: BikeStatus.available,
    ),
    Bike(
      id: 'BUSY-1',
      color: 'black',
      mainBatteryId: 'BAT-2',
      status: BikeStatus.unavailable,
    ),
    Bike(
      id: 'ASSIGNED-1',
      color: 'black',
      mainBatteryId: 'BAT-3',
      status: BikeStatus.rented,
    ),
    Bike(
      id: 'SOLD-1',
      color: 'white',
      mainBatteryId: 'BAT-4',
      status: BikeStatus.sold,
    ),
  ];
  String? deletedId;
  @override
  Future<void> deleteBike(String id, {Bike? expectedBike}) async {
    deletedId = id;
  }

  String? savedId;
  String? assignedId;
  BikeStatus? returned;
  @override
  Future<bool> idAvailable(String id) async => normalize(id) != 'TAKEN';
  String normalize(String id) => BikeService.normalizeId(id);
  @override
  Stream<List<Bike>> watchBikes() => Stream.value(items);
  @override
  Future<void> createBike({
    required String id,
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    String notes = '',
  }) async {
    savedId = normalize(id);
  }

  @override
  Future<void> changeBike({
    required String clientId,
    required String expectedOldId,
    required String newId,
    required BikeStatus returnedStatus,
  }) async {
    assignedId = newId;
    returned = returnedStatus;
  }
}

class _Firestore extends FirestoreService {
  final _Bikes service;
  _Firestore(this.service) : super(firestore: MemoryFirestore());
  @override
  BikeService get bikes => service;
}

void main() {
  testWidgets('Add bike shows availability and rejects an existing ID', (
    tester,
  ) async {
    final service = _Bikes();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: BikeEditorScreen(service: service)),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'taken');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(
      find.text('Already exists. Please use a different ID.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Save Bike'),
          )
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextFormField).first, 'new-1');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('ID available'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bike picker only lists free bikes', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: BikesScreen(firestore: _Firestore(_Bikes()), picking: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('FREE-1'), findsOneWidget);
    expect(find.text('BUSY-1'), findsNothing);
    expect(find.text('ASSIGNED-1'), findsNothing);
    expect(find.text('SOLD-1'), findsNothing);
  });

  testWidgets('Bike list filters by status and searches battery IDs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: BikesScreen(firestore: _Firestore(_Bikes()))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('BUSY-1'), findsOneWidget);
    expect(find.text('FREE-1'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), 'BAT-3');
    await tester.pumpAndSettle();
    expect(find.text('ASSIGNED-1'), findsOneWidget);
    expect(find.text('BUSY-1'), findsNothing);
  });

  testWidgets(
    'Change dialog allows Unavailable for the returned bike on a narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _Bikes();
      final firestore = _Firestore(service);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showBikeChange(
                    context,
                    firestore,
                    ClientModel(
                      id: 'alice',
                      username: 'alice',
                      password: '',
                      bikeNumber: 'OLD-1',
                    ),
                  ),
                  child: const Text('Change'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('FREE-1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Available'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unavailable').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(service.assignedId, 'FREE-1');
      expect(service.returned, BikeStatus.unavailable);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('List delete requires confirmation and can be cancelled', (
    tester,
  ) async {
    final service = _Bikes();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: BikesScreen(firestore: _Firestore(service))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bike actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Bike'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.deletedId, isNull);
    await tester.tap(find.byTooltip('Bike actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Bike'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Delete'))
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'wrong',
    );
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Delete'))
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'FREE-1',
    );
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(service.deletedId, 'FREE-1');
  });

  testWidgets('Sold filter and badges fit a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: BikesScreen(firestore: _Firestore(_Bikes()))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sold'));
    await tester.pumpAndSettle();
    expect(find.text('SOLD-1'), findsOneWidget);
    expect(find.byType(BikeStatusBadge), findsOneWidget);
    expect(find.byType(BikeColorLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
