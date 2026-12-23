import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/data/datasources/remote/firebase_initializer.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/admin_shell.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_bottom_safe_area.dart';
import 'package:ebike_admin/presentation/auth/login_screen.dart';
import 'package:ebike_admin/core/di/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  await AdminDependencies.session.init();
  runApp(const ProviderScope(child: AdminApp()));
}

class AdminApp extends ConsumerStatefulWidget {
  const AdminApp({super.key});

  @override
  ConsumerState<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends ConsumerState<AdminApp> {
  late final _ShellInsetsObserver _insets = _ShellInsetsObserver(
    initialShell: ref.read(sessionRepositoryProvider).isLoggedIn,
  );

  @override
  void dispose() {
    _insets.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cycle Admin',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    navigatorObservers: [_insets],
    builder: (context, child) => Consumer(
      builder: (_, ref, __) {
        final protect = ref.watch(adminGestureProtectionProvider);
        return ValueListenableBuilder<bool>(
          valueListenable: _insets.extended,
          child: child,
          builder: (_, shell, navigator) => AdminBottomSafeArea(
            protectSystemGestures: protect,
            extendShellBody: shell,
            child: navigator ?? const SizedBox.shrink(),
          ),
        );
      },
    ),
    home: ref.watch(sessionRepositoryProvider).isLoggedIn
        ? const AdminShell()
        : const LoginScreen(),
  );
}

/// Dialogs leave the underlying page's inset policy unchanged. Returning to a
/// detail route restores its former protected bottom viewport.
class _ShellInsetsObserver extends NavigatorObserver {
  _ShellInsetsObserver({required this.initialShell})
    : extended = ValueNotifier(initialShell);

  final bool initialShell;
  final ValueNotifier<bool> extended;
  bool _disposed = false;
  int _revision = 0;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    if (topRoute is! PageRoute) return;
    final shell =
        topRoute.settings.name == AdminShell.routeName ||
        (topRoute.settings.name == Navigator.defaultRouteName && initialShell);
    final revision = ++_revision;
    // Navigator can announce its initial route while the app is building.
    // Defer to the next frame and avoid stale updates after rapid navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && revision == _revision) extended.value = shell;
    });
  }

  void dispose() {
    _disposed = true;
    extended.dispose();
  }
}
