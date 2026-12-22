import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class BikeUseCases {
  final BikeRepository repository;
  const BikeUseCases(this.repository);
  Stream<List<Bike>> watchBikes() => repository.watchBikes();
  Stream<Bike?> watchBike(String id) => repository.watchBike(id);
  Stream<List<ClientModel>> watchBikeClients(String id) =>
      repository.watchBikeClients(id);
  Future<bool> idAvailable(String id) => repository.idAvailable(id);
  List<Bike> filterBikes(
    List<Bike> source, {
    required bool picking,
    required BikeStatus? status,
    required String search,
  }) {
    final q = search.trim().toUpperCase();
    return source
        .where(
          (bike) =>
              (picking
                  ? bike.status == BikeStatus.available
                  : status == null || bike.status == status) &&
              (bike.id.contains(q) || bike.notes.toUpperCase().contains(q)),
        )
        .toList();
  }

  Future<void> save({
    Bike? original,
    required String id,
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    required String notes,
  }) => original == null
      ? repository.createBike(
          id: id,
          color: color,
          status: status,
          notes: notes,
        )
      : repository.updateBike(
          original,
          color: color,
          mainBatteryId: mainBatteryId,
          status: status,
          notes: notes,
        );
  static bool canChangeStatus(Bike bike) => bike.status != BikeStatus.rented;
  Future<void> updateStatus(Bike bike, BikeStatus status) =>
      repository.updateBikeStatus(bike, status);
  Future<void> delete(Bike bike) =>
      repository.deleteBike(bike.id, expectedBike: bike);
  Future<void> change({
    required ClientModel client,
    required String newId,
    required BikeStatus returnedStatus,
  }) => repository.changeBike(
    clientId: client.id,
    expectedOldId: client.bikeNumber,
    newId: newId,
    returnedStatus: returnedStatus,
  );
}
