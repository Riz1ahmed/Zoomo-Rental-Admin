import 'dart:async';
import 'package:flutter/material.dart';
import '../models/bike.dart';
import '../models/client_model.dart';
import '../services/bike_service.dart';
import '../services/firestore_service.dart';
import 'client_detail_screen.dart';

String bikeStatusLabel(String status) => switch (status) {
      'available' => 'Available',
      'rented' => 'Rented',
      'sold' => 'Sold',
      _ => 'Unavailable',
    };

class BikeStatusBadge extends StatelessWidget {
  final String status;
  const BikeStatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'available' => Colors.green.shade800,
      'unavailable' => Colors.amber.shade900,
      'rented' => Colors.red.shade700,
      _ => Colors.grey.shade700,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(9)),
      child: Text(bikeStatusLabel(status),
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class BikeColorLabel extends StatelessWidget {
  final String color;
  const BikeColorLabel({super.key, required this.color});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
                color: color == 'white' ? Colors.white : Colors.black,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey))),
        const SizedBox(width: 6),
        Text(color == 'white' ? 'White' : 'Black'),
      ]);
}

Future<bool> confirmBikeDeletion(
    BuildContext context, BikeService service, String id) async {
  return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _DeleteBikeDialog(service: service, id: id)) ??
      false;
}

class _DeleteBikeDialog extends StatefulWidget {
  final BikeService service;
  final String id;
  const _DeleteBikeDialog({required this.service, required this.id});
  @override
  State<_DeleteBikeDialog> createState() => _DeleteBikeDialogState();
}

class _DeleteBikeDialogState extends State<_DeleteBikeDialog> {
  bool _deleting = false;
  String? _error;
  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !_deleting,
      child: AlertDialog(
        title: Text('Delete bike ${widget.id}?'),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text(
                  'This bike will be permanently deleted and removed from any linked client. Payment and notification history will be kept.'),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
            ])),
        actions: [
          TextButton(
              onPressed: _deleting ? null : () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: _deleting
                  ? null
                  : () async {
                      setState(() {
                        _deleting = true;
                        _error = null;
                      });
                      try {
                        await widget.service.deleteBike(widget.id);
                        if (context.mounted) Navigator.pop(context, true);
                      } catch (e) {
                        if (mounted) {
                          setState(() {
                            _deleting = false;
                            _error = '$e';
                          });
                        }
                      }
                    },
              child: Text(_deleting ? 'Deleting…' : 'Delete',
                  style: const TextStyle(color: Colors.red))),
        ],
      ));
}

class BikesScreen extends StatefulWidget {
  final FirestoreService firestore;
  final bool picking;
  const BikesScreen({super.key, required this.firestore, this.picking = false});
  @override
  State<BikesScreen> createState() => _BikesScreenState();
}

class _BikesScreenState extends State<BikesScreen> {
  late final _stream = widget.firestore.bikes.watchBikes();
  String _search = '';
  String _status = 'all';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.picking ? 'Choose an Available Bike' : 'Bikes'),
            actions: [
              if (!widget.picking)
                IconButton(
                    tooltip: 'Add Bike',
                    icon: const Icon(Icons.add),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => BikeEditorScreen(
                                service: widget.firestore.bikes)))),
            ]),
        body: Column(children: [
          Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: const InputDecoration(
                    labelText: 'Search bike ID or battery ID',
                    prefixIcon: Icon(Icons.search)),
                onChanged: (value) =>
                    setState(() => _search = value.trim().toUpperCase()),
              )),
          if (!widget.picking)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    'all',
                    'available',
                    'rented',
                    'unavailable',
                    'sold'
                  ]
                      .map((status) => ChoiceChip(
                            label: Text(status == 'all'
                                ? 'All'
                                : bikeStatusLabel(status)),
                            selected: _status == status,
                            onSelected: (_) => setState(() => _status = status),
                          ))
                      .toList(),
                )),
          Expanded(
              child: StreamBuilder<List<Bike>>(
                  stream: _stream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                          child: Text(
                              'Unable to load bikes. Check your connection.'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final bikes = snapshot.data!
                        .where((bike) =>
                            (widget.picking
                                ? bike.status == 'available'
                                : _status == 'all' || bike.status == _status) &&
                            (bike.id.contains(_search) ||
                                bike.mainBatteryId
                                    .toUpperCase()
                                    .contains(_search)))
                        .toList();
                    if (bikes.isEmpty) {
                      return Center(
                          child: Text(widget.picking
                              ? 'No available bikes found.'
                              : 'No bikes found.'));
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
                              if (widget.picking) {
                                Navigator.pop(context, bike);
                                return;
                              }
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => BikeDetailScreen(
                                      bikeId: bike.id,
                                      firestore: widget.firestore)));
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      const Icon(Icons.pedal_bike, size: 22),
                                      const SizedBox(width: 8),
                                      Expanded(
                                          child: Text(bike.id,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w600))),
                                      if (!widget.picking)
                                        PopupMenuButton<String>(
                                          tooltip: 'Bike actions',
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                                value: 'delete',
                                                child: Text('Delete Bike'))
                                          ],
                                          onSelected: (_) async {
                                            await confirmBikeDeletion(
                                                context,
                                                widget.firestore.bikes,
                                                bike.id);
                                          },
                                        ),
                                    ]),
                                    Wrap(
                                        spacing: 12,
                                        runSpacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          BikeColorLabel(color: bike.color),
                                          BikeStatusBadge(status: bike.status)
                                        ]),
                                    const SizedBox(height: 8),
                                    Text('Battery: ${bike.mainBatteryId}'),
                                  ],
                                )),
                          ));
                        });
                  })),
        ]),
      );
}

