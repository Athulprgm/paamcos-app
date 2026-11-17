import 'package:intl/intl.dart';

/// Indian Rupee formatting helpers (`en_IN` grouping: ₹1,25,000.00).
class InrFormatter {
  InrFormatter._();

  static final NumberFormat _full = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _plain = NumberFormat.decimalPattern('en_IN');

  /// `₹1,25,000.00`
  static String format(double value) => _full.format(value);

  /// `₹1,25,000` (no decimals) - used for compact card values.
  static String formatWhole(double value) => _whole.format(value);

  /// Grouped plain number without the currency symbol.
  static String plain(double value) => _plain.format(value);

  /// Short hand currency: `₹12.5K`, `₹1.25L`, `₹2.30Cr`.
  static String compact(double value) {
    final double abs = value.abs();
    final String sign = value.isNegative ? '-' : '';
    if (abs >= 10000000) {
      return '$sign₹${(abs / 10000000).toStringAsFixed(2)} Cr';
    }
    if (abs >= 100000) {
      return '$sign₹${(abs / 100000).toStringAsFixed(2)} L';
    }
    if (abs >= 1000) {
      return '$sign₹${(abs / 1000).toStringAsFixed(1)} K';
    }
    return format(value);
  }

  /// `12.5%`
  static String percent(double value, {int decimals = 1}) =>
      '${value.toStringAsFixed(decimals)}%';
}
