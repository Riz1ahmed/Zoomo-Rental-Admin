import 'bike_error.dart';
import 'client_errors.dart';

/// Explicitly authored user-facing messages retain the original error kinds.
/// Unrecognized errors must never be shown directly, because their diagnostic
/// text may include implementation details, document paths or personal data.
class UserVisibleStateError extends StateError {
  UserVisibleStateError(super.message);
}

class UserVisibleFormatException extends FormatException {
  const UserVisibleFormatException(super.message);
}

class UserVisibleArgumentError extends ArgumentError {
  UserVisibleArgumentError(String super.message);
}

String userErrorMessage(Object? error, String fallback) => switch (error) {
  BikeException() => error.message,
  UserVisibleStateError() => error.message,
  UserVisibleFormatException() => error.message,
  UserVisibleArgumentError() => error.message as String,
  DuplicateClientUsernameException() => error.toString(),
  PaymentDateChangedException() => error.toString(),
  PaymentConfirmationUncertainException() => error.toString(),
  _ => fallback,
};