class BikeDetailScreen extends StatefulWidget {
  final String bikeId;
  final FirestoreService firestore;
  const BikeDetailScreen(
      {super.key, required this.bikeId, required this.firestore});
  @override
  State<BikeDetailScreen> createState() => _BikeDetailScreenState();
}

class _BikeDetailScreenState extends State<BikeDetailScreen> {
  late final _bike = widget.firestore.bikes.watchBike(widget.bikeId);
  late final _clients = widget.firestore.bikes.watchBikeClients(widget.bikeId);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.bikeId)),
        body: StreamBuilder<Bike?>(
            stream: _bike,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                    child: Text('Unable to load bike details.'));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final bike = snapshot.data;
              if (bike == null) {
                return const Center(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                            'Bike details not added yet. You can assign a new bike from the client screen.')));
              }
              return ListView(padding: const EdgeInsets.all(16), children: [
                ListTile(
                    title: const Text('Bike ID'),
                    subtitle: Text(bike.id),
                    trailing: BikeStatusBadge(status: bike.status)),
                ListTile(
                    title: const Text('Color'),
                    subtitle: BikeColorLabel(color: bike.color)),
                ListTile(
                    title: const Text('Main Battery ID'),
                    subtitle: Text(bike.mainBatteryId)),
                if (bike.notes.isNotEmpty)
                  ListTile(
                      title: const Text('Notes'), subtitle: Text(bike.notes)),
                OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Bike'),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => BikeEditorScreen(
                                service: widget.firestore.bikes, bike: bike)))),
                TextButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Bike'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: () async {
                    final deleted = await confirmBikeDeletion(
                        context, widget.firestore.bikes, bike.id);
                    if (deleted && context.mounted) Navigator.pop(context);
                  },
                ),
                if (bike.status == 'rented') ...[
                  const SizedBox(height: 16),
                  Text('Assigned Client',
                      style: Theme.of(context).textTheme.titleMedium),
                  StreamBuilder<List<ClientModel>>(
                      stream: _clients,
                      builder: (context, clients) {
                        if (clients.hasError) {
                          return const Text('Unable to load assigned client.');
                        }
                        if (!clients.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (clients.data!.isEmpty) {
                          return const Text('No linked client found.');
                        }
                        return Column(
                            children: clients.data!
                                .map((client) => ListTile(
                                      title: Text(client.fullName.isEmpty
                                          ? client.username
                                          : client.fullName),
                                      subtitle: Text(client.username),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  ClientDetailScreen(
                                                      clientId: client.id,
                                                      firestore:
                                                          widget.firestore))),
                                    ))
                                .toList());
                      }),
                ],
              ]);
            }),
      );
}

class BikeEditorScreen extends StatefulWidget {
  final BikeService service;
  final Bike? bike;
  const BikeEditorScreen({super.key, required this.service, this.bike});
  @override
  State<BikeEditorScreen> createState() => _BikeEditorScreenState();
}

