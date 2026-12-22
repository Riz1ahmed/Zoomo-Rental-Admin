import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/bikes/bike_list_notifier.dart';

import 'bike_view_state.dart';
import 'bike_change_notifier.dart';

import 'package:ebike_admin/presentation/bikes/bike_editor_notifier.dart';
import 'package:ebike_admin/presentation/common/widgets/typed_delete_dialog.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';

class BikeStatusBadge extends StatelessWidget {
  final BikeStatusView status;
  const BikeStatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class BikeColorLabel extends StatelessWidget {
  final BikeColorView color;
  const BikeColorLabel({super.key, required this.color});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey),
        ),
      ),
      const SizedBox(width: 6),
      Text(color.label),
    ],
  );
}

Future<bool> confirmBikeDeletion(
  BuildContext context,
  BikeRepository service,
  Bike bike,
) async {
  final view = BikeRowView(bike);
  return showTypedDeleteDialog(
    context,
    title: view.deleteTitle,
    identifier: view.id,
    explanation: 'This bike will be permanently deleted.',
    bulletPoints: const [
      'The bike will be removed from all linked clients.',
      'Payment and message history will be kept.',
    ],
    onDelete: bikeDeletionAction(service, bike),
  );
}

class BikesScreen extends ConsumerStatefulWidget {
  final AdminRepository firestore;
  final bool picking;
  const BikesScreen({super.key, required this.firestore, this.picking = false});
  @override
  ConsumerState<BikesScreen> createState() => _BikesScreenState();
}

