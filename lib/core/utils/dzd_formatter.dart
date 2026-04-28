import 'package:intl/intl.dart';

class DzdFormatter {
  DzdFormatter._();

  /// Formats a DZD amount as: 1.500,00 DZD (European-style, standard in Algeria)
  static String format(double amount, {String locale = 'fr_DZ'}) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: 'DZD',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Compact format: 1.5k DZD
  static String compact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M DZD';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k DZD';
    }
    return '${amount.toStringAsFixed(0)} DZD';
  }

  /// Price with discount display
  static (String current, String? original) withDiscount(
    double price,
    double? discountPrice,
  ) {
    if (discountPrice != null && discountPrice < price) {
      return (format(discountPrice), format(price));
    }
    return (format(price), null);
  }

  /// Discount percentage
  static int discountPercent(double original, double discounted) {
    return (((original - discounted) / original) * 100).round();
  }
}
