import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/client_list_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';
import 'package:ebike_admin/presentation/clients/create_client_screen.dart';
import 'package:ebike_admin/presentation/clients/client_list_view.dart';

import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_surface.dart';
import '../common/widgets/rental_status_chip.dart';
import '../common/widgets/admin_navigation.dart';

class ClientListScreen extends ConsumerStatefulWidget {
  final ClientFilter initialFilter;
  final AdminRepository? firestore;
  final bool showNavigation;
  const ClientListScreen({
    super.key,
    this.initialFilter = ClientFilter.all,
    this.firestore,
    this.showNavigation = true,
  });
  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  final _instance = Object();
  late final AdminRepository _repository =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  late final _args = (_instance, _repository, widget.initialFilter);
  late final _provider = clientListProvider(_args);
  ClientListNotifier get _notifier => ref.read(_provider.notifier);
  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(_provider);
    final snapshot = ref.watch(clientListRowsProvider(_args));
    return Scaffold(
      extendBody: widget.showNavigation,
      appBar: RentalHeader(
        title: filters.filter.label,
        subtitle: snapshot.hasValue
            ? '${snapshot.value!.length} rider accounts'
            : 'Manage your riders',
        action: IconButton(
          tooltip: 'Create New Rider',
          icon: const Icon(Icons.add),
          style: IconButton.styleFrom(
            backgroundColor: RentalDesign.lime,
            foregroundColor: RentalDesign.ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreateClientScreen(firestore: _repository),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showNavigation
          ? AdminNavigation(repository: _repository, selected: AdminTab.clients)
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: TextField(
              onChanged: _notifier.search,
              decoration: const InputDecoration(
                filled: true,
                fillColor: RentalDesign.surface,
                hintText: 'Search name, phone or bike number',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 0,
              children: [
                for (final chip in clientFilterChips(filters.filter))
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    label: Text(
                      chip.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: chip.selected
                            ? Colors.white
                            : RentalDesign.muted,
                      ),
                    ),
                    showCheckmark: false,
                    selected: chip.selected,
                    selectedColor: RentalDesign.ink,
                    backgroundColor: Colors.transparent,
                    side: BorderSide.none,
                    onSelected: (_) => _notifier.selectFilter(chip.filter),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load riders.'));
                }
                if (!snapshot.hasValue) {
                  return const Center(child: CircularProgressIndicator());
                }
                final clients = snapshot.value!;
                if (clients.isEmpty) {
                  return const Center(
                    child: Text(
                      'No riders found',
                      style: TextStyle(color: RentalDesign.muted),
                    ),
                  );
                }
                return ListView.separated(
                  padding: adminNavigationListPadding(
                    context,
                    const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  ),
                  itemCount: clients.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final c = clients[index];
                    return RentalSurface(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ClientDetailScreen(
                            clientId: c.id,
                            firestore: _repository,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: LayoutBuilder(
                        builder: (context, constraints) => Row(
                          children: [
                            Container(
                              width: 43,
                              height: 43,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF0D8),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Text(
                                c.initials,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: RentalDesign.ink,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: c.usernameOnly
                                        ? usernameTextStyle.copyWith(
                                            fontSize: 15,
                                          )
                                        : const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                  ),
                                  if (c.subtitle.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      c.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: RentalDesign.muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              // Keep room for the name and avatar, but allow long status labels
                              // their natural width rather than forcing every pill to wrap.
                              constraints: BoxConstraints(
                                maxWidth:
                                    (constraints.maxWidth - 43 - 10 - 6 - 48)
                                        .clamp(0.0, double.infinity),
                              ),
                              child: RentalStatusChip(
                                label: c.badge.label,
                                color: c.badge.color,
                                background: c.badge.background,
                              ),
                            ),
                          ],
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
