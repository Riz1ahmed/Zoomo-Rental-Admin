import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class ClientMapper {
  static ClientStatus statusFromString(String? value) {
    switch (value) {
      case 'pendingConfirmation':
        return ClientStatus.pendingConfirmation;
      case 'active':
        return ClientStatus.active;
      case 'inactive':
        return ClientStatus.inactive;
      case 'blocked':
        return ClientStatus.blocked;
      default:
        return ClientStatus.pendingInfo;
    }
  }

  static String statusToString(ClientStatus status) => status.name;

  static ClientModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ClientModel(
      id: doc.id,
      username: data['username'] ?? '',
      password: data['password'] ?? '',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      bikeNumber: data['bikeNumber'] ?? '',
      battery1: data['battery1'] ?? '',
      battery2: data['battery2'] ?? '',
      rentalAmount: data['rentalAmount'] ?? '',
      showRentalAmount: data['showRentalAmount'] == true,
      referrerName: data['referrerName'] ?? '',
      referrerPhone: data['referrerPhone'] ?? '',
      address: data['address'] ?? '',
      passportUrl: data['passportUrl'] ?? '',
      recepisseUrl: data['recepisseUrl'] ?? '',
      domicileUrl: data['domicileUrl'] ?? '',
      nextPaymentDate: (data['nextPaymentDate'] as Timestamp?)?.toDate(),
      paymentDayOfMonth: data['paymentDayOfMonth'] as int?,
      status: statusFromString(data['status']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      infoUpdatedAt: (data['infoUpdatedAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> toMap(ClientModel value) {
    return {
      'username': value.username,
      'password': value.password,
      'fullName': value.fullName,
      'phone': value.phone,
      'bikeNumber': value.bikeNumber,
      'battery1': value.battery1,
      'battery2': value.battery2,
      'rentalAmount': value.rentalAmount,
      'showRentalAmount': value.showRentalAmount,
      'referrerName': value.referrerName,
      'referrerPhone': value.referrerPhone,
      'address': value.address,
      'passportUrl': value.passportUrl,
      'recepisseUrl': value.recepisseUrl,
      'domicileUrl': value.domicileUrl,
      'nextPaymentDate': value.nextPaymentDate != null
          ? Timestamp.fromDate(value.nextPaymentDate!)
          : null,
      if (value.paymentDayOfMonth != null)
        'paymentDayOfMonth': value.paymentDayOfMonth,
      'status': statusToString(value.status),
      'createdAt': value.createdAt != null
          ? Timestamp.fromDate(value.createdAt!)
          : FieldValue.serverTimestamp(),
      if (value.infoUpdatedAt != null)
        'infoUpdatedAt': Timestamp.fromDate(value.infoUpdatedAt!),
    };
  }
}
