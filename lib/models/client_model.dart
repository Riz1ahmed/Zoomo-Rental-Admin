import 'package:cloud_firestore/cloud_firestore.dart';

/// Lifecycle of a client account.
/// pendingInfo        -> client hasn't filled the info form yet
/// pendingConfirmation-> client submitted, waiting for admin to confirm
/// active             -> confirmed, cycle handed over, in good standing
/// blocked            -> payment issue, cycle access blocked
enum ClientStatus { pendingInfo, pendingConfirmation, active, blocked, inactive }

enum ClientFilter {
  all('All Clients'),
  active('Active'),
  dueSoon('Payment Due Soon'),
  blocked('Blocked'),
  inactive('Inactive');

  const ClientFilter(this.label);
  final String label;

  bool matches(ClientModel client, DateTime now) {
    if (client.status == ClientStatus.inactive) return this == ClientFilter.inactive;
    switch (this) {
      case ClientFilter.inactive:
        return false;
      case ClientFilter.all:
        return true;
      case ClientFilter.active:
        return client.status == ClientStatus.active;
      case ClientFilter.blocked:
        return client.status == ClientStatus.blocked;
      case ClientFilter.dueSoon:
        final paymentDate = client.nextPaymentDate;
        if (paymentDate == null) return false;
        // Compare calendar dates so the time of day and DST do not affect
        // which payments fall within the next three days.
        final today = DateTime.utc(now.year, now.month, now.day);
        final due = DateTime.utc(
          paymentDate.year,
          paymentDate.month,
          paymentDate.day,
        );
        final days = due.difference(today).inDays;
        return days >= 0 && days <= 3;
    }
  }
}

ClientStatus statusFromString(String? value) {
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

String statusToString(ClientStatus status) => status.name;

class ClientModel {
  final String id; // Firestore doc id
  final String username;
  final String password; // plain text by design (see README note)
  final String fullName;
  final String phone;
  final String bikeNumber;
  final String battery1;
  final String battery2;
  final String rentalAmount;
  final bool showRentalAmount;
  final String referrerName;
  final String referrerPhone;
  final String address;
  final String passportUrl;
  final String recepisseUrl;
  final String domicileUrl;
  final DateTime? nextPaymentDate;
  final int? paymentDayOfMonth;
  final ClientStatus status;
  final DateTime? createdAt;
  final DateTime? infoUpdatedAt;

  ClientModel({
    required this.id,
    required this.username,
    required this.password,
    this.fullName = '',
    this.phone = '',
    this.bikeNumber = '',
    this.battery1 = '',
    this.battery2 = '',
    this.rentalAmount = '',
    this.showRentalAmount = false,
    this.referrerName = '',
    this.referrerPhone = '',
    this.address = '',
    this.passportUrl = '',
    this.recepisseUrl = '',
    this.domicileUrl = '',
    this.nextPaymentDate,
    this.paymentDayOfMonth,
    this.status = ClientStatus.pendingInfo,
    this.createdAt,
    this.infoUpdatedAt,
  });

  factory ClientModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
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

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'fullName': fullName,
      'phone': phone,
      'bikeNumber': bikeNumber,
      'battery1': battery1,
      'battery2': battery2,
      'rentalAmount': rentalAmount,
      'showRentalAmount': showRentalAmount,
      'referrerName': referrerName,
      'referrerPhone': referrerPhone,
      'address': address,
      'passportUrl': passportUrl,
      'recepisseUrl': recepisseUrl,
      'domicileUrl': domicileUrl,
      'nextPaymentDate': nextPaymentDate != null ? Timestamp.fromDate(nextPaymentDate!) : null,
      if (paymentDayOfMonth != null) 'paymentDayOfMonth': paymentDayOfMonth,
      'status': statusToString(status),
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      if (infoUpdatedAt != null) 'infoUpdatedAt': Timestamp.fromDate(infoUpdatedAt!),
    };
  }

  ClientModel copyWith({
    String? fullName,
    String? phone,
    String? bikeNumber,
    String? battery1,
    String? battery2,
    String? rentalAmount,
    bool? showRentalAmount,
    String? referrerName,
    String? referrerPhone,
    String? address,
    DateTime? nextPaymentDate,
    int? paymentDayOfMonth,
    ClientStatus? status,
  }) {
    return ClientModel(
      id: id,
      username: username,
      password: password,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      bikeNumber: bikeNumber ?? this.bikeNumber,
      battery1: battery1 ?? this.battery1,
      battery2: battery2 ?? this.battery2,
      rentalAmount: rentalAmount ?? this.rentalAmount,
      showRentalAmount: showRentalAmount ?? this.showRentalAmount,
      referrerName: referrerName ?? this.referrerName,
      referrerPhone: referrerPhone ?? this.referrerPhone,
      address: address ?? this.address,
      passportUrl: passportUrl,
      recepisseUrl: recepisseUrl,
      domicileUrl: domicileUrl,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      paymentDayOfMonth: paymentDayOfMonth ?? this.paymentDayOfMonth,
      status: status ?? this.status,
      createdAt: createdAt,
      infoUpdatedAt: infoUpdatedAt,
    );
  }
}
