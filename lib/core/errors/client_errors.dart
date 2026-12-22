class DuplicateClientUsernameException implements Exception {
  @override
  String toString() => 'A client with this username already exists.';
}

class PaymentDateChangedException implements Exception {
  @override
  String toString() =>
      'The next payment date has changed. Please review it before confirming again.';
}

class PaymentAlreadyRecordedException extends PaymentDateChangedException {
  @override
  String toString() => 'Payment for this month has already been recorded.';
}

class PaymentConfirmationUncertainException implements Exception {
  @override
  String toString() =>
      'Could not verify the payment confirmation. Check your connection and review the payment date before retrying.';
}
