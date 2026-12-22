import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';

class PaymentUseCases {
  final PaymentRepository repository;
  const PaymentUseCases(this.repository);

  /// The repository executes the due-date calculation and writes atomically
  /// against the latest server state, never against an outdated UI copy.
  Future<PaymentConfirmationResult> confirmPayment(
          String id, DateTime expectedDate) =>
      repository.confirmPayment(id, expectedDate);
  Future<PaymentHistoryPage> loadHistory(
          {String? clientId, String? billingMonth, PageCursor? cursor}) =>
      repository.loadPaymentHistory(
          clientId: clientId, billingMonth: billingMonth, cursor: cursor);
}
