import 'package:flutter/services.dart';

/// Editing permits empty or a single leading +, but never silently truncates
/// pasted input. Old invalid values may be shortened to correct them.
class PhoneNumberFormatter extends TextInputFormatter {
  static final _pattern = RegExp(r'^\+?[0-9]{0,15}$');
  const PhoneNumberFormatter();
  static bool _valid(String text) =>
      _pattern.firstMatch(text)?.end == text.length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_valid(newValue.text)) return newValue;
    if (!_valid(oldValue.text) && _isDeletion(oldValue.text, newValue.text)) {
      return newValue;
    }
    return oldValue;
  }

  static bool _isDeletion(String oldText, String newText) {
    if (newText.length >= oldText.length) return false;
    var index = 0;
    for (final code in oldText.codeUnits) {
      if (index < newText.length && code == newText.codeUnitAt(index)) index++;
    }
    return index == newText.length;
  }
}
