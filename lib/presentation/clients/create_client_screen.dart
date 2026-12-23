import 'package:ebike_admin/core/utils/username_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/create_client_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:share_plus/share_plus.dart';

import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_surface.dart';
import '../common/action_notifier.dart';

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
  late final _shareProvider = actionProvider(_instance);
  CreateClientNotifier get _notifier => ref.read(_provider.notifier);
  Future<void> _save() async {
    final notifier = _notifier;
    notifier.clearUsernameError();
    if (!_formKey.currentState!.validate()) return;
    final credentials = await notifier.create(
      _usernameCtrl.text,
      _passwordCtrl.text,
    );
    if (!mounted) return;
    if (credentials == null) {
      final state = ref.read(_provider);
      if (state.usernameTakenError != null) {
        _formKey.currentState!.validate();
      } else if (state.generalError != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.generalError!)));
      }
      return;
    }
    _usernameCtrl.text = credentials.username;
    _passwordCtrl.text = credentials.password;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: RentalDesign.lime),
            SizedBox(width: 10),
            Expanded(child: Text('Rider created successfully')),
          ],
        ),
        backgroundColor: RentalDesign.ink,
      ),
    );
  }

  Future<void> _share(BuildContext context, CreatedCredentials details) async {
    final box = context.findRenderObject();
    final origin = box is RenderBox
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    try {
      await ref
          .read(_shareProvider.notifier)
          .run(
            () => SharePlus.instance.share(
              ShareParams(
                text: details.shareMessage,
                subject: 'Cycle Rider Login Details',
                sharePositionOrigin: origin,
              ),
            ),
          );
    } catch (_) {
      /* Render the share error from provider. */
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
    final state = ref.watch(_provider);
    final share = ref.watch(_shareProvider);
    final created = state.created;
    return Scaffold(
      appBar: const RentalHeader(
        title: 'Create rider',
        subtitle: 'Add a new rental account',
        showBack: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            RentalSurface(
              padding: const EdgeInsets.all(18),
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Login credentials',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Share with the rider after creating their account.',
                    style: TextStyle(color: RentalDesign.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Username',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _usernameCtrl,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textCapitalization: TextCapitalization.none,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: state.fieldsEnabled,
                    decoration: InputDecoration(
                      hintText: 'Enter username',
                      errorMaxLines: 2,
                      suffixIcon: created == null
                          ? null
                          : const Icon(Icons.lock_outline, size: 17),
                    ),
                    onChanged: (_) => _notifier.clearUsernameError(),
                    validator: _notifier.validateUsername,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    usernameCharactersHint,
                    style: TextStyle(color: RentalDesign.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Password',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _passwordCtrl,
                    enabled: state.fieldsEnabled,
                    obscureText: state.obscurePassword,
                    enableSuggestions: false,
                    autocorrect: false,
                    validator: _notifier.validatePassword,
                    decoration: InputDecoration(
                      hintText: 'Enter password',
                      suffixIcon: created == null
                          ? IconButton(
                              tooltip: state.visibilityTooltip,
                              icon: Icon(
                                state.obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: _notifier.togglePassword,
                            )
                          : const Icon(Icons.lock_outline, size: 17),
                    ),
                  ),
                  if (share.error != null) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Could not open sharing. Please try again.',
                      style: TextStyle(color: RentalDesign.danger),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: state.loading || share.busy
                              ? null
                              : () => Navigator.pop(context),
                          child: Text(created == null ? 'Cancel' : 'Done'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: created == null
                            ? ElevatedButton(
                                onPressed: state.loading ? null : _save,
                                child: state.loading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Create rider'),
                              )
                            : Builder(
                                builder: (buttonContext) => ElevatedButton.icon(
                                  onPressed: share.busy
                                      ? null
                                      : () => _share(buttonContext, created),
                                  icon: const Icon(
                                    Icons.share_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Share'),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
