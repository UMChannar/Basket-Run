import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _usd = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 2,
  );

  /// Formats integer minor units (cents) as a currency string, e.g. 450 -> "$4.50".
  static String formatCents(int cents) => _usd.format(cents / 100);
}
