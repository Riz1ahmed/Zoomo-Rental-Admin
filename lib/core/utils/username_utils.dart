import 'dart:convert';

const usernameCharactersError =
    'Use small letters (a–z), numbers or underscores only.';
const usernameCharactersHint =
    'Use small letters (a–z), numbers (0–9), or underscores (_).';

String normalizeClientUsername(String value) => value.toLowerCase();

/// New accounts must be validated before normalization; never silently strip
/// whitespace or other invalid characters from a user's intended username.
String? validateClientUsername(String? value) {
  final username = value ?? '';
  if (username.isEmpty) return 'Required';
  if (RegExp(r'[^a-z0-9_]').hasMatch(username)) {
    return usernameCharactersError;
  }
  return validateLegacyUsernamePath(username);
}

/// Keep existing document/storage path safety rules when retiring old
/// usernames, including historically accepted punctuation and Unicode.
String? validateLegacyUsernamePath(String value) {
  final username = value.trim().toLowerCase();
  if (username.isEmpty) return 'Required';
  if (username.contains(RegExp(r'[/\r\n]'))) {
    return 'Username cannot contain / or line breaks.';
  }
  if (username == '.' || username == '..') {
    return 'Username cannot be . or ..';
  }
  if (RegExp(r'^__.*__$').hasMatch(username)) {
    return 'Usernames of the form __name__ are reserved.';
  }
  // Leave room for the clients/ prefix and document filenames in Storage paths.
  if (utf8.encode(username).length > 500) {
    return 'Username is too long. Use a shorter username.';
  }
  return null;
}
