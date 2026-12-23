import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/di/dependencies.dart';

import 'login_notifier.dart';
import 'developer_credit.dart';

import 'package:url_launcher/url_launcher.dart';

import '../common/rental_design.dart';
import '../common/widgets/admin_bottom_safe_area.dart';
import '../common/widgets/rental_primary_button.dart';
import 'login_hero.dart';
import 'login_content_layout.dart';

import 'package:flutter/services.dart';
import 'package:ebike_admin/presentation/common/admin_shell.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final ExternalWebsiteLauncher websiteLauncher;
  const LoginScreen({super.key, this.websiteLauncher = launchUrl});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final _usernameCtrl = TextEditingController(
    text: ref.read(sessionRepositoryProvider).lastUsername ?? '',
  );
  final _passwordCtrl = TextEditingController();
  final _instance = Object();
  late final _provider = loginProvider(_instance);

  Future<void> _login() async {
    final username = _usernameCtrl.text;
    final password = _passwordCtrl.text;
    if (await ref.read(_provider.notifier).login(username, password) &&
        mounted) {
      ref.invalidate(adminGestureProtectionProvider);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          settings: const RouteSettings(name: AdminShell.routeName),
          builder: (_) => const AdminShell(),
        ),
      );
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
    final login = ref.watch(_provider);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    return Theme(
      data: RentalDesign.lightTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: RentalDesign.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Match the actual window, not the physical display. Keep the
                // header preference stable while the keyboard opens; layout
                // still gives mandatory controls priority over decoration.
                final roominess = math
                    .min(
                      constraints.maxWidth / 390,
                      (constraints.maxHeight + keyboardHeight) / 780,
                    )
                    .clamp(0.0, 1.0)
                    .toDouble();
                final top = 12 + 8 * roominess;
                final pinFooter =
                    keyboardHeight == 0 && constraints.maxHeight >= 180;
                final footer = DeveloperCredit(
                  launcher: widget.websiteLauncher,
                );
                final form = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: RentalDesign.surface,
                        borderRadius: BorderRadius.circular(
                          RentalDesign.radius,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Sign in',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: RentalDesign.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Use your account credentials.',
                            style: TextStyle(
                              fontSize: 14,
                              color: RentalDesign.muted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const _FieldLabel('Username'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _usernameCtrl,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            decoration: const InputDecoration(
                              hintText: 'Enter admin username',
                            ),
                          ),
                          const SizedBox(height: 18),
                          const _FieldLabel('Password'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: login.obscurePassword,
                            enableSuggestions: false,
                            autocorrect: false,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            decoration: InputDecoration(
                              hintText: 'Enter password',
                              suffixIcon: IconButton(
                                tooltip: login.passwordTooltip,
                                icon: Icon(
                                  login.obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: RentalDesign.muted,
                                ),
                                onPressed: () => ref
                                    .read(_provider.notifier)
                                    .togglePassword(),
                              ),
                            ),
                            onSubmitted: (_) => _login(),
                          ),
                          if (login.error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              login.error!,
                              style: const TextStyle(
                                color: RentalDesign.danger,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          RentalPrimaryButton(
                            label: 'Login',
                            loading: login.loading,
                            onPressed: _login,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Authorized administrators only.',
                      style: TextStyle(fontSize: 12, color: RentalDesign.muted),
                      textAlign: TextAlign.center,
                    ),
                    if (!pinFooter) ...[const SizedBox(height: 16), footer],
                  ],
                );
                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, scrollConstraints) =>
                            SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(20, top, 20, 12),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 450,
                                  ),
                                  child: LoginContentLayout(
                                    viewportHeight: math.max(
                                      0,
                                      scrollConstraints.maxHeight - top - 12,
                                    ),
                                    hero: LoginHero(roominess: roominess),
                                    form: form,
                                  ),
                                ),
                              ),
                            ),
                      ),
                    ),
                    if (pinFooter)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: footer,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: RentalDesign.ink,
    ),
  );
}
