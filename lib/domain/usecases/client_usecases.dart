import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class ClientUseCases {
  final ClientRepository repository;
  const ClientUseCases(this.repository);
  Stream<List<ClientModel>> watchClients() => repository.watchClients();
  Future<ClientModel?> getClient(String id) =>
      repository.getClient(id).timeout(const Duration(seconds: 15));
  Future<void> createClient(String username, String password) =>
      repository.createClient(username: username, password: password);

  static bool canConfirm(ClientModel client) =>
      client.status == ClientStatus.pendingConfirmation;
  static bool canToggleBlock(ClientModel client) =>
      client.status == ClientStatus.active ||
      client.status == ClientStatus.blocked;
  static bool isBlocked(ClientModel client) =>
      client.status == ClientStatus.blocked;
  static bool isInactive(ClientModel client) =>
      client.status == ClientStatus.inactive;
  static bool canAssignBike(ClientModel client) => !isInactive(client);
  static bool canConfirmPayment(ClientModel client) => !isInactive(client);
  static bool canToggleInactive(ClientModel client) =>
      isInactive(client) || client.bikeNumber.trim().isEmpty;
  static bool hasSavedPaymentDate(ClientModel client, DateTime? selected) =>
      client.nextPaymentDate != null && selected == client.nextPaymentDate;

  /// Preserve billing day unless an actual new date has been selected.
  static ClientModel withEditedInfo(
    ClientModel original, {
    required String fullName,
    required String phone,
    required String battery1,
    required String battery2,
    required String rentalAmount,
    required String referrerName,
    required String referrerPhone,
    required String address,
    required DateTime? selectedDate,
  }) {
    final dateChanged = hasDateChange(original, selectedDate);
    return original.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      battery1: battery1.trim(),
      battery2: battery2.trim(),
      rentalAmount: rentalAmount.trim(),
      referrerName: referrerName.trim(),
      referrerPhone: referrerPhone.trim(),
      address: address.trim(),
      nextPaymentDate: selectedDate,
      paymentDayOfMonth: dateChanged ? selectedDate!.day : null,
    );
  }

  static bool hasDateChange(ClientModel client, DateTime? selectedDate) =>
      selectedDate != null && selectedDate != client.nextPaymentDate;

  /// Build a minimal patch: edits to unrelated details must never restore a
  /// previously advanced payment date.
  Map<String, dynamic> changes(
    ClientModel original,
    ClientModel updated, {
    required bool dateChanged,
  }) => {
    if (updated.fullName != original.fullName) 'fullName': updated.fullName,
    if (updated.phone != original.phone) 'phone': updated.phone,
    if (updated.battery1 != original.battery1) 'battery1': updated.battery1,
    if (updated.battery2 != original.battery2) 'battery2': updated.battery2,
    if (updated.rentalAmount != original.rentalAmount)
      'rentalAmount': updated.rentalAmount,
    if (updated.referrerName != original.referrerName)
      'referrerName': updated.referrerName,
    if (updated.referrerPhone != original.referrerPhone)
      'referrerPhone': updated.referrerPhone,
    if (updated.address != original.address) 'address': updated.address,
    if (dateChanged) ...{
      'nextPaymentDate': updated.nextPaymentDate,
      'paymentDayOfMonth': updated.paymentDayOfMonth,
    },
  };
  Future<void> saveChanges(String id, Map<String, dynamic> fields) =>
      repository.updateClient(id, fields).timeout(const Duration(seconds: 20));
  Future<void> updateRentalVisibility(String id, bool visible) =>
      saveChanges(id, {'showRentalAmount': visible});
  Future<bool> confirmClient(ClientModel client) =>
      repository.confirmClient(client.id, client.infoUpdatedAt);
  Future<void> toggleBlock(ClientModel client) => repository.setStatus(
    client.id,
    client.status == ClientStatus.blocked
        ? ClientStatus.active
        : ClientStatus.blocked,
  );
  Future<void> toggleInactive(ClientModel client) => repository.setInactive(
    client.id,
    inactive: client.status != ClientStatus.inactive,
    expectedStatus: client.status,
  );
  Future<void> deleteClient(ClientModel client) => repository.deleteClient(
    client.id,
    expectedUsername: client.username,
    expectedBikeNumber: client.bikeNumber,
  );
  List<ClientModel> filterClients(
    List<ClientModel> clients,
    ClientFilter filter,
    String query,
    DateTime now,
  ) {
    final q = query.trim().toLowerCase();
    return clients
        .where(
          (c) =>
              filter.matches(c, now) &&
              (q.isEmpty ||
                  c.fullName.toLowerCase().contains(q) ||
                  c.phone.toLowerCase().contains(q) ||
                  c.bikeNumber.toLowerCase().contains(q) ||
                  c.username.toLowerCase().contains(q)),
        )
        .toList();
  }
}
