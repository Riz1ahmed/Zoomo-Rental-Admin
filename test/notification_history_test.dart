import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/presentation/messages/notification_history_screen.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ClientNotification _notification(String clientId, int index, int minute) {
  return ClientNotification(
    id: index.toString().padLeft(4, '0'),
    clientId: clientId,
    title: '$clientId notification $index',
    message: 'Test message',
    createdAt: RecordInstant.fromDate(
      DateTime(2026, 12, 19).add(Duration(minutes: minute)),
    ),
  );
}

List<ClientNotification> _batch(
  List<ClientNotification> source,
  ClientNotification? after,
  int limit,
) {
  final sorted = [...source]..sort(ClientNotification.newestFirst);
  final start = after == null
      ? 0
      : sorted.indexWhere((item) => item.id == after.id) + 1;
  return sorted.skip(start).take(limit).toList();
}

class _FakeFirestoreService implements FirestoreService {
  final _clients = [
    ClientModel(id: 'alice', username: 'alice', fullName: 'Alice'),
    ClientModel(id: 'bob', username: 'bob', fullName: 'Bob'),
  ];

  @override
  Stream<List<ClientModel>> watchClients() => Stream.value(_clients);

  @override
  Future<int> notificationCount(List<String> clientIds) async =>
      clientIds.isEmpty ? 2 : clientIds.length;

  @override
  NotificationHistoryPager notificationHistory(List<String> clientIds) =>
      NotificationHistoryPager(
        clientIds.isEmpty ? ['alice', 'bob'] : clientIds,
        (id, after, limit) async =>
            _batch([_notification(id, 1, 1)], after, limit),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'Global history pages use one bounded query and keep cursor on retry',
    () async {
      final source = [
        for (var i = 0; i < 30; i++) _notification('alice', i, i),
      ];
      final cursors = <ClientNotification?>[];
      var failNext = false;
      final pager = NotificationHistoryPager.global((after, limit) async {
        cursors.add(after);
        if (failNext) {
          failNext = false;
          throw StateError('offline');
        }
        return _batch(source, after, limit);
      });
      final first = await pager.nextPage();
      expect(first.items.length, 25);
      expect(cursors.length, 1);
      failNext = true;
      await expectLater(pager.nextPage(), throwsStateError);
      final last = await pager.nextPage();
      expect(last.items.length, 5);
      expect(last.hasMore, false);
      expect(cursors[1], same(cursors[2]));
      expect((await pager.nextPage()).items, isEmpty);
      expect(cursors.length, 3);
    },
  );

  test(
    'Merges every notification across pages in newest-first order',
    () async {
      final data = {
        'alice': [
          for (var i = 0; i < 53; i++) _notification('alice', i, i * 2),
        ],
        'bob': [for (var i = 0; i < 41; i++) _notification('bob', i, i * 3)],
        'empty': <ClientNotification>[],
      };
      final pager = NotificationHistoryPager(
        data.keys.toList(),
        (id, after, limit) async => _batch(data[id]!, after, limit),
      );
      final actual = <ClientNotification>[];
      bool hasMore = true;
      while (hasMore) {
        final page = await pager.nextPage();
        expect(page.items.length, lessThanOrEqualTo(25));
        actual.addAll(page.items);
        hasMore = page.hasMore;
      }
      final expected = data.values.expand((items) => items).toList()
        ..sort(ClientNotification.newestFirst);
      expect(actual, expected);
      expect(
        actual.map((item) => '${item.clientId}/${item.id}').toSet().length,
        94,
      );
    },
  );

  test('Retry keeps notifications when a subsequent batch fails', () async {
    final data = [for (var i = 0; i < 35; i++) _notification('alice', i, i)];
    bool fail = true;
    final pager = NotificationHistoryPager(['alice', 'empty'], (
      id,
      after,
      limit,
    ) async {
      if (id == 'empty') return [];
      if (after != null && fail) {
        fail = false;
        throw StateError('Temporary network error');
      }
      return _batch(data, after, limit);
    });

    await expectLater(pager.nextPage(), throwsStateError);
    final first = await pager.nextPage();
    final second = await pager.nextPage();
    expect([
      ...first.items,
      ...second.items,
    ], [...data]..sort(ClientNotification.newestFirst));
    expect(second.hasMore, isFalse);
  });

  testWidgets(
    'Client history opens prefiltered and can switch to all clients',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: NotificationHistoryScreen(
              initialClientId: 'bob',
              firestore: _FakeFirestoreService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('bob notification 1'), findsOneWidget);
      expect(find.text('alice notification 1'), findsNothing);
      expect(find.text('1 message'), findsOneWidget);
      expect(find.text('To: Bob @bob'), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Riders').last);
      await tester.pumpAndSettle();
      expect(find.text('alice notification 1'), findsOneWidget);
      expect(find.text('bob notification 1'), findsOneWidget);
      expect(find.text('2 messages'), findsOneWidget);
    },
  );
}
