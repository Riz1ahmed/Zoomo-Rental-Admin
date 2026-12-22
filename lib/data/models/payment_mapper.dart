import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';

class PaymentMapper {
  static PaymentRecord fromDoc(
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
    );
  }
}
