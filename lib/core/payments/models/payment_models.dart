import '../../i18n/l10n.dart';
import '../../network/api_media.dart';
import '../../money/money.dart';
import 'wallet_charge.dart';

export 'wallet_charge.dart';

/// Which gateway a payment runs through.
///
/// Mirrors the backend `PaymentGatewayType` enum. Unknown values fall back to
/// [unknown] so a newly added server-side gateway can't crash an older client.
enum PaymentGateway {
  stripe,
  paypal,
  razorpay,
  myFatoorah,
  flutterwave,
  bkash,
  mercadoPago,
  paytabs,
  tabby,
  paymob,
  midtrans,
  unknown;

  static PaymentGateway fromKey(String? key) => switch (key) {
        'stripe' => PaymentGateway.stripe,
        'paypal' => PaymentGateway.paypal,
        'razorpay' => PaymentGateway.razorpay,
        'my_fatoorah' => PaymentGateway.myFatoorah,
        'flutterwave' => PaymentGateway.flutterwave,
        'bkash' => PaymentGateway.bkash,
        'mercado_pago' => PaymentGateway.mercadoPago,
        'paytabs' => PaymentGateway.paytabs,
        'tabby' => PaymentGateway.tabby,
        'paymob' => PaymentGateway.paymob,
        'midtrans' => PaymentGateway.midtrans,
        _ => PaymentGateway.unknown,
      };

  String get key => switch (this) {
        PaymentGateway.stripe => 'stripe',
        PaymentGateway.paypal => 'paypal',
        PaymentGateway.razorpay => 'razorpay',
        PaymentGateway.myFatoorah => 'my_fatoorah',
        PaymentGateway.flutterwave => 'flutterwave',
        PaymentGateway.bkash => 'bkash',
        PaymentGateway.mercadoPago => 'mercado_pago',
        PaymentGateway.paytabs => 'paytabs',
        PaymentGateway.tabby => 'tabby',
        PaymentGateway.paymob => 'paymob',
        PaymentGateway.midtrans => 'midtrans',
        PaymentGateway.unknown => 'unknown',
      };

  /// Gateways we drive with a native SDK rather than a hosted redirect.
  bool get isNative =>
      this == PaymentGateway.stripe || this == PaymentGateway.razorpay;
}

/// A gateway the operator has switched on server-side.
class PaymentGatewayOption {
  const PaymentGatewayOption({
    required this.gateway,
    required this.label,
    required this.mode,
    this.publicKey,
    this.imageUrl,
    this.currencies,
    this.ordersOnly = false,
  });

  final PaymentGateway gateway;
  final String label;
  final String mode;

  /// Currencies this gateway can charge (upper-case codes); null = any.
  final List<String>? currencies;

  /// Whether it can charge [currencyCode] (unknown currency → yes).
  bool supports(String? currencyCode) {
    final code = currencyCode?.trim().toUpperCase() ?? '';
    final list = currencies;
    return code.isEmpty || list == null || list.contains(code);
  }

  /// Pays for orders only (Tabby): the wallet top-up leaves it out.
  final bool ordersOnly;

  /// Publishable key only — the server never sends secret keys.
  final String? publicKey;
  final String? imageUrl;

  bool get isTestMode => mode == 'test';

  factory PaymentGatewayOption.fromJson(Map<String, dynamic> json) {
    return PaymentGatewayOption(
      gateway: PaymentGateway.fromKey(json['type'] as String?),
      label: json['label'] as String? ?? '',
      mode: json['mode'] as String? ?? 'test',
      publicKey: json['public_key'] as String?,
      imageUrl: resolveMediaUrl(json['image'] as String?),
      currencies: json['currencies'] is List
          ? (json['currencies'] as List)
              .map((c) => c.toString().trim().toUpperCase())
              .where((c) => c.isNotEmpty)
              .toList(growable: false)
          : null,
      ordersOnly: json['orders_only'] == true,
    );
  }
}

/// What the checkout picker can offer: gateways, wallet, and cash.
class PaymentMethodsResponse {
  const PaymentMethodsResponse({
    required this.gateways,
    required this.walletBalance,
    required this.cashOnDelivery,
    this.walletCurrency,
    this.crossCurrencyEnabled = true,
    this.walletCharge,
  });

  final List<PaymentGatewayOption> gateways;
  final double walletBalance;
  final bool cashOnDelivery;

  /// The wallet's own currency (`wallet.currency` + `currency_format`) —
  /// not necessarily the store's. Null from an older backend.
  final CurrencyFormat? walletCurrency;

  /// Whether the operator lets the wallet pay orders in other currencies.
  final bool crossCurrencyEnabled;

  /// `wallet.charge`: the preview for the `currency` + `amount` asked for.
  final WalletCharge? walletCharge;

