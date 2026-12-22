import 'dart:convert';

String? validateClientUsername(String? value) {
  final username = (value ?? '').trim().toLowerCase();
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
  // The username is also a folder name in Firebase Storage. Leave room
  // for the clients/ prefix and document filenames in Storage paths.
  if (utf8.encode(username).length > 500) {
    return 'Username is too long (maximum 500 UTF-8 bytes).';
  }
  return null;
}
