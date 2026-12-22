import 'dart:async';
import 'dart:io';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/session_repository.dart';
import 'package:ebike_admin/domain/usecases/auth_usecases.dart';
import 'package:ebike_admin/presentation/auth/login_notifier.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';
import 'package:ebike_admin/presentation/common/route_state.dart';
import 'package:ebike_admin/presentation/payments/payment_history_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth implements AuthRepository {
  bool allow = false;
  @override
  Future<bool> checkAdminCredentials(String username, String password) async =>
      allow;
}

class _Session implements SessionRepository {
  @override
  String? adminUsername;
  @override
  String? lastUsername;
  @override
  bool get isLoggedIn => adminUsername != null;
  @override
  Future<void> init() async {}
  @override
  Future<void> login(String username) async {
    adminUsername = username;
    lastUsername = username;
  }

  @override
  Future<void> logout() async {
    adminUsername = null;
  }

  @override
  Future<void> rememberUsername(String username) async {
    lastUsername = username;
  }
}

class _Payments implements AdminRepository {
  final calls = <Completer<PaymentHistoryPage>>[];
  @override
  Future<PaymentHistoryPage> loadPaymentHistory(
      {String? clientId,
      String? billingMonth,
      PageCursor? cursor,
      int limit = 30}) {
    final pending = Completer<PaymentHistoryPage>();
    calls.add(pending);
    return pending.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PaymentRecord _record(String id) => PaymentRecord(
    id: id, clientId: 'demo', username: 'demo', billingMonth: '2027-01');

void main() {
  test('route state is isolated and auto-disposed', () async {
    final container = ProviderContainer.test();
    final a = stringSelectionProvider((Object(), 'all'));
    final b = stringSelectionProvider((Object(), 'all'));
    final first = container.listen(a, (_, __) {}),
        second = container.listen(b, (_, __) {});
    container.read(a.notifier).set('sold');
    expect(container.read(a), 'sold');
    expect(container.read(b), 'all');
    first.close();
    await container.pump();
    expect(container.read(a), 'all', reason: 'A reopened route starts clean');
    second.close();
  });
  test('injected auth and session update only on successful login', () async {
    final auth = _Auth(), session = _Session();
    final container = ProviderContainer.test(overrides: [
      authUseCasesProvider.overrideWithValue(AuthUseCases(auth, session))
    ]);
    final provider = loginProvider(Object());
    final subscription = container.listen(provider, (_, __) {});
    final notifier = container.read(provider.notifier);
    expect(await notifier.login('admin', 'bad'), false);
    expect(container.read(provider).error, 'Invalid username or password.');
    expect(session.isLoggedIn, false);
    auth.allow = true;
    final login = notifier.login('admin', 'good');
    expect(container.read(provider).loading, true);
    expect(await login, true);
    expect(session.adminUsername, 'admin');
    expect(container.read(provider).loading, false);
    expect(container.read(provider).error, isNull);
    subscription.close();
  });
  test('older payment request cannot overwrite refreshed provider records',
      () async {
    final repo = _Payments();
    final container = ProviderContainer.test();
    final provider = paymentHistoryProvider((Object(), repo, null, null));
    final subscription = container.listen(provider, (_, __) {});
    await Future<void>.delayed(Duration.zero);
    expect(repo.calls.length, 1);
    final refresh = container.read(provider.notifier).refresh();
    expect(repo.calls.length, 2);
    repo.calls[1].complete(PaymentHistoryPage(records: [_record('new')]));
    await refresh;
    repo.calls[0].complete(PaymentHistoryPage(records: [_record('old')]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).records.map((r) => r.id), ['new']);
    subscription.close();
  });
  test('presentation uses Riverpod instead of legacy state management', () {
    for (final file in Directory('lib/presentation')
        .listSync(recursive: true)
        .whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      expect(
          RegExp(r'\b(setState|ChangeNotifierProvider|StateNotifierProvider|StreamBuilder|FutureBuilder)\s*[<(]')
              .hasMatch(source),
          false,
          reason: file.path);
      expect(source.contains('extends ChangeNotifier'), false,
          reason: file.path);
    }
  });
}
