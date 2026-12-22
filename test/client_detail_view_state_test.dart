import 'package:ebike_admin/domain/entities/battery.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:ebike_admin/presentation/clients/client_detail_notifier.dart';
import 'package:ebike_admin/presentation/clients/client_detail_view_state.dart';
import 'package:ebike_admin/presentation/common/theme.dart';

ClientModel _client({
  ClientStatus status = ClientStatus.active,
  String bike = '',
}) => ClientModel(
  id: 'one',
  username: 'example',

  status: status,
  bikeNumber: bike,
  nextPaymentDate: DateTime(2027, 1, 31),
  paymentDayOfMonth: 31,
  passportUrl: 'https://example.invalid/document',
);

class _Repository implements AdminRepository {
  bool fail = true;
  @override
  Future<ClientModel?> getClient(String id) async {
    if (fail) throw StateError('offline');
    return _client();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Payment action identifies saved due month including overdue and not an unsaved draft', () {
    final client = _client().copyWith(nextPaymentDate: DateTime(2025, 11, 21));
    final view = ClientDetailView(client, DateTime(2026, 12, 1), false);
    expect(view.paymentActionLabel, 'Confirm November payment');
    expect(
      view.paymentDialogTitleFor(DateTime(2025, 11, 21)),
      'Confirm November 2025 payment?',
    );
    expect(view.paymentActionLabelFor(null), 'Confirm scheduled payment');
  });

  test('detail view prepares status, action labels and document display', () {
    final active = ClientDetailView(
      _client(bike: 'A'),
      DateTime(2027, 1, 31),
      false,
    );
    expect(active.title, 'example');
    expect(active.statusLabel, 'Active');
    expect(active.statusColor, AppColors.primary);
    expect(active.assignBikeLabel, 'Change Bike');
    expect(active.showToggleBlock, true);
    expect(active.blockLabel, 'Block');
    expect(active.paymentDateLabel, '31 Jan 2027');
    expect(active.documents.first.status, 'Uploaded by client');
    expect(active.documents[1].status, 'Not uploaded yet');
    expect(active.documents[1].canOpen, false);
    expect(
      ClientDetailView(
        _client(status: ClientStatus.blocked),
        null,
        false,
      ).blockLabel,
      'Unblock',
    );
    final pending = ClientDetailView(
      _client(status: ClientStatus.pendingConfirmation),
      null,
      false,
    );
    expect(pending.showConfirm, true);
    expect(pending.statusLabel, 'Needs confirmation');
    expect(pending.approvalBannerMessage, contains('Client submitted'));
    expect(pending.showToggleBlock, false);
    final inactive = ClientDetailView(
      _client(status: ClientStatus.inactive),
      null,
      false,
    );
    expect(inactive.canAssignBike, false);
    expect(inactive.canConfirmPayment, false);
    expect(inactive.inactiveLabel, 'Reactivate');
    final busy = ClientDetailView(_client(), null, true);
    expect(busy.canConfirmPayment, false);
    expect(ClientUseCases.canToggleInactive(_client(bike: 'A')), false);
  });

  test('battery display uses explicit main flags rather than positions', () {
    final client = _client().copyWith(batteries: const [Battery(id: 'SECOND')]);
    expect(ClientDetailView(client, null, false).batteries, [
      ('SECOND', false),
    ]);
    expect(
      ClientDetailView(
        client.copyWith(
          batteries: const [
            Battery(id: 'FIRST'),
            Battery(id: 'SECOND', isMain: true),
          ],
        ),
        null,
        false,
      ).batteries,
      [('FIRST', false), ('SECOND', true)],
    );
  });

  test('editing unrelated details does not patch the saved billing date', () {
    final client = _client();
    final edited = ClientUseCases.withEditedInfo(
      client,
      fullName: ' New Name ',
      phone: '',
      batteries: const [],
      rentalAmount: '',
      referrerName: '',
      referrerPhone: '',
      address: '',
      selectedDate: client.nextPaymentDate,
    );
    final fields = ClientUseCases(_Repository()).changes(
      client,
      edited,
      dateChanged: ClientUseCases.hasDateChange(client, client.nextPaymentDate),
    );
    expect(fields, {'fullName': 'New Name'});
    expect(edited.paymentDayOfMonth, 31);
  });

  test('load failure and successful retry use AsyncValue without losing validation', () async {
    final repository = _Repository();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final provider = clientDetailProvider((Object(), repository, 'one'));
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final notifier = container.read(provider.notifier);
    await expectLater(notifier.load(initial: true), throwsStateError);
    expect(container.read(provider).loadStatus.hasError, true);
    repository.fail = false;
    await notifier.load(initial: true);
    expect(container.read(provider).loadStatus.hasValue, true);
    expect(notifier.paymentValidation, isNull);
    notifier.pickDate(DateTime(2027, 2, 15));
    expect(notifier.paymentValidation, isNotNull);
  });
}