class _BikesScreenState extends ConsumerState<BikesScreen> {
  final _instance = Object();
  late final _bikeRepository = widget.firestore.bikes;
  late final BikeListArgs _args = (_instance, _bikeRepository, widget.picking);
  BikeListNotifier get _notifier => ref.read(bikeListProvider(_args).notifier);

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(bikeListViewProvider(_args));
    return Scaffold(
      appBar: AppBar(
        title: Text(view.title),
        actions: [
          if (view.showActions)
            IconButton(
              tooltip: 'Add Bike',
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      BikeEditorScreen(service: widget.firestore.bikes),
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
              decoration: const InputDecoration(
                labelText: 'Search bike ID or battery ID',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _notifier.search,
            ),
          ),
          if (view.showActions)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final chip in view.chips)
                    ChoiceChip(
                      label: Text(chip.label),
                      selected: chip.selected,
                      onSelected: (_) => _notifier.selectStatus(chip.value),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final snapshot = view.rows;
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load bikes. Check your connection.'),
                  );
                }
                if (!snapshot.hasValue) {
                  return const Center(child: CircularProgressIndicator());
                }
                final bikes = snapshot.value!;
                if (bikes.isEmpty) {
                  return Center(child: Text(view.emptyMessage));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bikes.length,
                  itemBuilder: (context, index) {
                    final bike = bikes[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          if (view.picking) {
                            Navigator.pop(context, bike.bike);
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BikeDetailScreen(
                                bikeId: bike.id,
                                firestore: widget.firestore,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.pedal_bike, size: 22),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      bike.id,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (view.showActions)
                                    PopupMenuButton<String>(
                                      tooltip: 'Bike actions',
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete Bike'),
                                        ),
                                      ],
                                      onSelected: (_) async {
                                        await confirmBikeDeletion(
                                          context,
                                          widget.firestore.bikes,
                                          bike.bike,
                                        );
                                      },
                                    ),
                                ],
                              ),
                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  BikeColorLabel(color: bike.color),
                                  BikeStatusBadge(status: bike.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(bike.batteryLabel),
                            ],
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

class BikeDetailScreen extends ConsumerStatefulWidget {
  final String bikeId;
  final AdminRepository firestore;
  const BikeDetailScreen({
    super.key,
    required this.bikeId,
    required this.firestore,
  });
  @override
  ConsumerState<BikeDetailScreen> createState() => _BikeDetailScreenState();
}

class _BikeDetailScreenState extends ConsumerState<BikeDetailScreen> {
  late final _bikeRepository = widget.firestore.bikes;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.bikeId)),
    body: Consumer(
      builder: (context, ref, _) {
        final snapshot = ref.watch(
          bikeDetailViewProvider((_bikeRepository, widget.bikeId)),
        );
        if (snapshot.hasError) {
          return const Center(child: Text('Unable to load bike details.'));
        }
        if (snapshot.isLoading && !snapshot.hasValue) {
          return const Center(child: CircularProgressIndicator());
        }
        final bike = snapshot.value;
        if (bike == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Bike details not added yet. You can assign a new bike from the client screen.',
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('Bike ID'),
              subtitle: Text(bike.id),
              trailing: BikeStatusBadge(status: bike.status),
            ),
            ListTile(
              title: const Text('Color'),
              subtitle: BikeColorLabel(color: bike.color),
            ),
            ListTile(
              title: const Text('Main Battery ID'),
              subtitle: Text(bike.batteryId),
            ),
            if (bike.hasNotes)
              ListTile(title: const Text('Notes'), subtitle: Text(bike.notes)),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Bike'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BikeEditorScreen(
                    service: widget.firestore.bikes,
                    bike: bike.bike,
                  ),
                ),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Bike'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                final deleted = await confirmBikeDeletion(
                  context,
                  widget.firestore.bikes,
                  bike.bike,
                );
                if (deleted && context.mounted) Navigator.pop(context);
              },
            ),
            if (bike.showAssignedClients) ...[
              const SizedBox(height: 16),
              Text(
                'Assigned Client',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Consumer(
                builder: (context, ref, _) {
                  final clients = ref.watch(
                    bikeClientRowsProvider((_bikeRepository, widget.bikeId)),
                  );
                  if (clients.hasError) {
                    return const Text('Unable to load assigned client.');
                  }
                  if (!clients.hasValue) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (clients.value!.isEmpty) {
                    return const Text('No linked client found.');
                  }
                  return Column(
                    children: clients.value!
                        .map(
                          (client) => ListTile(
                            title: Text(client.title),
                            subtitle: Text(client.username),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ClientDetailScreen(
                                  clientId: client.id,
                                  firestore: widget.firestore,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ],
        );
      },
    ),
  );
}

class BikeEditorScreen extends ConsumerStatefulWidget {
  final BikeRepository service;
  final Bike? bike;
  const BikeEditorScreen({super.key, required this.service, this.bike});
  @override
  ConsumerState<BikeEditorScreen> createState() => _BikeEditorScreenState();
}

class _BikeEditorScreenState extends ConsumerState<BikeEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.bike?.id ?? '');
  late final _battery = TextEditingController(
    text: widget.bike?.mainBatteryId ?? '',
  );
  late final _notes = TextEditingController(text: widget.bike?.notes ?? '');
  final _instance = Object();
  late final _provider = bikeEditorProvider((
    _instance,
    widget.service,
    widget.bike,
  ));
  BikeEditorNotifier get _notifier => ref.read(_provider.notifier);
  BikeEditorState get _state => ref.read(_provider);
  String get _color => _state.color;
  BikeStatus get _status => _state.status;
  bool get _saving => _state.saving;
  String? get _availability => _state.availability;
  String? get _error => _state.error;

  void _checkId(String value) => _notifier.checkId(value);
  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final saved = await _notifier.save(
      id: _id.text,
      mainBatteryId: _battery.text,
      notes: _notes.text,
    );
    if (!mounted || !saved) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Bike saved')));
  }

  @override
  void dispose() {
    _id.dispose();
    _battery.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return Scaffold(
      appBar: AppBar(title: Text(_state.title)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _id,
              readOnly: _state.idReadOnly,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Bike ID',
                helperText: 'IDs are saved in uppercase.',
              ),
              validator: _notifier.validateId,
              onChanged: _checkId,
            ),
            if (_availability != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _availability!,
                  style: TextStyle(color: _state.availabilityColor),
                ),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _color,
              decoration: const InputDecoration(labelText: 'Color'),
              items: [
                for (final option in bikeColorOptions)
                  DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label),
                  ),
              ],
              onChanged: _saving ? null : (value) => _notifier.setColor(value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _battery,
              enabled: _state.fieldsEnabled,
              decoration: const InputDecoration(labelText: 'Main Battery ID'),
              validator: _notifier.validateBattery,
            ),
            const SizedBox(height: 16),
            if (_state.statusReadOnly)
              const ListTile(
                title: Text('Status: Rented'),
                subtitle: Text(
                  'Change or return this bike from the client screen.',
                ),
              )
            else
              DropdownButtonFormField<BikeStatus>(
                isExpanded: true,
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final option in bikeSelectableStatuses)
                    DropdownMenuItem(
                      value: option.value,
                      child: Text(option.label),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => _notifier.setStatus(value!),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              enabled: _state.fieldsEnabled,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _state.canSave ? _save : null,
              child: Text(_state.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showBikeChange(
  BuildContext context,
  AdminRepository firestore,
  ClientModel client, {
  bool returnOnly = false,
}) async {
  final Bike? selected = returnOnly
      ? null
      : await Navigator.of(context).push<Bike>(
          MaterialPageRoute(
            builder: (_) => BikesScreen(firestore: firestore, picking: true),
          ),
        );
  if (!context.mounted || (!returnOnly && selected == null)) return false;
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _BikeChangeDialog(
          service: firestore.bikes,
          client: client,
          selected: selected,
        ),
      ) ??
      false;
}

class _BikeChangeDialog extends ConsumerStatefulWidget {
  final BikeRepository service;
  final ClientModel client;
  final Bike? selected;
  const _BikeChangeDialog({
    required this.service,
    required this.client,
    this.selected,
  });
  @override
  ConsumerState<_BikeChangeDialog> createState() => _BikeChangeDialogState();
}

class _BikeChangeDialogState extends ConsumerState<_BikeChangeDialog> {
  final _instance = Object();
  late final _provider = bikeChangeProvider((
    _instance,
    widget.service,
    widget.client,
    widget.selected,
  ));
  BikeChangeNotifier get _notifier => ref.read(_provider.notifier);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    return PopScope(
      canPop: state.canInteract,
      child: AlertDialog(
        title: Text(state.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.prompt),
              if (state.showReturnedStatus) ...[
                const SizedBox(height: 16),
                Text(state.returnedBikeLabel),
                DropdownButtonFormField<BikeStatus>(
                  isExpanded: true,
                  initialValue: state.returnedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Returned bike status',
                  ),
                  items: [
                    for (final option in bikeSelectableStatuses)
                      DropdownMenuItem(
                        value: option.value,
                        child: Text(option.label),
                      ),
                  ],
                  onChanged: state.canInteract
                      ? (value) => _notifier.selectStatus(value!)
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              const Text('A message will be added to the client’s history.'),
              if (state.error != null)
                Text(state.error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: state.canInteract
                ? () => Navigator.of(context).pop(false)
                : null,
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: state.canInteract
                ? () async {
                    final confirmed = await _notifier.confirm();
                    if (confirmed && context.mounted) {
                      Navigator.of(context).pop(true);
                    }
                  }
                : null,
            child: Text(state.confirmLabel),
          ),
        ],
      ),
    );
  }
}
