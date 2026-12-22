import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';
import 'package:ebike_admin/domain/usecases/message_usecases.dart';
import 'package:ebike_admin/domain/usecases/auth_usecases.dart';

// Retain existing explicitly injected repositories in widget tests; production
// routes otherwise share the same application-scoped repository.
final authUseCasesProvider = Provider((ref) => AuthUseCases(
    ref.watch(adminRepositoryProvider), ref.watch(sessionRepositoryProvider)));
final clientsProvider = StreamProvider.autoDispose
    .family<List<ClientModel>, AdminRepository>(
        (ref, repo) => ClientUseCases(repo).watchClients(),
        retry: (_, __) => null);
final bikesProvider = StreamProvider.autoDispose
    .family<List<Bike>, BikeRepository>(
        (ref, repo) => BikeUseCases(repo).watchBikes(),
        retry: (_, __) => null);
final bikeProvider = StreamProvider.autoDispose
    .family<Bike?, (BikeRepository, String)>(
        (ref, args) => BikeUseCases(args.$1).watchBike(args.$2),
        retry: (_, __) => null);
final bikeClientsProvider = StreamProvider.autoDispose
    .family<List<ClientModel>, (BikeRepository, String)>(
        (ref, args) => BikeUseCases(args.$1).watchBikeClients(args.$2),
        retry: (_, __) => null);
final recentMessagesProvider = StreamProvider.autoDispose
    .family<List<ClientNotification>, (AdminRepository, List<String>)>(
        (ref, args) => MessageUseCases(args.$1).watchRecent(args.$2),
        retry: (_, __) => null);
