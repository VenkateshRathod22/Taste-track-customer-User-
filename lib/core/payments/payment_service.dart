import 'dart:async';

import 'package:flutter_stripe/flutter_stripe.dart' as stripe;
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../config/app_bootstrap.dart';
import '../config/app_config_controller.dart';
import '../i18n/l10n.dart';
import '../money/money.dart';
import '../network/api_exception.dart';
import 'gateway_webview_screen.dart';
import 'models/payment_models.dart';
import 'payment_repository.dart';
import 'platform_pay.dart';

/// Runs a payment end to end: ask the server to start it, collect the customer's
/// details through the right gateway UI, then ask the server what actually
/// happened.
///
/// The gateway UI is only a collection mechanism. Nothing here treats an SDK
/// callback as proof of payment — every path finishes at [PaymentRepository.verify],
/// which re-checks with the provider server-side.
class PaymentService extends GetxService {
  PaymentService({PaymentRepository? repository})
      : _repo = repository ?? Get.find<PaymentRepository>();

  final PaymentRepository _repo;

  /// Pay for an existing order. With [platformPay] a Stripe payment is
  /// confirmed with Apple Pay / Google Pay instead of the card sheet.
  Future<PaymentResult> payForOrder({
    required int orderId,
    required PaymentGatewayOption option,
    PlatformPayKind? platformPay,
  }) async {
    return _start(
        () => _repo.initiateOrderPayment(
              orderId: orderId,
              gateway: option.gateway,
            ),
        option,
        platformPay: platformPay);
  }

  /// Pay a parcel booked by card; it's dispatched once the server confirms.
  Future<PaymentResult> payForParcel({
    required int parcelId,
    required PaymentGatewayOption option,
  }) async {
    return _start(
        () => _repo.initiateParcelPayment(
              parcelId: parcelId,
              gateway: option.gateway,
            ),
        option);
  }

  /// Pay a doctor consultation fee.
  Future<PaymentResult> payForConsultation({
    required int consultationId,
    required PaymentGatewayOption option,
  }) async {
    return _start(
        () => _repo.initiateConsultationPayment(
              consultationId: consultationId,
              gateway: option.gateway,
            ),
        option);
  }

  /// Top up the wallet.
  Future<PaymentResult> topUp({
    required double amount,
    required PaymentGatewayOption option,
  }) async {
    return _start(
        () => _repo.initiateTopUp(
              amount: amount,
              gateway: option.gateway,
            ),
        option);
  }

  /// Starts a payment and runs it. A 409 `payment_in_progress` (an earlier
  /// attempt for the same order/parcel is still settling at the provider) is
  /// not an error: it comes back as "processing" with that attempt's
  /// reference, so [settleOrWaitForPayment] can show the "check again" sheet
  /// instead of inviting a second charge.
  Future<PaymentResult> _start(
    Future<PaymentInitiation> Function() initiate,
    PaymentGatewayOption option, {
    PlatformPayKind? platformPay,
  }) async {
    final PaymentInitiation initiation;
    try {
      initiation = await initiate();
    } on ApiException catch (e) {
      return inFlightResult(e) ?? PaymentResult.failure(_readableError(e));
    } catch (e) {
      return PaymentResult.failure(_readableError(e));
    }
    return _run(initiation, option, platformPay: platformPay);
  }

  /// The in-flight payment a 409 `payment_in_progress` points at, or null
  /// for any other error.
  static PaymentResult? inFlightResult(ApiException error) {
    if (error.statusCode != 409 || error.code != 'payment_in_progress') {
      return null;
    }
    final reference = error.data['reference']?.toString();
    if (reference == null || reference.isEmpty) return null;
    return PaymentResult(
      status: error.data['status'] == 'pending'
          ? PaymentResultStatus.pending
          : PaymentResultStatus.processing,
      reference: reference,
      message: error.message,
    );
  }

  Future<PaymentResult> _run(
    PaymentInitiation initiation,
    PaymentGatewayOption option, {
    PlatformPayKind? platformPay,
  }) async {
    final collected = switch (initiation.gateway) {
      PaymentGateway.stripe when platformPay != null =>
        await _collectPlatformPay(initiation, option, platformPay),
      PaymentGateway.stripe => await _collectStripe(initiation),
      PaymentGateway.razorpay => await _collectRazorpay(initiation, option),
      _ => await _collectViaWebView(initiation, option),
    };

    if (collected == _Collection.cancelled) {
      return PaymentResult.cancelledByUser();
    }

    // The hosted page was closed before it came back to us: the customer may
    // still have paid (some gateways never redirect). Ask once; only a
    // payment the provider actually has counts, anything else is a cancel.
    if (collected == _Collection.closed) {
      try {
        final result = await _repo.verify(initiation.reference);
        if (result.succeeded ||
            result.status == PaymentResultStatus.processing) {
          return result;
        }
      } catch (_) {}
      return PaymentResult.cancelledByUser();
    }

    if (collected == _Collection.failed) {
      return PaymentResult.failure(
        l10n.paymentNotCompleted,
        reference: initiation.reference,
      );
    }

    // Authoritative answer comes from our server, not the SDK.
    try {
      return await _repo.verify(initiation.reference);
    } catch (e) {
      return PaymentResult.failure(_readableError(e),
          reference: initiation.reference);
    }
  }