class _BikeEditorScreenState extends State<BikeEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.bike?.id ?? '');
  late final _battery =
      TextEditingController(text: widget.bike?.mainBatteryId ?? '');
  late final _notes = TextEditingController(text: widget.bike?.notes ?? '');
  late String _color = widget.bike?.color ?? 'black';
  late String _status = widget.bike?.status ?? 'available';
  bool _saving = false;
  String? _availability;
  bool? _available;
  String? _error;
  Timer? _timer;
  int _check = 0;

  void _checkId(String value) {
    _timer?.cancel();
    final check = ++_check;
    setState(() {
      _availability = null;
      _available = null;
    });
    if (BikeService.validateId(value) != null) return;
    setState(() => _availability = 'Checking availability…');
    _timer = Timer(const Duration(milliseconds: 450), () async {
      try {
        final available = await widget.service.idAvailable(value);
        if (!mounted || check != _check) return;
        setState(() {
          _available = available;
          _availability = available
              ? 'ID available'
              : 'Already exists. Please use a different ID.';
        });
      } catch (_) {
        if (mounted && check == _check) {
          setState(() => _availability =
              'Could not check availability. Check your connection.');
        }
      }
    });
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.bike == null) {
        await widget.service.createBike(
            id: _id.text,
            color: _color,
            mainBatteryId: _battery.text,
            status: _status,
            notes: _notes.text);
      } else {
        await widget.service.updateBike(widget.bike!,
            color: _color,
            mainBatteryId: _battery.text,
            status: _status,
            notes: _notes.text);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bike saved')));
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _id.dispose();
    _battery.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(widget.bike == null ? 'Add Bike' : 'Edit Bike')),
        body: Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              TextFormField(
                  controller: _id,
                  readOnly: widget.bike != null || _saving,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                      labelText: 'Bike ID',
                      helperText: 'IDs are saved in uppercase.'),
                  validator: BikeService.validateId,
                  onChanged: _checkId),
              if (_availability != null)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_availability!,
                        style: TextStyle(
                            color: _available == true
                                ? Colors.green
                                : _available == false
                                    ? Colors.red
                                    : null))),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _color,
                  decoration: const InputDecoration(labelText: 'Color'),
                  items: const [
                    DropdownMenuItem(value: 'black', child: Text('Black')),
                    DropdownMenuItem(value: 'white', child: Text('White'))
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _color = value!)),
              const SizedBox(height: 16),
              TextFormField(
                  controller: _battery,
                  enabled: !_saving,
                  decoration:
                      const InputDecoration(labelText: 'Main Battery ID'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Required'
                      : null),
              const SizedBox(height: 16),
              if (_status == 'rented')
                const ListTile(
                    title: Text('Status: Rented'),
                    subtitle: Text(
                        'Change or return this bike from the client screen.'))
              else
                DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                          value: 'available', child: Text('Available')),
                      DropdownMenuItem(
                          value: 'unavailable', child: Text('Unavailable')),
                      DropdownMenuItem(value: 'sold', child: Text('Sold'))
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _status = value!)),
              const SizedBox(height: 16),
              TextFormField(
                  controller: _notes,
                  enabled: !_saving,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)')),
              if (_error != null)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: _saving || _available == false ? null : _save,
                  child: Text(_saving ? 'Saving…' : 'Save Bike')),
            ])),
      );
}

Future<bool> showBikeChange(
    BuildContext context, FirestoreService firestore, ClientModel client,
    {bool returnOnly = false}) async {
  final Bike? selected = returnOnly
      ? null
      : await Navigator.of(context).push<Bike>(MaterialPageRoute(
          builder: (_) => BikesScreen(firestore: firestore, picking: true)));
  if (!context.mounted || (!returnOnly && selected == null)) return false;
  return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _BikeChangeDialog(
              service: firestore.bikes, client: client, selected: selected)) ??
      false;
}

class _BikeChangeDialog extends StatefulWidget {
  final BikeService service;
  final ClientModel client;
  final Bike? selected;
  const _BikeChangeDialog(
      {required this.service, required this.client, this.selected});
  @override
  State<_BikeChangeDialog> createState() => _BikeChangeDialogState();
}

class _BikeChangeDialogState extends State<_BikeChangeDialog> {
  String _returnedStatus = 'available';
  bool _saving = false;
  String? _error;
  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(widget.selected == null
            ? 'Return Bike'
            : 'Confirm Bike Assignment'),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(widget.selected == null
                  ? 'Return ${widget.client.bikeNumber}?'
                  : 'Assign ${widget.selected!.id} to ${widget.client.username}?'),
              if (widget.client.bikeNumber.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Returned bike: ${widget.client.bikeNumber}'),
                DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _returnedStatus,
                    decoration: const InputDecoration(
                        labelText: 'Returned bike status'),
                    items: const [
                      DropdownMenuItem(
                          value: 'available', child: Text('Available')),
                      DropdownMenuItem(
                          value: 'unavailable', child: Text('Unavailable')),
                      DropdownMenuItem(value: 'sold', child: Text('Sold'))
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _returnedStatus = value!)),
              ],
              const SizedBox(height: 12),
              const Text(
                  'A notification will be added to the client’s history.'),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
            ])),
        actions: [
          TextButton(
              onPressed:
                  _saving ? null : () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() {
                        _saving = true;
                        _error = null;
                      });
                      try {
                        await widget.service.changeBike(
                            clientId: widget.client.id,
                            expectedOldId: widget.client.bikeNumber,
                            newId: widget.selected?.id ?? '',
                            returnedStatus: _returnedStatus);
                        if (context.mounted) Navigator.of(context).pop(true);
                      } catch (e) {
                        if (mounted) {
                          setState(() {
                            _error = '$e';
                            _saving = false;
                          });
                        }
                      }
                    },
              child: Text(_saving ? 'Saving…' : 'Confirm')),
        ],
      ));
}
