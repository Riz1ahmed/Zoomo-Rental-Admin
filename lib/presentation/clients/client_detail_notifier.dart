import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:ebike_admin/domain/entities/battery.dart';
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
  List<Battery> batteries,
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
      if (result == null) {
        throw UserVisibleStateError('Rider account no longer exists.');
      }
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

  void resetPaymentDraft() =>
      state = state.copyWith(nextPaymentDate: state.client?.nextPaymentDate);

  Future<String?> savePersonal({
    required String fullName,
    required String phone,
    required String address,
  }) {
    final client = state.client!;
    return saveInfo((
      fullName: fullName,
      phone: phone,
      address: address,
      referrerName: client.referrerName,
      referrerPhone: client.referrerPhone,
      batteries: client.batteries,
      rentalAmount: client.rentalAmount,
    ));
  }

  Future<String?> saveBatteries(
    List<Battery> reviewed,
    List<Battery> draft,
  ) async {
    if (state.busy) return null;
    try {
      final original = state.client!;
      if (!sameBatteries(original.batteries, reviewed)) {
        throw UserVisibleStateError(
          'Batteries changed. Reopen the rider before saving.',
        );
      }
      final updated = validateBatteries(draft);
      if (sameBatteries(reviewed, updated)) return 'No changes to save.';
      state = state.copyWith(saveStatus: const AsyncLoading());
      await clients.saveChanges(args.$3, {
        'batteries': (original: reviewed, updated: updated),
      });
      if (ref.mounted) {
        state = state.copyWith(
          client: original.copyWith(batteries: updated),
          saveStatus: const AsyncData(null),
        );
      }
      return 'Changes saved';
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return userErrorMessage(
        e,
        'Could not save your changes. Please try again.',
      );
    }
  }

  Future<String?> savePayment(String amount) {
    final client = state.client!;
    return saveInfo((
      fullName: client.fullName,
      phone: client.phone,
      address: client.address,
      referrerName: client.referrerName,
      referrerPhone: client.referrerPhone,
      batteries: client.batteries,
      rentalAmount: amount,
    ));
  }

  Future<String?> saveInfo(ClientInfoInput input) async {
    if (state.busy) return null;
    final original = state.client!;
    final selectedDate = state.nextPaymentDate;
    try {
      final updated = ClientUseCases.withEditedInfo(
        original,
        fullName: input.fullName,
        phone: input.phone,
        batteries: input.batteries,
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
      return userErrorMessage(
        e,
        'Could not save your changes. Please try again.',
      );
    }
  }

  Future<({ClientModel? client, String? message})> confirmClient() async {
    if (state.busy) return (client: null, message: null);
    state = state.copyWith(saveStatus: const AsyncLoading());
    bool confirmed = false;
    const success =
        'Rider confirmed. They can now open their dashboard. The rider has a new notification.';
    try {
      confirmed = await clients.confirmClient(state.client!);
      final updated = await load();
      if (ref.mounted) {
        state = state.copyWith(saveStatus: const AsyncData(null));
      }
      return (
        client: updated,
        message: confirmed ? success : 'Rider information changed. Please review the latest information and confirm again.',
      );
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return (
        client: null,
        message: confirmed
            ? '$success Unable to refresh. Reopen the rider to review.'
            : userErrorMessage(
                e,
                'Could not confirm the rider. Please try again.',
              ),
      );
    }
  }

  Future<({ClientModel? client, String? message})> toggleBlock() async {
    if (state.busy) return (client: null, message: null);
    final success = state.view!.blockSuccess;
    state = state.copyWith(saveStatus: const AsyncLoading());
    bool committed = false;
    bool changed = false;
    try {
      changed = await clients.toggleBlock(state.client!);
      committed = true;
      final updated = await load();
      if (ref.mounted) {
        state = state.copyWith(saveStatus: const AsyncData(null));
      }
      return (
        client: updated,
        message: changed ? success : 'Account already has this status.',
      );
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return (
        client: null,
        message: committed
            ? (changed
                  ? '$success Unable to refresh. Reopen the rider to review.'
                  : 'Account already has this status. Reopen the rider to review.')
            : userErrorMessage(
                e,
                'Could not change the account status. Please try again.',
              ),
      );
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
      return userErrorMessage(
        e,
        'Could not change who can see the rental amount. Please try again.',
      );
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
      return 'Unable to refresh bike. Please reopen the rider.';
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
      return userErrorMessage(
        e,
        'Please reopen the rider to check their bike.',
      );
    } finally {
      if (ref.mounted) setSaving(false);
    }
  }

  String failBikeChange(Object error) {
    if (ref.mounted) setSaving(false);
    return userErrorMessage(
      error,
      'Please reopen the rider to check their bike.',
    );
  }

  String? get inactiveValidation =>
      ClientUseCases.canToggleInactive(state.client!)
      ? null
      : 'Return the assigned bike before making this rider inactive.';

  Future<({ClientModel? client, String? message})> toggleInactive() async {
    if (state.busy) return (client: null, message: null);
    final success = state.view!.inactiveSuccess;
    state = state.copyWith(saveStatus: const AsyncLoading());
    bool committed = false;
    bool changed = false;
    try {
      changed = await clients.toggleInactive(state.client!);
      committed = true;
      final updated = await load();
      if (ref.mounted) {
        state = state.copyWith(saveStatus: const AsyncData(null));
      }
      return (
        client: updated,
        message: changed ? success : 'Account already has this status.',
      );
    } catch (e, trace) {
      if (ref.mounted) state = state.copyWith(saveStatus: AsyncError(e, trace));
      return (
        client: null,
        message: committed
            ? (changed
                  ? '$success Unable to refresh. Reopen the rider to review.'
                  : 'Account already has this status. Reopen the rider to review.')
            : userErrorMessage(
                e,
                'Could not change the account status. Please reopen the rider and try again.',
              ),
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
      return (
        client: refreshed,
        message: userErrorMessage(
          e,
          'Please review the payment date before trying again.',
        ),
      );
    } catch (e, trace) {
      if (ref.mounted) {
        state = state.copyWith(paymentStatus: AsyncError(e, trace));
      }
      return (
        client: null,
        message: userErrorMessage(
          e,
          'Could not confirm payment. Please review the payment date before trying again.',
        ),
      );
    }
  }
}