  /// Stripe's native payment sheet (official flutter_stripe).
  Future<_Collection> _collectStripe(PaymentInitiation initiation) async {
    final clientSecret = initiation.clientSecret;
    final publishableKey = initiation.publishableKey;

    if (clientSecret == null || publishableKey == null) {
      return _Collection.failed;
    }

    try {
      // Publishable key comes from the server per-payment so rotating keys in
      // the admin panel takes effect without shipping a new build.
      stripe.Stripe.publishableKey = publishableKey;
      await stripe.Stripe.instance.applySettings();

      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: _merchantName,
        ),
      );
      await stripe.Stripe.instance.presentPaymentSheet();

      return _Collection.completed;
    } on stripe.StripeException catch (e) {
      return e.error.code == stripe.FailureCode.Canceled
          ? _Collection.cancelled
          : _Collection.failed;
    } catch (_) {
      return _Collection.failed;
    }
  }

  /// Apple Pay / Google Pay on the same Stripe PaymentIntent.
  Future<_Collection> _collectPlatformPay(
    PaymentInitiation initiation,
    PaymentGatewayOption option,
    PlatformPayKind kind,
  ) async {
    final clientSecret = initiation.clientSecret;
    final publishableKey = initiation.publishableKey ?? option.publicKey;
    if (clientSecret == null || publishableKey == null) {
      return _Collection.failed;
    }
    try {
      await PlatformPay.configure(publishableKey);
      await PlatformPay.confirm(
        kind: kind,
        clientSecret: clientSecret,
        amount: initiation.amount,
        decimals: CurrencyFormat.resolve(initiation.currency).decimals,
        currency: initiation.currency.toUpperCase(),
        countryCode: _countryCode,
        merchantName: _merchantName,
        testEnv: option.isTestMode,
      );
      return _Collection.completed;
    } on stripe.StripeException catch (e) {
      return e.error.code == stripe.FailureCode.Canceled
          ? _Collection.cancelled
          : _Collection.failed;
    } catch (_) {
      return _Collection.failed;
    }
  }

  /// The market's country, where the wallet payment is processed.
  String get _countryCode => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().market.countryCode.toUpperCase()
      : MarketInfo.fallback.countryCode;

  /// Razorpay's native checkout (official razorpay_flutter).
  Future<_Collection> _collectRazorpay(
    PaymentInitiation initiation,
    PaymentGatewayOption option,
  ) async {
    final keyId = initiation.keyId ?? option.publicKey;
    final orderId = initiation.orderId;

    if (keyId == null || orderId == null) {
      return _Collection.failed;
    }

    final razorpay = Razorpay();
    final completer = Completer<_Collection>();

    void settle(_Collection outcome) {
      if (!completer.isCompleted) completer.complete(outcome);
    }

    razorpay
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (_) => settle(_Collection.completed))
      ..on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
        settle(r.code == Razorpay.PAYMENT_CANCELLED
            ? _Collection.cancelled
            : _Collection.failed);
      })
      ..on(
          Razorpay.EVENT_EXTERNAL_WALLET, (_) => settle(_Collection.completed));

    try {
      razorpay.open({
        'key': keyId,
        'order_id': orderId,
        // Minor units exactly as the server created the Razorpay order.
        'amount': initiation.minorAmount,
        'currency': initiation.currency,
        'name': _merchantName,
        'description': l10n.paymentOrderDescription,
      });

      return await completer.future;
    } catch (_) {
      return _Collection.failed;
    } finally {
      razorpay.clear();
    }
  }

  /// Hosted checkout for gateways without a native Flutter SDK.
  Future<_Collection> _collectViaWebView(
    PaymentInitiation initiation,
    PaymentGatewayOption option,
  ) async {
    final url = initiation.redirectUrl;

    if (url == null || url.isEmpty) {
      return _Collection.failed;
    }

    final completed = await Get.to<bool>(
      () => GatewayWebViewScreen(
        title: option.label,
        initialUrl: url,
        reference: initiation.reference,
      ),
      fullscreenDialog: true,
    );

    // The gateway's own cancel page is a cancel; closing the page (X / Back)
    // is checked with the server once before being treated as one.
    return switch (completed) {
      true => _Collection.completed,
      false => _Collection.closed,
      null => _Collection.closed,
    };
  }

  /// White-label name shown on the gateway's own sheet.
  String get _merchantName => Get.isRegistered<AppConfigController>()
      ? Get.find<AppConfigController>().branding.siteTitle
      : const AppBranding().siteTitle;

  String _readableError(Object error) {
    final message = error.toString();
    return message.replaceFirst('Exception: ', '');
  }
}

enum _Collection { completed, cancelled, closed, failed }
