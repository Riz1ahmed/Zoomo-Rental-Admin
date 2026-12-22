import 'package:ebike_admin/data/mappers/battery_codec.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ebike_admin/data/mappers/firestore_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'client_data_model.freezed.dart';
part 'client_data_model.g.dart';

/// Typed Firestore fields; document ID is external to the JSON payload.
@freezed
abstract class ClientDataModel with _$ClientDataModel {
  const factory ClientDataModel({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    String? username,
    String? password,
    String? fullName,
    String? phone,
    String? bikeNumber,
    String? battery1,
    String? battery2,
    @JsonKey(readValue: readBatteryList) List<String>? batteries,
    String? rentalAmount,
    String? referrerName,
    String? referrerPhone,
    String? address,
    String? passportUrl,
    String? recepisseUrl,
    String? domicileUrl,
    String? status,
    String? inactivePreviousStatus,
    @JsonKey(fromJson: legacyBoolean) bool? showRentalAmount,
    @JsonKey(fromJson: strictOptionalInt) int? paymentDayOfMonth,
    @FirestoreTimestampConverter() Timestamp? nextPaymentDate,
    @FirestoreTimestampConverter() Timestamp? createdAt,
    @FirestoreTimestampConverter() Timestamp? infoUpdatedAt,
    @FirestoreTimestampConverter() Timestamp? inactivatedAt,
    @FirestoreTimestampConverter() Timestamp? reactivatedAt,
  }) = _ClientDataModel;

  factory ClientDataModel.fromJson(Map<String, dynamic> json) =>
      _$ClientDataModelFromJson(json);
}

ClientStatus clientStatusFromString(String? value) {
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

String clientStatusToString(ClientStatus status) => status.name;

extension ClientDataModelEntity on ClientDataModel {
  ClientModel toEntity() {
    return ClientModel(
      id: id,
      username: username ?? '',
      fullName: fullName ?? '',
      phone: phone ?? '',
      bikeNumber: bikeNumber ?? '',
      batteries: batteries == null
          ? decodeLegacyBatteries(battery1, battery2)
          : decodeBatteries(batteries!),
      rentalAmount: rentalAmount ?? '',
      showRentalAmount: showRentalAmount == true,
      referrerName: referrerName ?? '',
      referrerPhone: referrerPhone ?? '',
      address: address ?? '',
      passportUrl: passportUrl ?? '',
      recepisseUrl: recepisseUrl ?? '',
      domicileUrl: domicileUrl ?? '',
      nextPaymentDate: (nextPaymentDate)?.toDate(),
      paymentDayOfMonth: paymentDayOfMonth,
      status: clientStatusFromString(status),
      infoUpdatedAt: (infoUpdatedAt)?.toDate(),
    );
  }
}

ClientModel clientFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
    ClientDataModel.fromJson(doc.data() ?? {}).copyWith(id: doc.id).toEntity();

Map<String, dynamic> encodeBatteryEdit(BatteryEdit edit) => {
  'batteries': encodeBatteries(edit.updated),
};
