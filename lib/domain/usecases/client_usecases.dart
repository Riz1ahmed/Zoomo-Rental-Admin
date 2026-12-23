import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:ebike_admin/domain/entities/battery.dart';
import 'package:ebike_admin/core/utils/phone_utils.dart';
import 'package:ebike_admin/core/utils/username_utils.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class ClientUseCases {
  final ClientRepository repository;
  const ClientUseCases(this.repository);
  Stream<List<ClientModel>> watchClients() => repository.watchClients();
  Future<ClientModel?> getClient(String id) =>
      repository.getClient(id).timeout(const Duration(seconds: 15));
  Future<void> createClient(String username, String password) async {
    final error = validateClientUsername(username);
    if (error != null) throw UserVisibleArgumentError(error);
    await repository.createClient(
      username: normalizeClientUsername(username),
      password: password,
    );
  }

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
    required List<Battery> batteries,
    required String rentalAmount,
    required String referrerName,
    required String referrerPhone,
    required String address,
    required DateTime? selectedDate,
  }) {
    final dateChanged = hasDateChange(original, selectedDate);
    return original.copyWith(
      fullName: fullName.trim(),
      phone: prepareEditedPhoneNumber(phone, original.phone),
      batteries: sameBatteries(batteries, original.batteries)
          ? original.batteries
          : validateBatteries(batteries),
      rentalAmount: rentalAmount.trim(),
      referrerName: referrerName.trim(),
      referrerPhone: prepareEditedPhoneNumber(
        referrerPhone,
        original.referrerPhone,
      ),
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
  }) {
    final phoneError = validateEditedPhoneNumber(updated.phone, original.phone);
    final referrerError = validateEditedPhoneNumber(
      updated.referrerPhone,
      original.referrerPhone,
    );
    if (phoneError != null) throw UserVisibleFormatException(phoneError);
    if (referrerError != null) throw UserVisibleFormatException(referrerError);
    return {
      if (updated.fullName != original.fullName) 'fullName': updated.fullName,
      if (updated.phone != original.phone) 'phone': updated.phone,
      if (!sameBatteries(updated.batteries, original.batteries))
        'batteries': (
          original: original.batteries,
          updated: validateBatteries(updated.batteries),
        ),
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
  }

  Future<void> saveChanges(String id, Map<String, dynamic> fields) =>
      repository.updateClient(id, fields).timeout(const Duration(seconds: 20));
  Future<void> updateRentalVisibility(String id, bool visible) =>
      saveChanges(id, {'showRentalAmount': visible});
  Future<bool> confirmClient(ClientModel client) =>
      repository.confirmClient(client.id, client.infoUpdatedAt);
  Future<bool> toggleBlock(ClientModel client) => repository.setStatus(
    client.id,
    client.status == ClientStatus.blocked
        ? ClientStatus.active
        : ClientStatus.blocked,
  );
  Future<bool> toggleInactive(ClientModel client) => repository.setInactive(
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
