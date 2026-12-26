import 'package:intl/intl.dart';

/// Supported currency metadata for offline display formatting.
class CurrencyInfo {
  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.locale,
  });

  final String code;
  final String symbol;
  final String name;
  final String locale;
}

/// Formats integer savings amounts without floating-point rounding issues.
abstract final class CurrencyFormatter {
  static const List<CurrencyInfo> supportedCurrencies = [
    CurrencyInfo(
      code: 'INR',
      symbol: '₹',
      name: 'Indian Rupee',
      locale: 'en_IN',
    ),
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar', locale: 'en_US'),
    CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro', locale: 'en_IE'),
    CurrencyInfo(
      code: 'GBP',
      symbol: '£',
      name: 'British Pound',
      locale: 'en_GB',
    ),
  ];

  static CurrencyInfo infoFor(String currencyCode) {
    final upper = currencyCode.toUpperCase();
    return supportedCurrencies.firstWhere(
      (c) => c.code == upper,
      orElse: () => supportedCurrencies.first,
    );
  }

  static String symbolFor(String currencyCode) => infoFor(currencyCode).symbol;

  /// Formats a whole-number [amount] using the currency's grouping convention.
  static String format(int amount, {String currencyCode = 'INR'}) {
    final info = infoFor(currencyCode);
    final formatter = NumberFormat.currency(
      locale: info.locale,
      symbol: info.symbol,
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Formats a whole-number [amount] with grouping separators only (no symbol).
  static String formatNumber(int amount, {String currencyCode = 'INR'}) {
    final info = infoFor(currencyCode);
    return NumberFormat.decimalPattern(info.locale).format(amount);
  }
}