  factory PaymentMethodsResponse.fromJson(Map<String, dynamic> json) {
    final wallet = json['wallet'] is Map
        ? Map<String, dynamic>.from(json['wallet'] as Map)
        : const <String, dynamic>{};
    final walletCode = wallet['currency']?.toString().trim() ?? '';
    return PaymentMethodsResponse(
      walletCurrency: walletCode.isEmpty
          ? null
          : CurrencyFormat.resolve(walletCode, json: wallet['currency_format']),
      crossCurrencyEnabled: wallet['cross_currency_enabled'] != false,
      walletCharge: WalletCharge.fromJson(wallet['charge']),
      gateways: (json['gateways'] as List? ?? const [])
          .whereType<Map>()
          .map((g) =>
              PaymentGatewayOption.fromJson(Map<String, dynamic>.from(g)))
          .where((g) => g.gateway != PaymentGateway.unknown)
          .toList(growable: false),
      walletBalance: (wallet['balance'] as num?)?.toDouble() ?? 0,
      cashOnDelivery: json['cash_on_delivery'] as bool? ?? true,
    );
  }
}

/// Server response to starting a payment. Carries only client-safe values.
class PaymentInitiation {
  const PaymentInitiation({
    required this.reference,
    required this.gateway,
    required this.amount,
    required this.currency,
    this.redirectUrl,
    this.params = const {},
    this.amountMinor,
    this.currencyExponent,
  });

  /// Top-level `amount_minor`: the integer the provider's SDK expects.
  final int? amountMinor;

  /// Top-level `currency_exponent`: the currency's minor-unit digits.
  final int? currencyExponent;

  final String reference;
  final PaymentGateway gateway;
  final double amount;
  final String currency;
  final String? redirectUrl;
  final Map<String, dynamic> params;

  String? get clientSecret => params['client_secret'] as String?;
  String? get publishableKey => params['publishable_key'] as String?;
  String? get orderId => params['order_id'] as String?;
  String? get keyId => params['key_id'] as String?;

  /// The amount in the currency's minor units, as the gateway order was
  /// created with (Razorpay `params.amount`; `amount_minor` when a server
  /// sends it explicitly). Falls back to converting [amount] with the
  /// currency's own precision — never a blind ×100, which is wrong for
  /// zero- and three-decimal currencies (JPY, KWD…).
  int get minorAmount {
    final top = amountMinor;
    if (top != null) return top;
    for (final raw in [params['amount_minor'], params['amount']]) {
      if (raw is int) return raw;
      if (raw is num && raw == raw.roundToDouble()) return raw.toInt();
      if (raw is String && int.tryParse(raw) != null) return int.parse(raw);
    }
    final decimals =
        currencyExponent ?? CurrencyFormat.resolve(currency).decimals;
    var factor = 1;
    for (var i = 0; i < decimals; i++) {
      factor *= 10;
    }
    return (amount * factor).round();
  }

