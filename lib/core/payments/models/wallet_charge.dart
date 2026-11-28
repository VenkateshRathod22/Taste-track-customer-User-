import '../../i18n/l10n.dart';
import '../../money/money.dart';

/// What paying an amount from the wallet would take — the `wallet` block of
/// a quote (orders, parcels, lab tests) or of `GET /api/payments/methods`
/// with `currency` + `amount` (docs/CURRENCY_EXCHANGE.md §API).
///
/// The wallet keeps its own currency. Paying an order priced in another one
/// converts at the server's rate: [amount] is what leaves the wallet, in the
/// wallet's currency; [orderAmount] is the order's total in its currency.
class WalletCharge {
  const WalletCharge({
    required this.currency,
    required this.balance,
    required this.orderAmount,
    required this.orderCurrency,
    required this.available,
    required this.sufficient,
    this.currencyFormat,
    this.amount,
    this.amountLabel,
    this.balanceLabel,
    this.crossCurrency = false,
    this.rateLabel,
    this.unavailableReason,
  });

  /// The wallet's currency code and how to print it.
  final String currency;
  final CurrencyFormat? currencyFormat;
  final double balance;

  /// What the wallet pays, in its own currency; null when it can't pay.
  final double? amount;
  final String? amountLabel;
  final String? balanceLabel;
  final double orderAmount;
  final String orderCurrency;

  /// The order is priced in another currency than the wallet's.
  final bool crossCurrency;

  /// False when no rate is available (or cross-currency wallet payments are
  /// switched off): the wallet can't pay this order at all.
  final bool available;

  /// [available] and the balance covers [amount].
  final bool sufficient;

  /// "1 AED = 75.42 PKR".
  final String? rateLabel;

  /// Why the wallet can't pay ([available] false), from the server.
  final String? unavailableReason;

  /// Prints an amount in the wallet's currency.
  String money(num value) => Money.format(value,
      currency: currencyFormat ?? CurrencyFormat.resolve(currency));

  /// [amount] as text, the server's label first.
  String? get amountText =>
      amountLabel ?? (amount == null ? null : money(amount!));

  String get balanceText => balanceLabel ?? money(balance);

  static WalletCharge? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final currency = json['currency']?.toString().trim().toUpperCase() ?? '';
    if (currency.isEmpty) return null;
    double? number(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('$v');
    String? text(Object? v) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    final available = json['available'] != false;
    final amount = number(json['amount']);
    final balance = number(json['balance']) ?? 0;
    return WalletCharge(
      currency: currency,
      currencyFormat:
          CurrencyFormat.fromJson(currency, json['currency_format']),
      balance: balance,
      balanceLabel: text(json['balance_label']),
      amount: amount,
      amountLabel: text(json['amount_label']),
      orderAmount: number(json['order_amount']) ?? 0,
      orderCurrency: text(json['order_currency'])?.toUpperCase() ?? currency,
      crossCurrency: json['cross_currency'] == true,
      available: available,
      sufficient: json['sufficient'] is bool
          ? json['sufficient'] as bool
          : available && amount != null && balance + 0.0001 >= amount,
      rateLabel: text(json['rate_label']),
      unavailableReason: text(json['unavailable_reason']),
    );
  }
}

/// Whether the wallet option can be picked for an order, and what its tile
/// says. Pure, so the rules are testable without widgets.
class WalletOptionState {
  const WalletOptionState({
    required this.enabled,
    required this.balanceText,
    this.chargeText,
    this.shortBalance = false,
    this.unavailableReason,
  });

  final bool enabled;

  /// The balance in the wallet's own currency.
  final String balanceText;

  /// Across currencies: "≈ 1,250 PKR from your wallet" — what will leave the
  /// wallet for this order, in its currency.
  final String? chargeText;

  /// The balance doesn't cover the order.
  final bool shortBalance;

  /// The wallet can't pay this order at all (no rate, switched off).
  final String? unavailableReason;

  /// [charge] (the quote's wallet block) is the authority when present.
  /// Without it the balance is compared to [orderTotal] only when both are in
  /// the same currency; across currencies without a server preview the
  /// wallet is left enabled only if the operator allows cross-currency
  /// payments (placement re-checks either way).
  static WalletOptionState evaluate({
    required double balance,
    required CurrencyFormat walletCurrency,
    double? orderTotal,
    CurrencyFormat? orderCurrency,
    WalletCharge? charge,
    bool crossCurrencyEnabled = true,
  }) {
    if (charge != null) {
      final cross = charge.crossCurrency;
      final amountText = charge.amountText;
      return WalletOptionState(
        enabled: charge.sufficient,
        balanceText: charge.balanceText,
        chargeText:
            cross && charge.available && amountText != null ? amountText : null,
        shortBalance: charge.available && !charge.sufficient,
        unavailableReason: charge.available ? null : charge.unavailableReason,
      );
    }

    final balanceText = Money.format(balance, currency: walletCurrency);
    if (orderTotal == null) {
      return WalletOptionState(enabled: true, balanceText: balanceText);
    }
    final sameCurrency = orderCurrency == null ||
        orderCurrency.code.toUpperCase() == walletCurrency.code.toUpperCase();
    if (sameCurrency) {
      final covers = balance + 0.0001 >= orderTotal;
      return WalletOptionState(
        enabled: covers,
        balanceText: balanceText,
        shortBalance: !covers,
      );
    }
    return WalletOptionState(
      enabled: crossCurrencyEnabled && balance > 0,
      balanceText: balanceText,
      shortBalance: crossCurrencyEnabled && balance <= 0,
    );
  }
}

/// "Paid from wallet: 1,250 PKR (≈ AED 16.50 at 1 AED = 75.42 PKR)" — or
/// without the rate part when nothing was converted.
String walletPaidLine(AppLocalizations l10n, String walletAmount,
        String orderTotal, String? rateLabel) =>
    rateLabel == null
        ? l10n.paymentPaidFromWallet(walletAmount)
        : l10n.paymentPaidFromWalletConverted(
            walletAmount, orderTotal, rateLabel);
