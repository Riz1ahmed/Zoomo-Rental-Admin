import 'package:ebike_admin/core/errors/user_visible_error.dart';

/// E.164 allows at most 15 digits, including any country code.
const minPhoneDigits = 10;
const maxPhoneDigits = 15;
final _phonePattern = RegExp(r'^\+?[0-9]{10,15}$');
final _digitsPattern = RegExp(r'^\+?[0-9]+$');

bool _matchesWhole(RegExp pattern, String value) =>
    pattern.firstMatch(value)?.end == value.length;

String? validatePhoneNumber(String? value, {bool required = false}) {
  final phone = value ?? '';
  if (phone.isEmpty) return required ? 'Required' : null;
  if (_matchesWhole(_phonePattern, phone)) return null;
  if (_matchesWhole(_digitsPattern, phone)) {
    final digits = phone.startsWith('+') ? phone.length - 1 : phone.length;
    return digits < minPhoneDigits
        ? 'Minimum $minPhoneDigits digits required.'
        : 'Maximum $maxPhoneDigits digits allowed.';
  }
  return 'Use digits only, with an optional leading +.';
}

/// Legacy data may contain formatting that the current form would reject.
/// Do not validate or rewrite a field the user hasn't edited.
String? validateEditedPhoneNumber(String value, String original) =>
    value == original ? null : validatePhoneNumber(value);

String prepareEditedPhoneNumber(String value, String original) {
  final error = validateEditedPhoneNumber(value, original);
  if (error != null) throw UserVisibleFormatException(error);
  return value;
}
