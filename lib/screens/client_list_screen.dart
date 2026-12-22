import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import 'client_detail_screen.dart';
import 'create_client_screen.dart';

class ClientListScreen extends StatefulWidget {
  final ClientFilter initialFilter;

  const ClientListScreen({super.key, this.initialFilter = ClientFilter.all});

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  late final _clients = FirestoreService().watchClients();
  late ClientFilter _selectedFilter = widget.initialFilter;
  String _query = '';

  List<ClientModel> _filter(List<ClientModel> clients) {
    final q = _query.trim().toLowerCase();
    final now = DateTime.now();
    return clients.where((c) {
      if (!_selectedFilter.matches(c, now)) return false;
      if (q.isEmpty) return true;
      return c.fullName.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.bikeNumber.toLowerCase().contains(q) ||
          c.username.toLowerCase().contains(q);
    }).toList();
  }

  Color _statusColor(ClientStatus status) {
    switch (status) {
      case ClientStatus.inactive:
        return AppColors.textSecondary;
      case ClientStatus.active:
        return AppColors.primary;
      case ClientStatus.blocked:
        return AppColors.danger;
      case ClientStatus.pendingConfirmation:
        return AppColors.warning;
      case ClientStatus.pendingInfo:
        return AppColors.textSecondary;
    }
  }

  String _statusLabel(ClientStatus status) {
    switch (status) {
      case ClientStatus.inactive:
        return 'Inactive';
      case ClientStatus.active:
        return 'Active';
      case ClientStatus.blocked:
        return 'Blocked';
      case ClientStatus.pendingConfirmation:
        return 'Needs Confirmation';
      case ClientStatus.pendingInfo:
        return 'Info Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedFilter.label),
        actions: [
          IconButton(
            tooltip: 'Create New Client',
            icon: const Icon(Icons.person_add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CreateClientScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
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
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<List<ClientModel>>(
              stream: _clients,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load clients.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final clients = _filter(snapshot.data!);
                if (clients.isEmpty) {
                  return const Center(child: Text('No clients found', style: TextStyle(color: AppColors.textSecondary)));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: clients.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final c = clients[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(c.fullName.isEmpty ? c.username : c.fullName, style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text(
                          [if (c.phone.isNotEmpty) c.phone, if (c.bikeNumber.isNotEmpty) 'Bike: ${c.bikeNumber}'].join(' • '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _statusColor(c.status).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(_statusLabel(c.status), style: TextStyle(color: _statusColor(c.status), fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ClientDetailScreen(clientId: c.id)),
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
