import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;

import '../../app_config.dart';
import 'models/payment_models.dart';

/// Apple Pay / Google Pay, through the Stripe integration the app already
/// has (a Stripe PaymentIntent confirmed with the device wallet instead of a
/// typed card). The server side is the ordinary Stripe payment — orders are
/// placed with `payment_method` `apple_pay` / `google_pay` and paid with the
/// `stripe` gateway, then verified server-side like every other payment.
///
/// Offered only when every piece is there; otherwise the option is simply
/// not shown:
///  - the operator has Stripe enabled (with its publishable key);
///  - the device can pay that way (`isPlatformPaySupported`);
///  - iOS: the build has an Apple Pay merchant id
///    (`--dart-define=APPLE_PAY_MERCHANT_ID=merchant.com.example`) and the
///    Apple Pay capability on the Runner target;
///  - Android: Google Pay is enabled in the manifest
///    (`com.google.android.gms.wallet.api.enabled`).
enum PlatformPayKind {
  applePay,
  googlePay;

  /// The order's `payment_method` (backend `OrderPaymentMethod`).
  String get orderPaymentMethod => switch (this) {
        PlatformPayKind.applePay => 'apple_pay',
        PlatformPayKind.googlePay => 'google_pay',
      };
}

abstract final class PlatformPay {
  /// The Apple Pay merchant id (lib/app_config.dart); empty hides Apple Pay.
  static const appleMerchantId = AppConfig.applePayMerchantId;

  static final Map<String, PlatformPayKind?> _cache = {};

  /// Which device wallet can pay through [gateway] here, or null. Never
  /// throws; the answer is cached per publishable key for the session.
  static Future<PlatformPayKind?> availableFor(
      PaymentGatewayOption gateway) async {
    if (kIsWeb || gateway.gateway != PaymentGateway.stripe) return null;
    final key = gateway.publicKey;
    if (key == null || key.isEmpty) return null;

    final PlatformPayKind kind;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        if (appleMerchantId.isEmpty) return null;
        kind = PlatformPayKind.applePay;
      case TargetPlatform.android:
        kind = PlatformPayKind.googlePay;
      default:
        return null;
    }

    final cacheKey = '$key|${gateway.mode}';
    if (_cache.containsKey(cacheKey)) return _cache[cacheKey];

    PlatformPayKind? result;
    try {
      await configure(key);
      final supported = await stripe.Stripe.instance
          .isPlatformPaySupported(
            googlePay:
                stripe.IsGooglePaySupportedParams(testEnv: gateway.isTestMode),
          )
          .timeout(const Duration(seconds: 5));
      result = supported ? kind : null;
    } catch (error) {
      debugPrint('platform pay unavailable: $error');
      result = null;
    }
    _cache[cacheKey] = result;
    return result;
  }

  /// Points the Stripe SDK at [publishableKey] (and the Apple merchant id).
  static Future<void> configure(String publishableKey) async {
    stripe.Stripe.publishableKey = publishableKey;
    if (appleMerchantId.isNotEmpty) {
      stripe.Stripe.merchantIdentifier = appleMerchantId;
    }
    await stripe.Stripe.instance.applySettings();
  }

  /// The amount as the wallet sheet wants it: a plain decimal string in
  /// the currency's precision.
  @visibleForTesting
  static String amountString(double amount, int decimals) =>
      amount.toStringAsFixed(decimals);

  /// Confirms [clientSecret]'s PaymentIntent with the device wallet.
  static Future<void> confirm({
    required PlatformPayKind kind,
    required String clientSecret,
    required double amount,
    required int decimals,
    required String currency,
    required String countryCode,
    required String merchantName,
    required bool testEnv,
  }) async {
    final params = switch (kind) {
      PlatformPayKind.applePay => stripe.PlatformPayConfirmParams.applePay(
          applePay: stripe.ApplePayParams(
            merchantCountryCode: countryCode,
            currencyCode: currency,
            cartItems: [
              stripe.ApplePayCartSummaryItem.immediate(
                label: merchantName,
                amount: amountString(amount, decimals),
              ),
            ],
          ),
        ),
      PlatformPayKind.googlePay => stripe.PlatformPayConfirmParams.googlePay(
          googlePay: stripe.GooglePayParams(
            testEnv: testEnv,
            merchantName: merchantName,
            merchantCountryCode: countryCode,
            currencyCode: currency,
          ),
        ),
    };
    await stripe.Stripe.instance.confirmPlatformPayPaymentIntent(
      clientSecret: clientSecret,
      confirmParams: params,
    );
  }
}
