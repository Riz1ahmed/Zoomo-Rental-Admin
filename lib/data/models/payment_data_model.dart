import 'package:ebike_admin/domain/entities/payment_record.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ebike_admin/data/mappers/firestore_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_data_model.freezed.dart';
part 'payment_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class PaymentDataModel with _$PaymentDataModel {
  const factory PaymentDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? clientId,
    String? username,
    String? clientName,
    String? billingMonth,
    String? amount,
    String? notificationId,
    @FirestoreTimestampConverter() Timestamp? dueDate,
    @FirestoreTimestampConverter() Timestamp? confirmedAt,
    @FirestoreTimestampConverter() Timestamp? nextPaymentDate,
  }) = _PaymentDataModel;

  factory PaymentDataModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentDataModelFromJson(json);
}

extension PaymentDataModelEntity on PaymentDataModel {
  PaymentRecord toEntity() {
    return PaymentRecord(
      id: id,
      clientId: clientId ?? '',
      username: username ?? '',
      clientName: clientName ?? '',
      billingMonth: billingMonth ?? '',
      amount: amount ?? '',
      dueDate: (dueDate)?.toDate(),
      confirmedAt: (confirmedAt)?.toDate(),
    );
  }
}

PaymentRecord paymentFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
    PaymentDataModel.fromJson(doc.data()).copyWith(id: doc.id).toEntity();
