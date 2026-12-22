import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/data/models/client_mapper.dart';
import 'package:ebike_admin/presentation/clients/client_list_view.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_view.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/typed_delete_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ClientModel client(
  String id,
  ClientStatus status, {
  String fullName = '',
  String phone = '',
  String bikeNumber = '',
  DateTime? due,
}) => ClientModel(
  id: id,
  username: id,
  password: '',
  status: status,
  fullName: fullName,
  phone: phone,
  bikeNumber: bikeNumber,
  nextPaymentDate: due,
);

void main() {
  test(
    'client status mapper round trips and preserves missing/unknown fallback',
    () {
      for (final status in ClientStatus.values) {
        expect(
          ClientMapper.statusFromString(ClientMapper.statusToString(status)),
          status,
        );
      }
      expect(ClientMapper.statusFromString(null), ClientStatus.pendingInfo);
      expect(
        ClientMapper.statusFromString('unknown'),
        ClientStatus.pendingInfo,
      );
    },
  );
  test('client rows have prepared labels, subtitle, and status color', () {
    final row = ClientListRowView.fromClient(
      client(
        'alice',
        ClientStatus.pendingConfirmation,
        phone: '123',
        bikeNumber: 'A',
      ),
    );
    expect(row.title, 'alice');
    expect(row.subtitle, '123 • Bike: A');
    expect(row.badge.label, 'Needs Confirmation');
    expect(row.badge.color, AppColors.warning);
    expect(
      ClientListRowView.fromClient(
        client('bob', ClientStatus.blocked, fullName: 'Bob'),
      ).badge.color,
      AppColors.danger,
    );
  });
  test(
    'dashboard aggregation excludes inactive clients except inactive total',
    () {
      final now = DateTime(2026, 12, 22);
      final view = DashboardView.fromClients([
        client('active', ClientStatus.active, due: now),
        client('inactive', ClientStatus.inactive, due: now),
        client('blocked', ClientStatus.blocked),
      ], now);
      final counts = {
        for (final summary in view.summaries) summary.filter: summary.value,
      };
      expect(counts[ClientFilter.all], 2);
      expect(counts[ClientFilter.dueSoon], 1);
      expect(counts[ClientFilter.inactive], 1);
      expect(view.messageScopeKey, '["active","blocked","inactive"]');
    },
  );
  test(
    'typed confirmation requires exact identifier and uses AsyncValue error',
    () async {
      final c = ProviderContainer.test();
      final p = typedDeleteProvider((Object(), 'alice'));
      final sub = c.listen(p, (_, __) {});
      final n = c.read(p.notifier);
      n.type('Alice');
      expect(c.read(p).canDelete, false);
      n.type('alice');
      expect(c.read(p).canDelete, true);
      expect(await n.delete(() async => throw StateError('Changed')), false);
      expect(c.read(p).request.hasError, true);
      expect(c.read(p).error, 'Changed');
      expect(c.read(p).canDelete, true);
      expect(await n.delete(() async {}), true);
      sub.close();
    },
  );
}
