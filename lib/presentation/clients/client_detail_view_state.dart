import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';

import 'client_list_view.dart';

/// Display data for a document row, independent of its widget.
class ClientDocumentView {
  final String label, url;
  const ClientDocumentView(this.label, this.url);

  bool get canOpen => url.isNotEmpty;
  String get status => canOpen ? 'Uploaded by client' : 'Not uploaded yet';
  IconData get icon => canOpen ? Icons.description : Icons.description_outlined;
  Color get color => canOpen ? AppColors.primary : AppColors.textSecondary;
}

/// Detail header and actions; UI consumes only these prepared properties.
class ClientDetailView {
  final ClientModel client;
  final DateTime? selectedPaymentDate;
  final bool busy;
  const ClientDetailView(this.client, this.selectedPaymentDate, this.busy);

  String get id => client.id;
  String get username => client.username;
  String get title =>
      client.fullName.isEmpty ? client.username : client.fullName;
  String get statusLabel => switch (client.status) {
    ClientStatus.inactive => 'Inactive',
    ClientStatus.pendingInfo => 'Waiting for client to fill info',
    ClientStatus.pendingConfirmation =>
      'Client submitted — needs your confirmation',
    ClientStatus.active => 'Active',
    ClientStatus.blocked => 'Blocked',
  };

  Color get statusColor =>
      ClientStatusBadgeView.fromStatus(client.status).color;
  bool get showConfirm => ClientUseCases.canConfirm(client);
  bool get showToggleBlock => ClientUseCases.canToggleBlock(client);
  String get blockLabel =>
      ClientUseCases.isBlocked(client) ? 'Unblock' : 'Block';
  Color get blockColor =>
      ClientUseCases.isBlocked(client) ? AppColors.primary : AppColors.danger;
  String get bikeNumber => client.bikeNumber;
  bool get hasBike => bikeNumber.isNotEmpty;
  String get assignBikeLabel => hasBike ? 'Change Bike' : 'Assign Bike';
  bool get canAssignBike => !busy && ClientUseCases.canAssignBike(client);
  bool get canConfirmPayment =>
      !busy && ClientUseCases.canConfirmPayment(client);
  String get paymentDateLabel => selectedPaymentDate == null
      ? 'Select date'
      : DateFormat('dd MMM yyyy').format(selectedPaymentDate!);
  bool get showRentalAmount => client.showRentalAmount;
  List<ClientDocumentView> get documents => [
    ClientDocumentView('Passport Copy', client.passportUrl),
    ClientDocumentView('Récépissé / Séjour Copy', client.recepisseUrl),
    ClientDocumentView('Domicile / Proof of Address', client.domicileUrl),
  ];
  bool get restoring => ClientUseCases.isInactive(client);
  String get inactiveLabel => restoring ? 'Reactivate' : 'Inactive';
  String get inactiveDialogTitle =>
      restoring ? 'Reactivate client?' : 'Make client inactive?';
  String get inactiveDialogMessage => restoring
      ? 'Restore the previous account status. Please review the payment date before starting a new rental. All information and history will remain.'
      : 'Hide this client from regular lists and payment-due counts. All information and history will remain, and you can reactivate later.';
  String get inactiveDialogAction => restoring ? 'Reactivate' : 'Make Inactive';
  String get inactiveSuccess => restoring
      ? 'Client reactivated. Review the payment date before renting again.'
      : 'Client is now inactive.';
}
