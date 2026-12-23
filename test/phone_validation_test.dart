import 'package:ebike_admin/core/utils/phone_utils.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

void main() {
  test(
    'Phone validator accepts an optional plus and 10–15 ASCII digits only',
    () {
      for (final phone in [
        '',
        '1234567890',
        '+1234567890',
        '123456789012345',
        '+123456789012345',
        '+4930123456',
      ]) {
        expect(validatePhoneNumber(phone), isNull, reason: phone);
      }
      for (final phone in ['1', '123456789', '+123456789']) {
        expect(validatePhoneNumber(phone), 'Minimum 10 digits required.');
      }
      for (final phone in ['1234567890123456', '+1234567890123456']) {
        expect(validatePhoneNumber(phone), 'Maximum 15 digits allowed.');
      }
      for (final phone in [
        '+',
        '--',
        '( )',
        '12abc',
        '12+34',
        '++49',
        '12/34',
        '123\n456',
        '123\n',
        '123\r\n',
        ' 123',
        '123 ',
        '123 456',
        '+49 (30) 123-456',
        '12-34',
        '１２３',
        '১২৩',
        ' ',
      ]) {
        expect(
          validatePhoneNumber(phone),
          'Use digits only, with an optional leading +.',
        );
      }
      expect(validatePhoneNumber('', required: true), 'Required');
    },
  );

  test('Unchanged legacy phone and referrer remain untouched; invalid changed field rejected', () {
    final repo = FirestoreService(firestore: MemoryFirestore());
    final useCases = ClientUseCases(repo);
    final original = ClientModel(
      id: 'demo',
      username: 'demo',
      phone: ' old phone ',
      referrerPhone: '1234567890123456',
      fullName: 'Example',
    );
    ClientModel edit({String? phone, String? referrer}) =>
        ClientUseCases.withEditedInfo(
          original,
          fullName: 'New name',
          phone: phone ?? original.phone,
          batteries: original.batteries,
          rentalAmount: original.rentalAmount,
          referrerName: original.referrerName,
          referrerPhone: referrer ?? original.referrerPhone,
          address: original.address,
          selectedDate: original.nextPaymentDate,
        );
    final updated = edit();
    expect(updated.phone, original.phone);
    expect(updated.referrerPhone, original.referrerPhone);
    expect(useCases.changes(original, updated, dateChanged: false), {
      'fullName': 'New name',
    });
    expect(() => edit(phone: '1234567890123456'), throwsFormatException);
    expect(() => edit(phone: '123456789'), throwsFormatException);
    expect(() => edit(referrer: '+123456789'), throwsFormatException);
    expect(() => edit(referrer: 'abc'), throwsFormatException);
    final valid = edit(phone: '+4930123456', referrer: '');
    expect(useCases.changes(original, valid, dateChanged: false), {
      'fullName': 'New name',
      'phone': '+4930123456',
      'referrerPhone': '',
    });
    expect(
      () => useCases.changes(
        original,
        original.copyWith(phone: '12+3'),
        dateChanged: false,
      ),
      throwsFormatException,
    );
  });
}
