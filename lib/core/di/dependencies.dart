import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/data/repositories/session_repository_impl.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/data/datasources/local/session.dart';
import 'package:ebike_admin/data/repositories/admin_repository_impl.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/session_repository.dart';

/// Composition root. Presentation obtains a domain port or injects a fake.
class AdminDependencies {
  AdminDependencies._();
  static AdminRepository repository() =>
      AdminRepositoryImpl(FirestoreService());
  static SessionRepository get session =>
      SessionRepositoryImpl(Session.instance);
}

final adminRepositoryProvider =
    Provider<AdminRepository>((ref) => AdminDependencies.repository());
final sessionRepositoryProvider =
    Provider<SessionRepository>((ref) => AdminDependencies.session);