  factory PaymentInitiation.fromJson(Map<String, dynamic> json) {
    return PaymentInitiation(
      reference: json['reference'] as String? ?? '',
      gateway: PaymentGateway.fromKey(json['gateway'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      redirectUrl: json['redirect_url'] as String?,
      params: Map<String, dynamic>.from(json['params'] as Map? ?? const {}),
      amountMinor: (json['amount_minor'] as num?)?.toInt(),
      currencyExponent: (json['currency_exponent'] as num?)?.toInt(),
    );
  }
}

/// Mirrors the backend `PaymentStatus` enum. [processing] and [pending] are
/// both "not settled yet"; [refunded] means money moved and came back.
enum PaymentResultStatus {
  succeeded,
  pending,
  processing,
  failed,
  cancelled,
  refunded,
}

/// The outcome of a payment, as confirmed by the server.
class PaymentResult {
  const PaymentResult({
    required this.status,
    this.reference,
    this.message,
    this.walletBalance,
  });

  final PaymentResultStatus status;
  final String? reference;
  final String? message;
  final double? walletBalance;

  bool get succeeded => status == PaymentResultStatus.succeeded;
  bool get cancelled => status == PaymentResultStatus.cancelled;

  /// The provider hasn't settled yet — neither paid nor failed.
  bool get isUnsettled =>
      status == PaymentResultStatus.pending ||
      status == PaymentResultStatus.processing;

  PaymentResult.cancelledByUser()
      : status = PaymentResultStatus.cancelled,
        reference = null,
        message = l10n.paymentCancelled,
        walletBalance = null;

  factory PaymentResult.failure(String message, {String? reference}) =>
      PaymentResult(
        status: PaymentResultStatus.failed,
        message: message,
        reference: reference,
      );

  factory PaymentResult.fromVerifyJson(Map<String, dynamic> json) {
    final status = switch (json['status'] as String?) {
      'succeeded' => PaymentResultStatus.succeeded,
      'cancelled' => PaymentResultStatus.cancelled,
      'failed' => PaymentResultStatus.failed,
      'processing' => PaymentResultStatus.processing,
      'refunded' => PaymentResultStatus.refunded,
      _ => PaymentResultStatus.pending,
    };

    final reason = json['failure_reason'] as String?;

    return PaymentResult(
      status: status,
      reference: json['reference'] as String?,
      message: reason != null && reason.isNotEmpty
          ? reason
          : switch (status) {
              PaymentResultStatus.pending ||
              PaymentResultStatus.processing =>
                l10n.payStillProcessing,
              PaymentResultStatus.refunded => l10n.payRefunded,
              PaymentResultStatus.failed => l10n.paymentFailed,
              PaymentResultStatus.cancelled => l10n.paymentCancelled,
              PaymentResultStatus.succeeded => null,
            },
      walletBalance: (json['wallet_balance'] as num?)?.toDouble(),
    );
  }
}

/// One row of the wallet ledger.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.label,
    required this.amount,
    required this.amountLabel,
    required this.balanceAfter,
    required this.isCredit,
    this.type = '',
    this.description,
    this.orderNumber,
    this.at,
    this.originalAmountLabel,
    this.originalCurrency,
    this.fxRate,
  });

  /// For a wallet movement converted from another currency (an order priced
  /// in another market): the amount in that currency and the rate used.
  /// Null when nothing was converted.
  final String? originalAmountLabel;
  final String? originalCurrency;
  final double? fxRate;

  final int id;

  /// `top_up`, `order_payment`, `order_refund`, `adjustment`, `referral` —
  /// the stable code (the [label] is translated by the server).
  final String type;
  final String label;
  final double amount;
  final String amountLabel;
  final double balanceAfter;
  final bool isCredit;
  final String? description;
  final String? orderNumber;
  final DateTime? at;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as int? ?? 0,
      type: json['type'] as String? ?? '',
      label: json['label'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      amountLabel: json['amount_label'] as String? ?? '',
      balanceAfter: (json['balance_after'] as num?)?.toDouble() ?? 0,
      isCredit: json['is_credit'] as bool? ?? false,
      description: json['description'] as String?,
      orderNumber: json['order_number'] as String?,
      at: DateTime.tryParse(json['at'] as String? ?? ''),
      originalAmountLabel:
          (json['original_amount_label'] as String?)?.trim().isEmpty ?? true
              ? null
              : json['original_amount_label'] as String,
      originalCurrency: json['original_currency'] as String?,
      fxRate: (json['fx_rate'] as num?)?.toDouble(),
    );
  }
}

class WalletSnapshot {
  const WalletSnapshot({
    required this.balance,
    required this.transactions,
    this.currencyCode,
    this.currencyFormat,
    this.topUp = WalletTopUpLimits.fallback,
  });

  final double balance;
  final List<WalletTransaction> transactions;

  /// The wallet's own currency (the customer's home market) and how to print
  /// it — not the market they happen to be browsing.
  final String? currencyCode;
  final CurrencyFormat? currencyFormat;
  final WalletTopUpLimits topUp;

  factory WalletSnapshot.fromJson(Map<String, dynamic> json) {
    final code = json['currency'] as String?;
    return WalletSnapshot(
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      transactions: (json['transactions'] as List? ?? const [])
          .whereType<Map>()
          .map((t) => WalletTransaction.fromJson(Map<String, dynamic>.from(t)))
          .toList(growable: false),
      currencyCode: code,
      currencyFormat: code == null
          ? null
          : CurrencyFormat.resolve(code, json: json['currency_format']),
      topUp: WalletTopUpLimits.fromJson(json['top_up']),
    );
  }
}

/// Top-up bounds and quick-pick amounts for the wallet's market
/// (`top_up` on `GET /api/wallet`).
class WalletTopUpLimits {
  const WalletTopUpLimits({
    required this.min,
    required this.max,
    required this.presets,
  });

  /// What the server allowed before limits were per market.
  static const fallback =
      WalletTopUpLimits(min: 1, max: 10000, presets: [10, 25, 50, 100]);

  final double min;
  final double max;
  final List<double> presets;

  factory WalletTopUpLimits.fromJson(Object? json) {
    if (json is! Map) return fallback;
    double? number(Object? value) => value is num ? value.toDouble() : null;
    final min = number(json['min']) ?? fallback.min;
    final max = number(json['max']) ?? fallback.max;
    final presets = (json['presets'] as List? ?? const [])
        .map(number)
        .whereType<double>()
        .where((amount) => amount >= min && amount <= max)
        .toList(growable: false);
    return WalletTopUpLimits(
      min: min,
      max: max < min ? min : max,
      presets: presets,
    );
  }
}

/// A pass the customer shows at a store's till to be recognised and, if they
/// want, pay from their wallet (docs/POS_PLAN.md §6.4). Works once.
class PosPass {
  const PosPass({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;

  /// "ABCD EFGH": easier to read out at the counter.
  String get spaced =>
      code.length == 8 ? '${code.substring(0, 4)} ${code.substring(4)}' : code;
}
