import 'package:ebike_admin/presentation/common/widgets/phone_number_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('whole-input regex rejects invalid paste without truncation', () {
    const formatter = PhoneNumberFormatter();
    TextEditingValue v(String text) => TextEditingValue(text: text);
    for (final invalid in [
      '1234567890123456',
      '+1234567890123456',
      '12 34',
      '12-34',
      '(12)',
      '12+34',
      'abc',
      '123\n',
    ]) {
      expect(formatter.formatEditUpdate(v('123'), v(invalid)).text, '123');
    }
    for (final valid in ['', '+', '123', '+123456789012345']) {
      expect(formatter.formatEditUpdate(v('123'), v(valid)).text, valid);
    }
  });
  test('invalid legacy phone can be corrected by deleting invalid content', () {
    const formatter = PhoneNumberFormatter();
    const legacy = TextEditingValue(text: '12 34abc');
    expect(
      formatter
          .formatEditUpdate(legacy, const TextEditingValue(text: '12 34ab'))
          .text,
      '12 34ab',
    );
    expect(
      formatter
          .formatEditUpdate(legacy, const TextEditingValue(text: '12 34xyz'))
          .text,
      legacy.text,
    );
    expect(
      formatter
          .formatEditUpdate(legacy, const TextEditingValue(text: '1234'))
          .text,
      '1234',
    );
  });
}
