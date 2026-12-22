import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/usecases/payment_usecases.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';

typedef PaymentHistoryState = ({
  List<PaymentRecord> records,
  PaymentHistoryPage? lastPage,
  bool loading,
  bool failed,
});
final paymentHistoryProvider = NotifierProvider.autoDispose
    .family<
      PaymentHistoryNotifier,
      PaymentHistoryState,
      (Object, AdminRepository, String?, String?)
    >(PaymentHistoryNotifier.new);

class PaymentHistoryNotifier extends Notifier<PaymentHistoryState> {
  final (Object, AdminRepository, String?, String?) args;
  PaymentHistoryNotifier(this.args);
  int _generation = 0;
  @override
  PaymentHistoryState build() {
    Future.microtask(() {
      if (ref.mounted) loadMore();
    });
    return (
      records: const <PaymentRecord>[],
      lastPage: null,
      loading: false,
      failed: false,
    );
  }

  Future<void> refresh() async {
    _generation++;
    state = (
      records: const <PaymentRecord>[],
      lastPage: null,
      loading: false,
      failed: false,
    );
    await loadMore();
  }

  Future<void> loadMore() async {
    if (state.loading || state.lastPage?.hasMore == false) return;
    final generation = _generation;
    state = (
      records: state.records,
      lastPage: state.lastPage,
      loading: true,
      failed: false,
    );
    try {
      final page = await PaymentUseCases(args.$2).loadHistory(
        clientId: args.$3,
        billingMonth: args.$4,
        cursor: state.lastPage?.cursor,
      );
      if (!ref.mounted || generation != _generation) return;
      final records = [...state.records, ...page.records]
        ..sort(PaymentRecord.newestFirst);
      state = (
        records: List.unmodifiable(records),
        lastPage: page,
        loading: false,
        failed: false,
      );
    } catch (_) {
      if (ref.mounted && generation == _generation) {
        state = (
          records: state.records,
          lastPage: state.lastPage,
          loading: false,
          failed: true,
        );
      }
    }
  }
}
