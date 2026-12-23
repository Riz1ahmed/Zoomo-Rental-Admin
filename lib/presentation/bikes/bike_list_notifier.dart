import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';

import 'bike_view_state.dart';

typedef BikeListArgs = (Object, BikeRepository, bool, AdminRepository);
typedef BikeListState = ({String search, BikeStatus? status});
final bikeListProvider = NotifierProvider.autoDispose
    .family<BikeListNotifier, BikeListState, BikeListArgs>(
      BikeListNotifier.new,
    );

class BikeListNotifier extends Notifier<BikeListState> {
  final BikeListArgs args;
  BikeListNotifier(this.args);
  @override
  BikeListState build() => (search: '', status: null);
  void search(String value) => state = (search: value, status: state.status);
  void selectStatus(BikeStatus? value) =>
      state = (search: state.search, status: value);
  List<Bike> filtered(List<Bike> source) => BikeUseCases(args.$2).filterBikes(
    source,
    picking: args.$3,
    status: state.status,
    search: state.search,
  );
}

class BikeListViewState {
  final bool picking;
  final BikeStatus? status;
  final AsyncValue<List<BikeRowView>> rows;
  const BikeListViewState({
    required this.picking,
    required this.status,
    required this.rows,
  });
  String get title => picking ? 'Choose an Available Bike' : 'Bikes';
  bool get showActions => !picking;
  String? get subtitle => picking ? null : 'Manage your fleet';
  String get countLabel {
    final count = rows.value?.length ?? 0;
    return '$count ${count == 1 ? 'bike' : 'bikes'}';
  }

  String get emptyMessage =>
      picking ? 'No available bikes found.' : 'No bikes found.';
  List<BikeFilterChip> get chips => bikeFilterChips(status);
}

final bikeListViewProvider = Provider.autoDispose
    .family<BikeListViewState, BikeListArgs>((ref, args) {
      final filter = ref.watch(bikeListProvider(args));
      final bikes = ref.watch(bikesProvider(args.$2));
      final notifier = ref.read(bikeListProvider(args).notifier);
      final filtered = bikes.whenData(notifier.filtered);
      final riders = args.$3 ? null : ref.watch(clientsProvider(args.$4));
      final assigned =
          riders != null &&
              !riders.isLoading &&
              !riders.hasError &&
              riders.hasValue
          ? assignedBikeHandles(riders.value!)
          : const <String, String>{};
      return BikeListViewState(
        picking: args.$3,
        status: filter.status,
        rows: filtered.whenData(
          (items) =>
              items.map((bike) => BikeRowView.inList(bike, assigned)).toList(),
        ),
      );
    });

final bikeDetailViewProvider = Provider.autoDispose
    .family<AsyncValue<BikeRowView?>, (BikeRepository, String)>(
      (ref, args) => ref
          .watch(bikeProvider(args))
          .whenData((bike) => bike == null ? null : BikeRowView(bike)),
    );
final bikeClientRowsProvider = Provider.autoDispose
    .family<AsyncValue<List<BikeClientRow>>, (BikeRepository, String)>(
      (ref, args) => ref
          .watch(bikeClientsProvider(args))
          .whenData((clients) => clients.map(bikeClientRow).toList()),
    );

Future<void> Function() bikeDeletionAction(
  BikeRepository repository,
  Bike bike,
) =>
    () => BikeUseCases(repository).delete(bike);
