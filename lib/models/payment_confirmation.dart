import 'dart:math' as math;

import 'package:intl/intl.dart';

class PaymentConfirmationResult {
  final DateTime paidDate;
  final DateTime nextPaymentDate;
  final int paymentDayOfMonth;

  const PaymentConfirmationResult({
    required this.paidDate,
    required this.nextPaymentDate,
    required this.paymentDayOfMonth,
  });

  factory PaymentConfirmationResult.forDueDate(
      DateTime dueDate, int? savedDay) {
    final lastDayOfCurrentMonth =
        DateTime.utc(dueDate.year, dueDate.month + 1, 0).day;
    final paymentDay = savedDay != null &&
            savedDay >= 1 &&
            savedDay <= 31 &&
            math.min(savedDay, lastDayOfCurrentMonth) == dueDate.day
        ? savedDay
        : dueDate.day;
    final nextMonth = DateTime.utc(dueDate.year, dueDate.month + 1);
    final lastDay = DateTime.utc(nextMonth.year, nextMonth.month + 1, 0).day;
    final nextDay = math.min(paymentDay, lastDay);
    final nextDate = dueDate.isUtc
        ? DateTime.utc(nextMonth.year, nextMonth.month, nextDay)
        : DateTime(nextMonth.year, nextMonth.month, nextDay);

    return PaymentConfirmationResult(
      paidDate: dueDate,
      nextPaymentDate: nextDate,
      paymentDayOfMonth: paymentDay,
    );
  }

  String get notificationMessage =>
      'Your rental payment for ${DateFormat('MMMM yyyy').format(paidDate)} '
      'has been confirmed as paid. '
      'Next payment date: ${DateFormat('dd MMM yyyy').format(nextPaymentDate)}.';
}
