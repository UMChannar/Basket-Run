import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('phoneNumber validates length of digits', () {
      expect(Validators.phoneNumber(''), isNotNull);
      expect(Validators.phoneNumber('123'), isNotNull);
      expect(Validators.phoneNumber('+1 (415) 890-4421'), isNull);
    });

    test('otpCode requires exactly 6 digits', () {
      expect(Validators.otpCode('12345'), isNotNull);
      expect(Validators.otpCode('12345a'), isNotNull);
      expect(Validators.otpCode('123456'), isNull);
    });

    test('email validates basic format', () {
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('usama@basketrun.demo'), isNull);
    });
  });

  group('CurrencyFormatter', () {
    test('formats minor units (cents) accurately', () {
      expect(CurrencyFormatter.formatCents(0), r'$0.00');
      expect(CurrencyFormatter.formatCents(299), r'$2.99');
      expect(CurrencyFormatter.formatCents(3500), r'$35.00');
    });
  });
}
