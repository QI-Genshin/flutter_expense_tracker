import 'package:intl/intl.dart';

class CurrencyUtils {
  static String format(double amount, {String symbol = '\$', int decimalDigits = 2}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  static String formatCompact(double amount, {String symbol = '\$'}) {
    final formatter = NumberFormat.compactCurrency(symbol: symbol);
    return formatter.format(amount);
  }

  static String formatWithSign(double amount, {String symbol = '\$'}) {
    final prefix = amount >= 0 ? '+' : '';
    return '$prefix${format(amount.abs(), symbol: symbol)}';
  }

  static String formatSimple(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2);
  }

  static double parse(String value) {
    final cleanValue = value.replaceAll(RegExp(r'[^\d.-]'), '');
    return double.tryParse(cleanValue) ?? 0.0;
  }
}
