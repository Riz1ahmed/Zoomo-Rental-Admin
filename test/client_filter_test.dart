import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 18, 15);

  ClientModel client(
      {ClientStatus status = ClientStatus.active, DateTime? due}) {
    return ClientModel(
      id: 'example',
      username: 'example',
      password: '',
      status: status,
      nextPaymentDate: due,
    );
  }

  test('Status filters reflect block and unblock changes', () {
    final active = client();
    final blocked = active.copyWith(status: ClientStatus.blocked);
    final unblocked = blocked.copyWith(status: ClientStatus.active);

    expect(ClientFilter.active.matches(active, now), isTrue);
    expect(ClientFilter.blocked.matches(active, now), isFalse);
    expect(ClientFilter.active.matches(blocked, now), isFalse);
    expect(ClientFilter.blocked.matches(blocked, now), isTrue);
    expect(ClientFilter.active.matches(unblocked, now), isTrue);
    expect(ClientFilter.blocked.matches(unblocked, now), isFalse);
    expect(ClientFilter.all.matches(blocked, now), isTrue);
    expect(
        ClientFilter.all.matches(client(status: ClientStatus.pendingInfo), now),
        isTrue);
  });

  test('Due soon compares calendar dates including today and three days ahead',
      () {
    for (final date in [DateTime(2026, 12, 18), DateTime(2026, 12, 21, 23)]) {
      expect(ClientFilter.dueSoon.matches(client(due: date), now), isTrue);
    }
    for (final date in [
      DateTime(2026, 12, 17, 23),
      DateTime(2026, 12, 22),
      null
    ]) {
      expect(ClientFilter.dueSoon.matches(client(due: date), now), isFalse);
    }
  });
}
