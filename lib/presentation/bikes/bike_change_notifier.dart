import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';

typedef BikeChangeArgs = (Object, BikeRepository, ClientModel, Bike?);

class BikeChangeState {
  final ClientModel client;
  final Bike? selected;
  final BikeStatus returnedStatus;
  final AsyncValue<void> request;
  const BikeChangeState({
    required this.client,
    required this.selected,
    this.returnedStatus = BikeStatus.available,
    this.request = const AsyncData(null),
  });
  String get title =>
      selected == null ? 'Return Bike' : 'Confirm Bike Assignment';
  String? get prompt =>
      selected == null ? null : 'Assign ${selected!.id} to ${client.username}?';
  bool get showReturnedStatus => client.bikeNumber.isNotEmpty;
  String get returnedBikeLabel => selected == null
      ? 'Bike ID: ${client.bikeNumber}'
      : 'Returned bike: ${client.bikeNumber}';
  String get notificationHint => selected == null
      ? 'The rider will receive a notification after the bike is returned.'
      : 'A message will be added to the rider’s history.';
  bool get canInteract => !request.isLoading;
  String get confirmLabel => request.isLoading ? 'Saving…' : 'Confirm';
  String? get error => request.hasError
      ? userErrorMessage(
          request.error,
          'Could not update the bike assignment. Please try again.',
        )
      : null;
  BikeChangeState copyWith({
    BikeStatus? returnedStatus,
    AsyncValue<void>? request,
  }) => BikeChangeState(
    client: client,
    selected: selected,
    returnedStatus: returnedStatus ?? this.returnedStatus,
    request: request ?? this.request,
  );
}

final bikeChangeProvider = NotifierProvider.autoDispose
    .family<BikeChangeNotifier, BikeChangeState, BikeChangeArgs>(
      BikeChangeNotifier.new,
    );

class BikeChangeNotifier extends Notifier<BikeChangeState> {
  final BikeChangeArgs args;
  BikeChangeNotifier(this.args);
  @override
  BikeChangeState build() =>
      BikeChangeState(client: args.$3, selected: args.$4);
  void selectStatus(BikeStatus status) =>
      state = state.copyWith(returnedStatus: status);
  Future<bool> confirm() async {
    if (!state.canInteract) return false;
    final current = state;
    state = state.copyWith(request: const AsyncLoading<void>());
    final result = await AsyncValue.guard(
      () => BikeUseCases(args.$2).change(
        client: current.client,
        newId: current.selected?.id ?? '',
        returnedStatus: current.returnedStatus,
      ),
    );
    if (ref.mounted) state = state.copyWith(request: result);
    return !result.hasError;
  }
}
