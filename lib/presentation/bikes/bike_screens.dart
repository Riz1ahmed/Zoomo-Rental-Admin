import 'package:ebike_admin/presentation/common/widgets/rental_dialog.dart';
import 'package:ebike_admin/presentation/common/widgets/confirmation_dialog.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';
import 'package:ebike_admin/presentation/common/action_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/bikes/bike_list_notifier.dart';

import 'bike_view_state.dart';
import 'bike_change_notifier.dart';

import 'package:ebike_admin/presentation/bikes/bike_editor_notifier.dart';
import 'package:ebike_admin/presentation/common/widgets/typed_delete_dialog.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_header.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_surface.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_status_chip.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_navigation.dart';

import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';

class BikeStatusBadge extends StatelessWidget {
  final BikeStatusView status;
  const BikeStatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) => RentalStatusChip(
    label: status.label,
    color: status.color,
    background: status.background,
  );
}

class BikeColorLabel extends StatelessWidget {
  final BikeColorView color;
  const BikeColorLabel({super.key, required this.color});
  @override
  Widget build(BuildContext context) => Text(
    color.label,
    style: const TextStyle(fontSize: 12, color: RentalDesign.muted),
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
  final bool showNavigation;
  const BikesScreen({
    super.key,
    required this.firestore,
    this.picking = false,
    this.showNavigation = true,
  });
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
      backgroundColor: RentalDesign.background,
      appBar: RentalHeader(
        title: view.title,
        subtitle: view.subtitle,
        showBack: view.picking,
        action: view.showActions
            ? IconButton(
                tooltip: 'Add Bike',
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: RentalDesign.lime,
                  foregroundColor: RentalDesign.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  fixedSize: const Size(46, 46),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        BikeEditorScreen(service: widget.firestore.bikes),
                  ),
                ),
              )
            : null,
      ),
      bottomNavigationBar: view.showActions && widget.showNavigation
          ? AdminNavigation(
              repository: widget.firestore,
              selected: AdminTab.bikes,
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search bike ID or notes',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: RentalDesign.muted,
                ),
                fillColor: RentalDesign.surface,
                filled: true,
              ),
              onChanged: _notifier.search,
            ),
          ),
          if (view.showActions)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final chip in view.chips)
                    ChoiceChip(
                      label: Text(chip.label),
                      selected: chip.selected,
                      showCheckmark: false,
                      selectedColor: RentalDesign.ink,
                      backgroundColor: RentalDesign.surface,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: chip.selected ? Colors.white : RentalDesign.ink,
                      ),
                      shape: const StadiumBorder(
                        side: BorderSide(color: RentalDesign.border),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      onSelected: (_) => _notifier.selectStatus(chip.value),
                    ),
                ],
              ),
            ),
          if (view.rows.hasValue)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Text(
                view.countLabel,
                style: const TextStyle(
                  color: RentalDesign.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: Builder(
              builder: (context) {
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
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: bikes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final bike = bikes[index];
                    return _BikeOverviewCard(
                      bike: bike,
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

/// Shared list/detail bike card keeps the compact fleet visuals consistent.
class _BikeOverviewCard extends StatelessWidget {
  final BikeRowView bike;
  final VoidCallback? onTap;
  final Widget? statusAction;
  const _BikeOverviewCard({required this.bike, this.onTap, this.statusAction});

  Widget _statusWithAction() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      BikeStatusBadge(status: bike.status),
      if (statusAction != null) statusAction!,
    ],
  );

  @override
  Widget build(BuildContext context) => RentalSurface(
    radius: 16,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    onTap: onTap,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < (statusAction == null ? 310 : 350) ||
            MediaQuery.textScalerOf(context).scale(16) > 20;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: bike.color.background,
                border: bike.color.borderColor == null
                    ? null
                    : Border.all(color: bike.color.borderColor!),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.pedal_bike_rounded,
                size: 25,
                color: bike.color.color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bike.id,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: RentalDesign.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BikeColorLabel(color: bike.color),
                  if (compact) ...[
                    const SizedBox(height: 5),
                    _statusWithAction(),
                  ],
                ],
              ),
            ),
            if (!compact) ...[const SizedBox(width: 6), _statusWithAction()],
          ],
        );
      },
    ),
  );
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
  final _statusAction = actionProvider(Object());

  Future<void> _setStatus(BikeRowView bike, BikeStatus status) async {
    if (!bike.canChangeStatus || bike.isCurrentStatus(status)) return;
    final review = bike.statusConfirmation(status);
    final confirm = await showConfirmationDialog(
      context,
      title: review.title,
      message: review.message,
      confirmLabel: 'Confirm',
    );
    if (!mounted || !confirm) return;
    if (!mounted || ref.read(_statusAction).busy) return;
    try {
      await ref
          .read(_statusAction.notifier)
          .run(
            () => BikeUseCases(_bikeRepository).updateStatus(bike.bike, status),
          );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Bike status updated')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to update status: $error')),
        );
      }
    }
  }

  Widget _statusMenu(BikeRowView bike, bool busy) {
    final style = IconButton.styleFrom(
      minimumSize: const Size(30, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
    const icon = Icon(
      Icons.more_vert_rounded,
      size: 20,
      color: RentalDesign.muted,
    );
    if (!bike.canChangeStatus) {
      return IconButton(
        tooltip: 'Change bike status',
        icon: icon,
        style: style,
        padding: EdgeInsets.zero,
        onPressed: busy
            ? null
            : () {
                final messenger = ScaffoldMessenger.of(context);
                messenger.hideCurrentSnackBar();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Return or change this rented bike first.'),
                  ),
                );
              },
      );
    }
    return PopupMenuButton<BikeStatus>(
      tooltip: 'Change bike status',
      enabled: !busy,
      icon: icon,
      padding: EdgeInsets.zero,
      style: style,
      itemBuilder: (_) => [
        for (final option in bike.statusOptions)
          PopupMenuItem(
            value: option.value,
            enabled: !bike.isCurrentStatus(option.value),
            child: Row(
              children: [
                Expanded(child: Text(option.label)),
                if (bike.isCurrentStatus(option.value))
                  const Icon(Icons.check_rounded, size: 18),
              ],
            ),
          ),
      ],
      onSelected: (status) => _setStatus(bike, status),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RentalDesign.background,
    appBar: RentalHeader(title: widget.bikeId, showBack: true),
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
            _BikeOverviewCard(
              bike: bike,
              statusAction: _statusMenu(bike, ref.watch(_statusAction).busy),
            ),
            const SizedBox(height: 10),
            RentalSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notes',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RentalDesign.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bike.notes,
                    style: const TextStyle(color: RentalDesign.muted),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            // Temporarily hide editing; keep the existing workflow intact.
            Visibility(
              visible: false,
              child: OutlinedButton.icon(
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
                    children: [
                      for (final client in clients.value!)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: RentalSurface(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            borderColor: RentalDesign.border,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                client.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                client.username,
                                style: const TextStyle(
                                  color: RentalDesign.muted,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: RentalDesign.muted,
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ClientDetailScreen(
                                    clientId: client.id,
                                    firestore: widget.firestore,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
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
      backgroundColor: RentalDesign.background,
      appBar: RentalHeader(title: _state.title, showBack: true),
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
                fillColor: RentalDesign.surface,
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
              decoration: const InputDecoration(
                labelText: 'Color',
                fillColor: RentalDesign.surface,
              ),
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
            // The battery field only belongs to the retained, hidden legacy editor.
            if (widget.bike != null) ...[
              TextFormField(
                controller: _battery,
                enabled: _state.fieldsEnabled,
                decoration: const InputDecoration(
                  labelText: 'Main Battery ID',
                  fillColor: RentalDesign.surface,
                ),
                validator: _notifier.validateBattery,
              ),
              const SizedBox(height: 16),
            ],
            if (_state.statusReadOnly)
              const RentalSurface(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Status: Rented'),
                  subtitle: Text(
                    'Change or return this bike from the client screen.',
                  ),
                ),
              )
            else
              DropdownButtonFormField<BikeStatus>(
                isExpanded: true,
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  fillColor: RentalDesign.surface,
                ),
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
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                helperText: 'If applicable, enter the main battery ID or other bike details here.',
                helperMaxLines: 3,
                fillColor: RentalDesign.surface,
              ),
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
      child: RentalDialog(
        title: state.title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.prompt),
            if (state.showReturnedStatus) ...[
              const SizedBox(height: 16),
              Text(state.returnedBikeLabel),
              const SizedBox(height: 12),
              const Text(
                'Returned bike status',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: RentalDesign.muted,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<BikeStatus>(
                key: const ValueKey('returned-bike-status-field'),
                isExpanded: true,
                initialValue: state.returnedStatus,
                decoration: const InputDecoration(
                  floatingLabelBehavior: FloatingLabelBehavior.never,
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
        actions: [
          OutlinedButton(
            onPressed: state.canInteract
                ? () => Navigator.of(context).pop(false)
                : null,
            child: const Text('Cancel'),
          ),
          FilledButton(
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
