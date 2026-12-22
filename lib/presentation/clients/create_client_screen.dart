import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/create_client_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/clients/widgets/client_created_dialog.dart';

class CreateClientScreen extends ConsumerStatefulWidget {
  final AdminRepository? firestore;
  const CreateClientScreen({super.key, this.firestore});

  @override
  ConsumerState<CreateClientScreen> createState() => _CreateClientScreenState();
}

class _CreateClientScreenState extends ConsumerState<CreateClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _instance = Object();
  late final AdminRepository _repository =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  late final _provider = createClientProvider((_instance, _repository));
  CreateClientNotifier get _notifier => ref.read(_provider.notifier);
  CreateClientState get _state => ref.read(_provider);
  bool get _saving => _state.saving;

  Future<void> _save() async {
    if (_saving) return;
    final notifier = _notifier;
    notifier.clearUsernameError();
    if (!_formKey.currentState!.validate()) return;
    final credentials = await notifier.create(
      _usernameCtrl.text,
      _passwordCtrl.text,
    );
    if (!mounted) return;
    if (credentials == null) {
      if (_state.usernameTakenError != null) {
        _formKey.currentState!.validate();
      } else if (_state.generalError != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_state.generalError!)));
      }
      return;
    }
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ClientCreatedDialog(
          username: credentials.username,
          password: credentials.password,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      notifier.complete();
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Client')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Login Credentials',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'Share these credentials with the client via WhatsApp or SMS.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _usernameCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Username'),
              onChanged: (_) => _notifier.clearUsernameError(),
              validator: _notifier.validateUsername,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Password'),
              validator: _notifier.validatePassword,
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Text('Create Client'),
            ),
          ],
        ),
      ),
    );
  }
}
