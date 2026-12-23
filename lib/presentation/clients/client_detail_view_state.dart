import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_amount.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';

import 'client_list_view.dart';

/// Display data for a document row, independent of its widget.
class ClientDocumentView {
  final String label, url;
  const ClientDocumentView(this.label, this.url);

  bool get canOpen => url.isNotEmpty;
  String get status => canOpen ? 'Uploaded by rider' : 'Not uploaded yet';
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
  String get usernameLabel => usernameDisplay(client.username);
  bool get hasFullName => client.fullName.isNotEmpty;
  String get title =>
      client.fullName.isEmpty ? client.username : client.fullName;
  String get statusLabel => switch (client.status) {
    ClientStatus.inactive => 'Inactive',
    ClientStatus.pendingInfo => 'Waiting for rider to fill info',
    ClientStatus.pendingConfirmation => 'Needs confirmation',
    ClientStatus.active => 'Active',
    ClientStatus.blocked => 'Blocked',
  };

  Color get statusColor =>
      ClientStatusBadgeView.fromStatus(client.status).color;
  bool get showConfirm => ClientUseCases.canConfirm(client);
  String get approvalBannerMessage =>
      'Rider submitted their information. Review it before confirming.';
  String get approvalDialogTitle => 'Confirm rider?';
  String get approvalDialogMessage =>
      'Approve this rider’s submitted information and unlock their dashboard. A notification will be sent to the rider.';
  String get approvalDialogAction => 'Confirm';
  bool get showToggleBlock => ClientUseCases.canToggleBlock(client);
  String get blockLabel =>
      ClientUseCases.isBlocked(client) ? 'Unblock' : 'Block';
  String get blockDialogTitle =>
      ClientUseCases.isBlocked(client) ? 'Unblock rider?' : 'Block rider?';
  String get blockDialogMessage => ClientUseCases.isBlocked(client)
      ? 'Remove the block from this rider’s account. A notification will be sent to the rider.'
      : 'Mark this rider’s account as blocked. A notification will be sent to the rider.';
  String get blockSuccess => ClientUseCases.isBlocked(client)
      ? 'Rider unblocked. The rider has a new notification.'
      : 'Rider blocked. The rider has a new notification.';
  Color get blockColor =>
      ClientUseCases.isBlocked(client) ? AppColors.primary : AppColors.danger;
  String get bikeNumber => client.bikeNumber;
  bool get hasBike => bikeNumber.isNotEmpty;
  String get assignBikeLabel => hasBike ? 'Change Bike' : 'Assign Bike';
  bool get canAssignBike => !busy && ClientUseCases.canAssignBike(client);
  bool get canConfirmPayment =>
      !busy && ClientUseCases.canConfirmPayment(client);

  /// Confirmation records the saved due-date month, not the current
  /// calendar month (particularly important when payment is overdue).
  String paymentActionLabelFor(DateTime? dueDate) => dueDate == null
      ? 'Confirm scheduled payment'
      : 'Confirm ${DateFormat('MMMM').format(dueDate)} payment';
  String get paymentActionLabel =>
      paymentActionLabelFor(client.nextPaymentDate);
  String paymentDialogTitleFor(DateTime dueDate) =>
      'Confirm ${DateFormat('MMMM yyyy').format(dueDate)} payment?';
  String get paymentDateLabel => selectedPaymentDate == null
      ? 'Select date'
      : DateFormat('dd MMM yyyy').format(selectedPaymentDate!);
  String display(String value) => value.trim().isEmpty ? '—' : value;
  List<(String, String)> get personalRows => [
    ('Phone number', display(client.phone)),
    ('Current address', display(client.address)),
    ('Referrer name', display(client.referrerName)),
    ('Referrer phone', display(client.referrerPhone)),
  ];
  List<(String, bool)> get batteries => [
    for (final battery in client.batteries) (battery.id, battery.isMain),
  ];
  String get rentalAmountLabel =>
      display(formatEuroAmount(client.rentalAmount));
  String get documentsCount =>
      '${documents.where((d) => d.canOpen).length}/${documents.length}';
  String get batteriesCount => '${batteries.length}';
  List<(String, String)> paymentReview(DateTime dueDate) {
    final next = PaymentConfirmationResult.forDueDate(
      dueDate,
      client.paymentDayOfMonth,
    ).nextPaymentDate;
    final format = DateFormat('dd MMM yyyy');
    return [
      ('Amount', rentalAmountLabel),
      ('Payment due', format.format(dueDate)),
      ('New due date', format.format(next)),
    ];
  }

  bool get showRentalAmount => client.showRentalAmount;
  List<ClientDocumentView> get documents => [
    ClientDocumentView('Passport Copy', client.passportUrl),
    ClientDocumentView('Récépissé / Séjour Copy', client.recepisseUrl),
    ClientDocumentView('Domicile / Proof of Address', client.domicileUrl),
  ];
  bool get restoring => ClientUseCases.isInactive(client);
  String get inactiveLabel => restoring ? 'Reactivate' : 'Inactive';
  String get inactiveDialogTitle =>
      restoring ? 'Reactivate rider?' : 'Make rider inactive?';
  String get inactiveDialogMessage => restoring
      ? 'Restore the previous account status. Please review the payment date before starting a new rental. All information and history will remain. A notification will be sent to the rider.'
      : 'Hide this rider from regular lists and payment-due counts. All information and history will remain, and you can reactivate later. A notification will be sent to the rider.';
  String get inactiveDialogAction => restoring ? 'Reactivate' : 'Make Inactive';
  String get inactiveSuccess => restoring
      ? 'Rider reactivated. The rider has a new notification. Review the payment date before renting again.'
      : 'Rider is now inactive. The rider has a new notification.';
}
