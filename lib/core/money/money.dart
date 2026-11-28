import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../config/app_bootstrap.dart';
import '../config/app_config_controller.dart';

/// How to print amounts in one currency: the symbol and its side, the
/// separators and the precision. The active market supplies one; orders and
/// the wallet carry their own (`currency_format` from the API), because a
/// past order stays in the currency it was paid in even after the customer
/// moves market.
class CurrencyFormat {
  const CurrencyFormat({
    required this.code,
    required this.symbol,
    this.symbolSuffix = false,
    this.decimals = 2,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
  });

  final String code;
  final String symbol;
  final bool symbolSuffix;
  final int decimals;
  final String thousandsSeparator;
  final String decimalSeparator;

  factory CurrencyFormat.fromMarket(MarketInfo market) => CurrencyFormat(
        code: market.currencyCode,
        symbol: market.currencySymbol,
        symbolSuffix: market.symbolSuffix,
        decimals: market.decimals,
        thousandsSeparator: market.thousandsSeparator,
        decimalSeparator: market.decimalSeparator,
      );

  /// Parses the backend's `Market::moneyFormat()` shape
  /// (`{symbol, position, decimals, decimal, thousands}`).
  static CurrencyFormat? fromJson(String code, Object? json) {
    if (json is! Map) return null;
    final symbol = json['symbol']?.toString();
    if (symbol == null || symbol.isEmpty) return null;
    final decimals = json['decimals'];
    return CurrencyFormat(
      code: code.toUpperCase(),
      symbol: symbol,
      symbolSuffix: json['position'] == 'suffix',
      decimals: decimals is num ? decimals.toInt() : 2,
      thousandsSeparator: json['thousands']?.toString() ?? ',',
      decimalSeparator: json['decimal']?.toString() ?? '.',
    );
  }

  /// The format for [code]: the server's [json] when sent, the active market
  /// when it prices in that currency, else intl's symbol and precision for
  /// the code (kept in the market's separators). Null code → the market.
  static CurrencyFormat resolve(String? code, {Object? json}) {
    final market = Money.marketFormat;
    final upper = code?.trim().toUpperCase() ?? '';
    if (upper.isEmpty) return market;

    final fromServer = fromJson(upper, json);
    if (fromServer != null) return fromServer;
    if (upper == market.code.toUpperCase()) return market;

    try {
      final intl = NumberFormat.simpleCurrency(name: upper);
      return CurrencyFormat(
        code: upper,
        symbol: intl.currencySymbol,
        decimals: intl.decimalDigits ?? 2,
        thousandsSeparator: market.thousandsSeparator,
        decimalSeparator: market.decimalSeparator,
      );
    } catch (_) {
      return CurrencyFormat(
        code: upper,
        symbol: upper,
        symbolSuffix: true,
        thousandsSeparator: market.thousandsSeparator,
        decimalSeparator: market.decimalSeparator,
      );
    }
  }
}

/// The one place an amount becomes a string. Reads the active market so the
/// symbol, its side, the separators and the decimals follow the country the
/// customer is ordering in — never a hard-coded '$'. Pass [currency] to print
/// an amount that belongs to something else (an order, the wallet).
abstract final class Money {
  static MarketInfo get _market => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().market
      : MarketInfo.fallback;

  /// The active market's format.
  static CurrencyFormat get marketFormat => CurrencyFormat.fromMarket(_market);

  /// The bare currency symbol, for input prefixes and the like.
  static String get symbol => _market.currencySymbol;

  static String get currencyCode => _market.currencyCode;

  /// `Money.format(1234.5)` → `$1,234.50`, or `1.234,50 €` in a suffix market.
  ///
  /// [signed] prefixes positive amounts with `+` (ledger rows). [decimals]
  /// overrides the precision for round figures in copy ("Add $25 for free
  /// delivery"). [currency] prints in that currency instead of the market's.
  static String format(
    num amount, {
    bool signed = false,
    int? decimals,
    CurrencyFormat? currency,
  }) {
    final spec = currency ?? marketFormat;
    final value = amount.toDouble();
    final number = _number(value.abs(), decimals ?? spec.decimals, spec);
    final withSymbol =
        spec.symbolSuffix ? '$number ${spec.symbol}' : '${spec.symbol}$number';

    if (value < 0) return '−$withSymbol';
    return signed ? '+$withSymbol' : withSymbol;
  }

  static String _number(double value, int decimals, CurrencyFormat spec) {
    final fixed = value.toStringAsFixed(decimals);
    final dot = fixed.indexOf('.');
    final whole = dot == -1 ? fixed : fixed.substring(0, dot);
    final fraction = dot == -1 ? '' : fixed.substring(dot + 1);

    final grouped = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final fromEnd = whole.length - i;
      if (i > 0 && fromEnd % 3 == 0) grouped.write(spec.thousandsSeparator);
      grouped.write(whole[i]);
    }

    return fraction.isEmpty
        ? grouped.toString()
        : '$grouped${spec.decimalSeparator}$fraction';
  }
}
