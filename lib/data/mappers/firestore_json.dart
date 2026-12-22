import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

/// Firestore's native instant retains nanosecond precision, unlike DateTime.
class FirestoreTimestampConverter
    implements JsonConverter<Timestamp?, Object?> {
  const FirestoreTimestampConverter();
  @override
  Timestamp? fromJson(Object? json) => json as Timestamp?;
  @override
  Object? toJson(Timestamp? value) => value;
}

String? optionalString(Object? value) => value is String ? value : null;
bool? legacyBoolean(Object? value) => value == null ? null : value == true;

int? strictOptionalInt(Object? value) => value as int?;
