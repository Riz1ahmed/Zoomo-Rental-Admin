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

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Cycle Admin',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) => Consumer(
        builder: (_, ref, __) => AdminBottomSafeArea(
          protectSystemGestures: ref.watch(adminGestureProtectionProvider),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: ref.watch(sessionRepositoryProvider).isLoggedIn
          ? const AdminShell()
          : const LoginScreen(),
    );
  }
}
