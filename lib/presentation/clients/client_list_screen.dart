import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/client_list_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';
import 'package:ebike_admin/presentation/clients/create_client_screen.dart';

class ClientListScreen extends ConsumerStatefulWidget {
  final ClientFilter initialFilter;
  final AdminRepository? firestore;

  const ClientListScreen({
    super.key,
    this.initialFilter = ClientFilter.all,
    this.firestore,
  });

  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  final _instance = Object();
  late final AdminRepository _repository =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  late final _provider = clientListProvider((
    _instance,
    _repository,
    widget.initialFilter,
  ));
  ClientListNotifier get _notifier => ref.read(_provider.notifier);
  ClientFilter get _selectedFilter => ref.read(_provider).filter;
  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedFilter.label),
        actions: [
          IconButton(
            tooltip: 'Create New Client',
            icon: const Icon(Icons.person_add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CreateClientScreen(firestore: _repository),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _notifier.search,
              decoration: const InputDecoration(
                hintText: 'Search by name, phone, bike number...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final filter in ClientFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter.label),
                      selected: _selectedFilter == filter,
                      onSelected: (_) => _notifier.selectFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final snapshot = ref.watch(
                  clientListRowsProvider((
                    _instance,
                    _repository,
                    widget.initialFilter,
                  )),
                );
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load clients.'));
                }
                if (!snapshot.hasValue) {
                  return const Center(child: CircularProgressIndicator());
                }
                final clients = snapshot.value!;
                if (clients.isEmpty) {
                  return const Center(
                    child: Text(
                      'No clients found',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: clients.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final c = clients[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          c.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          c.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: c.badge.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            c.badge.label,
                            style: TextStyle(
                              color: c.badge.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClientDetailScreen(
                              clientId: c.id,
                              firestore: _repository,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
