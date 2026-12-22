import 'package:ebike_admin/presentation/clients/client_list_view.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';

typedef ClientListState = ({ClientFilter filter, String query});
final clientListProvider = NotifierProvider.autoDispose
    .family<
      ClientListNotifier,
      ClientListState,
      (Object, AdminRepository, ClientFilter)
    >(ClientListNotifier.new);

class ClientListNotifier extends Notifier<ClientListState> {
  final (Object, AdminRepository, ClientFilter) args;
  ClientListNotifier(this.args);
  @override
  ClientListState build() => (filter: args.$3, query: '');
  void search(String value) => state = (filter: state.filter, query: value);
  void selectFilter(ClientFilter value) =>
      state = (filter: value, query: state.query);
  List<ClientModel> filtered(List<ClientModel> source) =>
      ClientUseCases(args.$2)
          .filterClients(source, state.filter, state.query, DateTime.now());
}

final clientListRowsProvider = Provider.autoDispose
    .family<
      AsyncValue<List<ClientListRowView>>,
      (Object, AdminRepository, ClientFilter)
    >((ref, args) {
      final input = ref.watch(clientListProvider(args));
      return ref
          .watch(clientsProvider(args.$2))
          .whenData(
            (clients) => ClientUseCases(args.$2)
                .filterClients(
                  clients,
                  input.filter,
                  input.query,
                  DateTime.now(),
                )
                .map(ClientListRowView.fromClient)
                .toList(growable: false),
          );
    });
