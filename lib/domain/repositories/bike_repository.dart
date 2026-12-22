import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

abstract interface class BikeRepository {
  Stream<List<Bike>> watchBikes();
  Stream<Bike?> watchBike(String id);
  Stream<List<ClientModel>> watchBikeClients(String id);
  Future<bool> idAvailable(String id);
  Future<void> createBike({
    required String id,
    required String color,
    required BikeStatus status,
    String notes = '',
  });
  Future<void> updateBike(
    Bike original, {
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    required String notes,
  });
  Future<void> updateBikeStatus(Bike original, BikeStatus status);
  Future<void> deleteBike(String id, {Bike? expectedBike});
  Future<void> changeBike({
    required String clientId,
    required String expectedOldId,
    required String newId,
    required BikeStatus returnedStatus,
  });
}
