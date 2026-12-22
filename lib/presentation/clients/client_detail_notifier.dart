import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:ebike_admin/domain/usecases/payment_usecases.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/errors/client_errors.dart';

import 'client_detail_view_state.dart';

typedef ClientInfoInput = ({
  String fullName,
  String phone,
  String battery1,
  String battery2,
  String rentalAmount,
  String referrerName,
  String referrerPhone,
  String address,
});

class ClientDetailState {
  final ClientModel? client;
  final DateTime? nextPaymentDate;
  final AsyncValue<void> loadStatus,
      saveStatus,
      paymentStatus,
      visibilityStatus;
  const ClientDetailState({
    this.client,
    this.nextPaymentDate,
    this.loadStatus = const AsyncLoading(),
    this.saveStatus = const AsyncData(null),
    this.paymentStatus = const AsyncData(null),
    this.visibilityStatus = const AsyncData(null),
  });
  bool get loading => loadStatus.isLoading;
  bool get saving => saveStatus.isLoading;
  bool get confirmingPayment => paymentStatus.isLoading;
  bool get busy => saving || confirmingPayment || visibilityStatus.isLoading;
  ClientDetailView? get view =>
      client == null ? null : ClientDetailView(client!, nextPaymentDate, busy);
  ClientDetailState copyWith({
    ClientModel? client,
    Object? nextPaymentDate = _unchanged,
    AsyncValue<void>? loadStatus,
    AsyncValue<void>? saveStatus,
    AsyncValue<void>? paymentStatus,
    AsyncValue<void>? visibilityStatus,
  }) => ClientDetailState(
    client: client ?? this.client,
    nextPaymentDate: identical(nextPaymentDate, _unchanged)
        ? this.nextPaymentDate
        : nextPaymentDate as DateTime?,
    loadStatus: loadStatus ?? this.loadStatus,
    saveStatus: saveStatus ?? this.saveStatus,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    visibilityStatus: visibilityStatus ?? this.visibilityStatus,
  );
}

const _unchanged = Object();
final clientDetailProvider = NotifierProvider.autoDispose
    .family<
      ClientDetailNotifier,
      ClientDetailState,
      (Object, AdminRepository, String)
    >(ClientDetailNotifier.new);

class ClientDetailNotifier extends Notifier<ClientDetailState> {
  final (Object, AdminRepository, String) args;
  ClientDetailNotifier(this.args);
  ClientUseCases get clients => ClientUseCases(args.$2);
  PaymentUseCases get payments => PaymentUseCases(args.$2);
  @override
  ClientDetailState build() => const ClientDetailState();

  /// A dialog and its asynchronous follow-up form one busy operation.
  void setSaving(bool value) => state = state.copyWith(
    saveStatus: value ? const AsyncLoading() : const AsyncData(null),
  );
  void pickDate(DateTime value) =>
      state = state.copyWith(nextPaymentDate: value);

  Future<ClientModel> load({bool initial = false}) async {
    if (initial) state = state.copyWith(loadStatus: const AsyncLoading());
    try {
      final result = await clients.getClient(args.$3);
      if (result == null) throw StateError('Client account no longer exists.');
      if (ref.mounted) {
        state = state.copyWith(
          client: result,
          nextPaymentDate: result.nextPaymentDate,
          loadStatus: const AsyncData(null),
        );
      }
      return result;
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(loadStatus: AsyncError(e, trace));
      rethrow;
    }
  }

  Future<String?> saveInfo(ClientInfoInput input) async {
    if (state.busy) return null;
    final original = state.client!;
    final selectedDate = state.nextPaymentDate;
    final updated = ClientUseCases.withEditedInfo(
      original,
      fullName: input.fullName,
      phone: input.phone,
      battery1: input.battery1,
      battery2: input.battery2,
      rentalAmount: input.rentalAmount,
      referrerName: input.referrerName,
      referrerPhone: input.referrerPhone,
      address: input.address,
      selectedDate: selectedDate,
    );
    final fields = clients.changes(
      original,
      updated,
      dateChanged: ClientUseCases.hasDateChange(original, selectedDate),
    );
    if (fields.isEmpty) return 'No changes to save.';
    state = state.copyWith(saveStatus: const AsyncLoading());
    try {
      await clients.saveChanges(args.$3, fields);
      if (ref.mounted) {
        state = state.copyWith(
          client: updated,
          saveStatus: const AsyncData(null),
        );
      }
      return 'Changes saved';
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return 'Unable to save changes: $e';
    }
  }

