import 'dart:async';

import 'package:ebike_admin/presentation/common/widgets/rental_surface.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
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
      notes: 'Free bike note',
      status: BikeStatus.available,
    ),
    Bike(
      id: 'BUSY-1',
      color: 'black',
      mainBatteryId: 'BAT-2',
      notes: 'Busy bike note',
      status: BikeStatus.unavailable,
    ),
    Bike(
      id: 'ASSIGNED-1',
      color: 'black',
      mainBatteryId: 'BAT-3',
      notes: 'Assigned bike note',
      status: BikeStatus.rented,
    ),
    Bike(
      id: 'SOLD-1',
      color: 'white',
      mainBatteryId: 'BAT-4',
      notes: '',
      status: BikeStatus.sold,
    ),
  ];
  String? deletedId;
  @override
  Future<void> deleteBike(String id, {Bike? expectedBike}) async {
    deletedId = id;
  }

  String? savedId;
  BikeStatus? updatedStatus;
  int statusUpdates = 0;
  int noteUpdates = 0;
  String? savedNotes;
  Bike? reviewedNotes;
  @override
  Future<void> updateBikeNotes(Bike original, String notes) async {
    noteUpdates++;
    reviewedNotes = original;
    savedNotes = notes;
  }

  @override
  Future<void> updateBikeStatus(Bike original, BikeStatus status) async {
    statusUpdates++;
    updatedStatus = status;
  }

  @override
  Stream<Bike?> watchBike(String id) =>
      Stream.value(items.where((bike) => bike.id == id).firstOrNull);
  @override
  Stream<List<ClientModel>> watchBikeClients(String id) => Stream.value(
    id == 'ASSIGNED-1'
        ? [
            ClientModel(
              id: 'demo-client',
              username: 'demo',
              fullName: 'Demo Client',
              bikeNumber: id,
            ),
          ]
        : [],
  );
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

class _RiderListRepository extends _Firestore {
  _RiderListRepository(super.service);
  final riders = StreamController<List<ClientModel>>.broadcast();
  int riderWatches = 0;

  @override
  Stream<List<ClientModel>> watchClients() {
    riderWatches++;
    return riders.stream;
  }
}

