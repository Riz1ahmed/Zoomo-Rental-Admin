import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Advances the due date by one calendar month', () {
    final result =
        PaymentConfirmationResult.forDueDate(DateTime(2026, 12, 19), null);
    expect(result.nextPaymentDate, DateTime(2027, 1, 19));
    expect(result.paymentDayOfMonth, 19);
    expect(result.notificationMessage, contains('December 2026'));
    expect(result.notificationMessage, contains('confirmed as paid'));
    expect(result.notificationMessage, contains('19 Jan 2027'));
  });

  test('Clamps a short month while preserving the original billing day', () {
    final january =
        PaymentConfirmationResult.forDueDate(DateTime(2027, 1, 31), null);
    expect(january.nextPaymentDate, DateTime(2027, 2, 28));
    expect(january.paymentDayOfMonth, 31);

    final february = PaymentConfirmationResult.forDueDate(
        january.nextPaymentDate, january.paymentDayOfMonth);
    expect(february.nextPaymentDate, DateTime(2027, 3, 31));
  });

  test('Supports February in a leap year', () {
    final result =
        PaymentConfirmationResult.forDueDate(DateTime(2028, 1, 30), 30);
    expect(result.nextPaymentDate, DateTime(2028, 2, 29));
    expect(result.paymentDayOfMonth, 30);
  });

  test('Preserves a newly selected billing day', () {
    final result =
        PaymentConfirmationResult.forDueDate(DateTime(2027, 4, 17), 17);
    expect(result.nextPaymentDate, DateTime(2027, 5, 17));
  });

  test('Uses the manually changed date if an old billing day is inconsistent',
      () {
    final result =
        PaymentConfirmationResult.forDueDate(DateTime(2027, 4, 17), 31);
    expect(result.nextPaymentDate, DateTime(2027, 5, 17));
    expect(result.paymentDayOfMonth, 17);
  });
}
