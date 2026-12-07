import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/utils/api.dart';

void main() {
  group('API value helpers', () {
    test('toDouble reads numbers, strings and legacy Mongo decimals', () {
      expect(toDouble(12.5), 12.5);
      expect(toDouble('12.50'), 12.5);
      expect(toDouble({r'$numberDecimal': '3.25'}), 3.25);
      expect(toDouble(null), 0);
      expect(toDouble('abc'), 0);
    });

    test('toInt is tolerant', () {
      expect(toInt(7), 7);
      expect(toInt('7'), 7);
      expect(toInt(null), 0);
    });

    test('errorMessageFrom flattens validate.js style errors', () {
      expect(errorMessageFrom({'error': 'Wrong password!!'}), 'Wrong password!!');
      expect(
        errorMessageFrom({
          'error': {
            'email': ['is not valid'],
          },
        }),
        'email is not valid',
      );
      expect(errorMessageFrom(null), isNotEmpty);
    });
  });
}