  Future<({ClientModel? client, String? message})> confirmClient() async {
    try {
      final confirmed = await clients.confirmClient(state.client!);
      final updated = await load();
      return (
        client: updated,
        message: confirmed ? 'Client confirmed — dashboard is now unlocked' : 'Client information changed. Please review the latest information and confirm again.',
      );
    } catch (e) {
      return (client: null, message: 'Unable to confirm client: $e');
    }
  }

  Future<({ClientModel? client, String? message})> toggleBlock() async {
    try {
      await clients.toggleBlock(state.client!);
      return (client: await load(), message: null);
    } catch (e) {
      return (client: null, message: 'Unable to update status: $e');
    }
  }

  Future<String?> updateVisibility(bool visible) async {
    if (state.busy) return null;
    state = state.copyWith(visibilityStatus: const AsyncLoading());
    try {
      await clients.updateRentalVisibility(args.$3, visible);
      if (ref.mounted) {
        state = state.copyWith(
          client: state.client!.copyWith(showRentalAmount: visible),
          visibilityStatus: const AsyncData(null),
        );
      }
      return null;
    } catch (e, trace) {
      if (ref.mounted) {
        state = state.copyWith(visibilityStatus: AsyncError(e, trace));
      }
      return 'Unable to update visibility: $e';
    }
  }

  Future<bool> refreshBike() async {
    final latest = await clients.getClient(args.$3);
    if (ref.mounted && latest != null) {
      state = state.copyWith(
        client: state.client!.copyWith(bikeNumber: latest.bikeNumber),
      );
      return true;
    }
    return false;
  }

  Future<String?> refreshBikeAfterDetails() async {
    try {
      await refreshBike();
      return null;
    } catch (_) {
      return 'Unable to refresh bike. Please reopen the client.';
    }
  }

  ClientModel? beginBikeChange() {
    if (state.busy) return null;
    setSaving(true);
    return state.client!;
  }

  Future<String?> finishBikeChange(bool changed) async {
    try {
      return changed && await refreshBike() ? 'Bike assignment updated' : null;
    } catch (e) {
      return 'Please reopen the client to review the bike: $e';
    } finally {
      if (ref.mounted) setSaving(false);
    }
  }

  String failBikeChange(Object error) {
    if (ref.mounted) setSaving(false);
    return 'Please reopen the client to review the bike: $error';
  }

  String? get inactiveValidation =>
      ClientUseCases.canToggleInactive(state.client!)
      ? null
      : 'Return the assigned bike before making this client inactive.';

  Future<({ClientModel? client, String? message})> toggleInactive() async {
    if (state.busy) return (client: null, message: null);
    final success = state.view!.inactiveSuccess;
    state = state.copyWith(saveStatus: const AsyncLoading());
    try {
      await clients.toggleInactive(state.client!);
      final updated = await load();
      if (ref.mounted) {
        state = state.copyWith(saveStatus: const AsyncData(null));
      }
      return (client: updated, message: success);
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return (
        client: null,
        message: e is StateError
            ? e.message
            : 'Unable to update status. Reopen the client and try again.',
      );
    }
  }

  Future<void> deleteClient() => clients.deleteClient(state.client!);
  DateTime? get reviewedPaymentDate => state.client?.nextPaymentDate;
  String? get paymentValidation {
    return !ClientUseCases.hasSavedPaymentDate(
          state.client!,
          state.nextPaymentDate,
        )
        ? 'Set and save the next payment date before confirming payment.'
        : null;
  }

  Future<({ClientModel? client, String? message})> confirmPayment(
    DateTime reviewedDate,
  ) async {
    if (state.busy) return (client: null, message: null);
    final validation = paymentValidation;
    if (validation != null) return (client: null, message: validation);
    state = state.copyWith(paymentStatus: const AsyncLoading());
    try {
      final result = await payments.confirmPayment(args.$3, reviewedDate);
      if (ref.mounted) {
        state = state.copyWith(
          client: state.client!.copyWith(
            nextPaymentDate: result.nextPaymentDate,
            paymentDayOfMonth: result.paymentDayOfMonth,
          ),
          nextPaymentDate: result.nextPaymentDate,
          paymentStatus: const AsyncData(null),
        );
      }
      return (client: null, message: 'Payment confirmed');
    } on PaymentDateChangedException catch (e, trace) {
      ClientModel? refreshed;
      try {
        refreshed = await load();
      } catch (_) {}
      if (ref.mounted) {
        state = state.copyWith(paymentStatus: AsyncError(e, trace));
      }
      return (client: refreshed, message: '$e');
    } catch (e, trace) {
      if (ref.mounted) {
        state = state.copyWith(paymentStatus: AsyncError(e, trace));
      }
      return (client: null, message: 'Unable to confirm payment: $e');
    }
  }
}
