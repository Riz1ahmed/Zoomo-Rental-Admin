import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// A confirmed payment stored in the shared top-level payments collection.
class PaymentRecord {
  final String id;
  final String clientId;
  final String username;
  final String clientName;
  final String billingMonth;
  final String amount;
  final DateTime? dueDate;
  final DateTime? confirmedAt;
  final DateTime? nextPaymentDate;
  final DocumentSnapshot<Map<String, dynamic>>? snapshot;

  const PaymentRecord({
    required this.id,
    required this.clientId,
    required this.username,
    required this.billingMonth,
    this.clientName = '',
    this.amount = '',
    this.dueDate,
    this.confirmedAt,
    this.nextPaymentDate,
    this.snapshot,
  });

  factory PaymentRecord.fromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return PaymentRecord(
      id: doc.id,
      clientId: data['clientId'] as String? ?? '',
      username: data['username'] as String? ?? '',
      clientName: data['clientName'] as String? ?? '',
      billingMonth: data['billingMonth'] as String? ?? '',
      amount: data['amount'] as String? ?? '',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      confirmedAt: (data['confirmedAt'] as Timestamp?)?.toDate(),
      nextPaymentDate: (data['nextPaymentDate'] as Timestamp?)?.toDate(),
      snapshot: doc,
    );
  }

  static String monthKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';

  static String monthLabel(String month) {
    final parsed = DateTime.tryParse('$month-01');
    return parsed == null ? month : DateFormat('MMMM yyyy').format(parsed);
  }

  String get clientLabel =>
      clientName.isEmpty ? username : '$clientName ($username)';

  static int newestFirst(PaymentRecord a, PaymentRecord b) {
    final month = b.billingMonth.compareTo(a.billingMonth);
    if (month != 0) return month;
    final time = (b.confirmedAt?.millisecondsSinceEpoch ?? 0)
        .compareTo(a.confirmedAt?.millisecondsSinceEpoch ?? 0);
    return time != 0 ? time : b.id.compareTo(a.id);
  }
}
