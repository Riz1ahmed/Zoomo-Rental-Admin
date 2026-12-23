import 'package:ebike_admin/core/errors/bike_error.dart';
import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Raw errors cannot expose service details in UI', () {
    const fallback = 'Could not save your changes. Please try again.';
    for (final error in [
      StateError('internal/private/document/path'),
      const FormatException('private input or JSON'),
      ArgumentError('private request'),
      Exception('example service error'),
      'unexpected diagnostic text',
    ]) {
      expect(userErrorMessage(error, fallback), fallback);
    }
  });

  test(
    'Explicit user-facing errors keep actionable messages and error kinds',
    () {
      const fallback = 'Try again.';
      final stale = UserVisibleStateError('Notes changed. Reopen this screen.');
      const invalid = UserVisibleFormatException('Minimum 10 digits required.');
      final input = UserVisibleArgumentError('Use small letters (a–z).');
      expect(stale, isA<StateError>());
      expect(invalid, isA<FormatException>());
      expect(input, isA<ArgumentError>());
      expect(userErrorMessage(stale, fallback), stale.message);
      expect(userErrorMessage(invalid, fallback), invalid.message);
      expect(userErrorMessage(input, fallback), input.message);
      expect(
        userErrorMessage(
          const BikeException('Return the bike first.'),
          fallback,
        ),
        'Return the bike first.',
      );
      expect(
        userErrorMessage(PaymentAlreadyRecordedException(), fallback),
        'Payment for this month has already been recorded.',
      );
      expect(
        userErrorMessage(PaymentConfirmationUncertainException(), fallback),
        contains('review the payment date before retrying'),
      );
    },
  );
}