void main() {
  testWidgets(
    'Rented bike list adds only a current unique rider handle, italic and narrow-safe',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _RiderListRepository(_Bikes());
      addTearDown(repo.riders.close);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: BikesScreen(firestore: repo)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ASSIGNED-1'), findsOneWidget);
      expect(find.text('Black · @sample'), findsNothing);
      final rider = ClientModel(
        id: 'r1',
        username: 'sample',
        fullName: 'Sample Rider',
        bikeNumber: 'ASSIGNED-1',
      );
      repo.riders.add([
        rider,
        ClientModel(id: 'stale', username: 'stale', bikeNumber: 'FREE-1'),
      ]);
      await tester.pumpAndSettle();
      final display = find.text('Black · @sample');
      expect(display, findsOneWidget);
      final span = tester.widget<Text>(display).textSpan! as TextSpan;
      final handle = span.children!.last as TextSpan;
      expect(handle.style!.fontStyle, FontStyle.italic);
      expect(handle.style!.fontWeight, FontWeight.w400);
      expect(find.textContaining('@stale'), findsNothing);
      expect(find.text('Sample Rider'), findsNothing);
      repo.riders.add([
        ClientModel(id: 'r1', username: 'long_' * 25, bikeNumber: 'ASSIGNED-1'),
      ]);
      await tester.pumpAndSettle();
      final longHandle = find.textContaining('Black · @long_');
      expect(longHandle, findsOneWidget);
      expect(tester.widget<Text>(longHandle).overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
      repo.riders.add([
        rider,
        ClientModel(id: 'r2', username: 'duplicate', bikeNumber: 'assigned-1'),
      ]);
      await tester.pumpAndSettle();
      expect(find.textContaining('Black · @'), findsNothing);
      repo.riders.add([rider]);
      await tester.pumpAndSettle();
      expect(display, findsOneWidget);
      repo.riders.add([]);
      await tester.pumpAndSettle();
      expect(display, findsNothing);
      expect(repo.riderWatches, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Return Bike dialog separates assigned ID from dropdown label and field',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        final service = _Bikes(), repo = _Firestore(service);
        final client = ClientModel(
          id: 'example',
          username: 'example',

          bikeNumber: 'ASSIGNED-1',
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () =>
                        showBikeChange(context, repo, client, returnOnly: true),
                    child: const Text('Open return'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open return'));
        await tester.pumpAndSettle();
        final assigned = find.text('Bike ID: ASSIGNED-1');
        expect(find.text('Return Bike'), findsOneWidget);
        expect(find.textContaining('ASSIGNED-1'), findsOneWidget);
        expect(
          find.text(
            'The rider will receive a notification after the bike is returned.',
          ),
          findsOneWidget,
        );
        final label = find.text('Returned bike status');
        final field = find.byKey(const ValueKey('returned-bike-status-field'));
        expect(
          tester.getRect(label).top - tester.getRect(assigned).bottom,
          greaterThanOrEqualTo(12),
        );
        expect(
          tester.getRect(field).top - tester.getRect(label).bottom,
          greaterThanOrEqualTo(6),
        );
        expect(
          tester
              .widget<DropdownButtonFormField<BikeStatus>>(field)
              .initialValue,
          BikeStatus.available,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(service.assignedId, isNull);
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    },
  );
  testWidgets(
    'Bike artwork uses physical bike color with contrasting tile and no color dot',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: BikesScreen(firestore: _Firestore(_Bikes())),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (id, label, foreground, background) in [
        ('FREE-1', 'White', Colors.white, RentalDesign.ink),
        ('BUSY-1', 'Black', Colors.black, RentalDesign.background),
      ]) {
        final card = find
            .ancestor(of: find.text(id), matching: find.byType(Card))
            .first;
        final icon = find.descendant(
          of: card,
          matching: find.byIcon(Icons.pedal_bike_rounded),
        );
        expect(icon, findsOneWidget);
        expect(tester.widget<Icon>(icon).color, foreground);
        final tile = find
            .ancestor(
              of: icon,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).color == background,
              ),
            )
            .first;
        expect(tile, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.text(label)),
          findsOneWidget,
        );
        final decoration =
            tester.widget<Container>(tile).decoration! as BoxDecoration;
        if (foreground == Colors.black) {
          expect(
            (decoration.border! as Border).top.color,
            RentalDesign.muted.withValues(alpha: 0.45),
          );
          expect((decoration.border! as Border).top.width, 1);
        } else {
          expect(decoration.border, isNull);
        }
        final dot = find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).shape == BoxShape.circle,
          ),
        );
        expect(dot, findsNothing);
      }
    },
  );
  testWidgets('Add bike shows availability and rejects an existing ID', (
    tester,
  ) async {
    final service = _Bikes();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: AddBikeScreen(service: service)),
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

  testWidgets(
    'Notes may be added, changed or cleared without changing bike status',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _Bikes();
      for (final (id, note, status) in [
        ('ASSIGNED-1', 'Assigned bike note', BikeStatus.rented),
        ('SOLD-1', '', BikeStatus.sold),
        ('FREE-1', 'Free bike note', BikeStatus.available),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(id),
            child: MaterialApp(
              home: BikeDetailScreen(
                bikeId: id,
                firestore: _Firestore(service),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final previous = service.noteUpdates;
        await tester.tap(find.text(note.isEmpty ? 'No notes added' : note));
        await tester.pumpAndSettle();
        final field = find.widgetWithText(TextFormField, 'Notes (optional)');
        expect(tester.widget<TextFormField>(field).controller!.text, note);
        await tester.enterText(field, 'unsaved');
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(service.noteUpdates, previous);
        await tester.tap(find.text(note.isEmpty ? 'No notes added' : note));
        await tester.pumpAndSettle();
        final updated = id == 'FREE-1' ? '' : 'New note';
        await tester.enterText(field, updated);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(service.noteUpdates, previous + 1);
        expect(service.savedNotes, updated);
        expect(service.reviewedNotes!.status, status);
        expect(service.statusUpdates, 0);
        expect(find.text('Notes saved'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('General bike editor is absent on details; Delete Bike remains', (
    tester,
  ) async {
    final service = _Bikes();
    for (final id in ['FREE-1', 'ASSIGNED-1']) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(id),
          child: MaterialApp(
            home: BikeDetailScreen(bikeId: id, firestore: _Firestore(service)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit Bike', skipOffstage: false), findsNothing);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.textContaining('Battery:'), findsNothing);
      expect(find.text('Delete Bike'), findsOneWidget);
      expect(find.text('Change Status'), findsNothing);
    }
  });

  testWidgets(
    'Status menu beside badge allows only non-rented statuses and confirms unavailable and sold',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _Bikes();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: BikeDetailScreen(
              bikeId: 'FREE-1',
              firestore: _Firestore(service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final action = find.byTooltip('Change bike status');
      final badge = find.text('Available');
      expect(action, findsOneWidget);
      expect(
        tester.getRect(action).left,
        greaterThan(tester.getRect(badge).right),
      );
      expect(
        (tester.getCenter(action).dy - tester.getCenter(badge).dy).abs(),
        lessThan(2),
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<BikeStatus>), findsNWidgets(3));
      final current = tester.widget<PopupMenuItem<BikeStatus>>(
        find.widgetWithText(PopupMenuItem<BikeStatus>, 'Available'),
      );
      expect(current.enabled, false);
      expect(find.text('Rented'), findsNothing);
      await tester.tap(find.text('Unavailable'));
      await tester.pumpAndSettle();
      expect(find.text('Mark bike as unavailable?'), findsOneWidget);
      expect(service.statusUpdates, 0);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.statusUpdates, 0);
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unavailable'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(service.updatedStatus, BikeStatus.unavailable);
      expect(service.statusUpdates, 1);
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sold'));
      await tester.pumpAndSettle();
      expect(find.text('Mark bike as sold?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.statusUpdates, 1);
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sold'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(service.updatedStatus, BikeStatus.sold);
      expect(service.statusUpdates, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Available transition requires confirmation', (tester) async {
    final service = _Bikes();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: BikeDetailScreen(
            bikeId: 'BUSY-1',
            firestore: _Firestore(service),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> chooseAvailable() async {
      await tester.tap(find.byTooltip('Change bike status'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Available'));
      await tester.pumpAndSettle();
      expect(find.text('Mark bike as available?'), findsOneWidget);
    }

    await chooseAvailable();
    expect(service.statusUpdates, 0);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.statusUpdates, 0);
    await chooseAvailable();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(service.statusUpdates, 1);
    expect(service.updatedStatus, BikeStatus.available);
  });

  testWidgets(
    'Unassigned status menus open; rented dots show a snackbar and prohibit changes',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _Bikes();
      for (final (id, current) in [
        ('FREE-1', BikeStatus.available),
        ('BUSY-1', BikeStatus.unavailable),
        ('SOLD-1', BikeStatus.sold),
        ('ASSIGNED-1', BikeStatus.rented),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(id),
            child: MaterialApp(
              home: BikeDetailScreen(
                bikeId: id,
                firestore: _Firestore(service),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final button = find.byTooltip('Change bike status');
        expect(button, findsOneWidget);
        if (current == BikeStatus.rented) {
          expect(find.byType(PopupMenuButton<BikeStatus>), findsNothing);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.byType(SnackBar), findsOneWidget);
          expect(
            find.text('Return or change this rented bike first.'),
            findsOneWidget,
          );
          expect(find.byType(PopupMenuItem<BikeStatus>), findsNothing);
        } else {
          expect(
            tester
                .widget<PopupMenuButton<BikeStatus>>(
                  find.byType(PopupMenuButton<BikeStatus>),
                )
                .enabled,
            true,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          final choices = tester
              .widgetList<PopupMenuItem<BikeStatus>>(
                find.byType(PopupMenuItem<BikeStatus>),
              )
              .toList();
          expect(choices.map((item) => item.value), [
            BikeStatus.available,
            BikeStatus.unavailable,
            BikeStatus.sold,
          ]);
          for (final choice in choices) {
            expect(choice.enabled, choice.value != current);
          }
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
        }
        expect(service.statusUpdates, 0);
        expect(find.text('Delete Bike'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Assigned client is displayed in a shared rounded card and opens details',
    (tester) async {
      final service = _Bikes();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: BikeDetailScreen(
              bikeId: 'ASSIGNED-1',
              firestore: _Firestore(service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final client = find.text('Demo Client');
      expect(client, findsOneWidget);
      expect(
        find.ancestor(of: client, matching: find.byType(RentalSurface)),
        findsOneWidget,
      );
      final tile = find.ancestor(of: client, matching: find.byType(ListTile));
      expect(tester.widget<ListTile>(tile).onTap, isNotNull);
      await tester.tap(client);
      await tester.pumpAndSettle();
      expect(find.byType(ClientDetailScreen), findsOneWidget);
    },
  );

  testWidgets('Add Bike remains accessible without general metadata editing', (
    tester,
  ) async {
    final service = _Bikes();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: BikesScreen(firestore: _Firestore(service))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add Bike'));
    await tester.pumpAndSettle();
    expect(find.text('Add Bike'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Bike ID'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, 'Notes (optional)'),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextFormField, 'Main Battery ID'), findsNothing);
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

  testWidgets('Bike list filters by status and searches bike notes', (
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
    await tester.enterText(find.byType(TextField), 'Assigned bike note');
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

  testWidgets(
    'List has no menu; detail delete requires confirmation and can be cancelled',
    (tester) async {
      final service = _Bikes();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: BikesScreen(firestore: _Firestore(service))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Bike actions'), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
      await tester.tap(find.text('FREE-1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Bike'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.deletedId, isNull);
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
    },
  );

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
