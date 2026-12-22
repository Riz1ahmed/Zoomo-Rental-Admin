import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class BikeRepositoryImpl implements BikeRepository {
  final BikeService source;
  const BikeRepositoryImpl(this.source);
  @override
  Stream<List<Bike>> watchBikes() => source.watchBikes();
  @override
  Stream<Bike?> watchBike(String id) => source.watchBike(id);
  @override
  Stream<List<ClientModel>> watchBikeClients(String id) =>
      source.watchBikeClients(id);
  @override
  Future<bool> idAvailable(String id) => source.idAvailable(id);
  @override
  Future<void> createBike({
    required String id,
    required String color,
    required BikeStatus status,
    String notes = '',
  }) => source.createBike(id: id, color: color, status: status, notes: notes);
  @override
  Future<void> updateBike(
    Bike original, {
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    required String notes,
  }) => source.updateBike(
    original,
    color: color,
    mainBatteryId: mainBatteryId,
    status: status,
    notes: notes,
  );
  @override
  Future<void> updateBikeStatus(Bike original, BikeStatus status) =>
      source.updateBikeStatus(original, status);
  @override
  Future<void> deleteBike(String id, {Bike? expectedBike}) =>
      source.deleteBike(id, expectedBike: expectedBike);
  @override
  Future<void> changeBike({
    required String clientId,
    required String expectedOldId,
    required String newId,
    required BikeStatus returnedStatus,
  }) => source.changeBike(
    clientId: clientId,
    expectedOldId: expectedOldId,
    newId: newId,
    returnedStatus: returnedStatus,
  );
}
