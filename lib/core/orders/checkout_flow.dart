import 'package:get/get.dart';

import '../i18n/l10n.dart';
import '../network/api_exception.dart';
import '../payments/models/payment_models.dart';
import '../payments/payment_repository.dart';
import '../payments/payment_service.dart';
import '../payments/platform_pay.dart';
import '../payments/widgets/payment_method_picker.dart';
import '../payments/widgets/payment_processing_sheet.dart';
import 'address_repository.dart';
import 'models/order_models.dart';
import 'order_repository.dart';
import 'prescription_cover.dart';

/// Outcome of a checkout attempt.
class CheckoutOutcome {
  const CheckoutOutcome({
    required this.success,
    this.order,
    this.message,
    this.promoError,
    this.repriceNeeded = false,
  });

  final bool success;
  final CustomerOrder? order;
  final String? message;

  /// The server refused the promo code at placement (it ran out, expired, or
  /// no longer fits the order) — drop it and show this next to the field.
  final String? promoError;

  /// An offer changed between the quote and placement: re-quote so the
  /// customer sees the new total before trying again.
  final bool repriceNeeded;

  const CheckoutOutcome.failed(
    String reason, {
    this.promoError,
    this.repriceNeeded = false,
  })  : success = false,
        order = null,
        message = reason;
}

/// The API value for a picked payment method.
String paymentMethodValue(SelectedPaymentMethod method) => switch (method) {
      WalletPayment() => 'wallet',
      CashPayment() => 'cash',
      // Gateway payments are created unpaid and settled in the next step;
      // a device wallet (Apple Pay / Google Pay) says so.
      GatewayPayment(:final platformPay) =>
        platformPay?.orderPaymentMethod ?? 'card',
    };

/// Result of asking the server to price a basket.
class QuoteAttempt {
  const QuoteAttempt({
    this.quote,
    this.error,
    this.promoError,
    this.itemsRejected = false,
    this.slotRejected = false,
  });

  final OrderQuote? quote;

  /// The quote itself failed (offline, server error, empty basket…).
  final String? error;

  /// Only the promo code was refused; pricing without it will work.
  final String? promoError;

  /// A 422 on `items` — the store is closed or paused, or a line can't be
  /// sold. Checkout re-reads the store's status to say which.
  final bool itemsRejected;

  /// A 422 on `scheduled_for`: the picked slot isn't offered any more.
  final bool slotRejected;
}

/// Shared checkout logic for both the grocery cart and the food order.
///
/// Placing and paying are two distinct steps on purpose: the order is created
/// first so it exists even if payment then fails, which lets the customer retry
/// payment instead of rebuilding their basket. Cash and wallet settle during
/// placement; gateways settle afterwards against the created order.
class CheckoutFlow {
  CheckoutFlow({
    OrderRepository? orders,
    PaymentRepository? payments,
    PaymentService? paymentService,
    AddressRepository? addresses,
  })  : _orders = orders ?? Get.find<OrderRepository>(),
        _payments = payments ?? Get.find<PaymentRepository>(),
        _paymentService = paymentService ?? Get.find<PaymentService>(),
        _addresses = addresses ?? Get.find<AddressRepository>();

  final OrderRepository _orders;
  final PaymentRepository _payments;
  final PaymentService _paymentService;
  final AddressRepository _addresses;

  /// Why the last loadMethods() failed, if it did.
  String? lastLoadError;

  Future<PaymentMethodsResponse?> loadMethods() async {
    try {
      lastLoadError = null;
      return await _payments.fetchMethods();
    } on ApiException catch (e) {
      lastLoadError = e.statusCode == 401
          ? l10n.checkoutErrorSessionExpired
          : l10n.checkoutErrorLoadMethods(e.message);
      return null;
    } catch (e) {
      lastLoadError = l10n.checkoutErrorLoadMethodsNetwork(_readable(e));
      return null;
    }
  }

  /// The device wallet (Apple Pay / Google Pay) the enabled Stripe gateway
  /// can take here, or null. Never throws.
  Future<PlatformPayKind?> platformPayFor(
      List<PaymentGatewayOption> gateways) async {
    final stripeGateway =
        gateways.firstWhereOrNull((g) => g.gateway == PaymentGateway.stripe);
    if (stripeGateway == null) return null;
    return PlatformPay.availableFor(stripeGateway);
  }

  /// Throws on a failed request so checkout can show Retry instead of
  /// pretending the customer has no address.
  Future<SavedAddress?> defaultAddress() =>
      _addresses.defaultAddress(throwOnError: true);

  /// Asks the server what this basket will cost. Never throws — the outcome
  /// says whether it priced, failed outright, or only rejected the promo code.
  Future<QuoteAttempt> quote({
    required List<OrderLineInput> items,
    int? addressId,
    double tip = 0,
    String? promoCode,
    SelectedPaymentMethod? method,
    String? scheduledFor,
    bool pickup = false,
  }) async {
    try {
      final quote = await _orders.quote(
        items: items,
        pickup: pickup,
        addressId: addressId,
        tip: tip,
        promoCode: promoCode,
        paymentMethod: method == null ? null : paymentMethodValue(method),
        scheduledFor: scheduledFor,
      );
      return QuoteAttempt(quote: quote);
    } on ApiException catch (e) {
      final promoErrors = e.fieldErrors?['promo_code'];
      if (promoCode != null && promoCode.isNotEmpty && e.statusCode == 422) {
        // A 422 with a promo error is a verdict on the code, not a broken
        // checkout — the caller drops the code and prices again.
        if (promoErrors != null || (e.fieldErrors?.isEmpty ?? true)) {
          return QuoteAttempt(
            promoError: promoErrors?.firstOrNull ?? e.message,
          );
        }
      }
      return QuoteAttempt(
        error: e.statusCode == 401
            ? l10n.checkoutErrorSessionExpired
            : (e.fieldErrors?['scheduled_for']?.firstOrNull ?? e.message),
        slotRejected: e.statusCode == 422 &&
            (e.fieldErrors?.containsKey('scheduled_for') ?? false),
        itemsRejected: e.statusCode == 422 &&
            (e.fieldErrors?.containsKey('items') ?? false),
      );
    } catch (e) {
      return QuoteAttempt(error: l10n.checkoutQuoteNetworkError);
    }
  }

  Future<CheckoutOutcome> submit({
    required List<OrderLineInput> items,
    required SelectedPaymentMethod method,
    required int? addressId,
    double tip = 0,
    String? promoCode,
    String? deliveryNotes,
    List<String> deliveryInstructions = const [],
    String? receiverName,
    String? receiverPhone,
    int? prescriptionId,
    PrescriptionCover? prescription,
    double? expectedDiscount,
    String? scheduledFor,
    bool pickup = false,
  }) async {
    if (items.isEmpty) {
      return CheckoutOutcome.failed(l10n.checkoutErrorEmptyCart);
    }

    if (addressId == null && !pickup) {
      return CheckoutOutcome.failed(l10n.checkoutErrorNoAddress);
    }

    final paymentMethod = paymentMethodValue(method);

    final CustomerOrder order;
    try {
      order = await _orders.place(
        items: items,
        pickup: pickup,
        addressId: addressId,
        paymentMethod: paymentMethod,
        tip: tip,
        promoCode: promoCode,
        deliveryNotes: deliveryNotes,
        deliveryInstructions: deliveryInstructions,
        receiverName: receiverName,
        receiverPhone: receiverPhone,
        prescriptionId: prescriptionId,
        prescription: prescription,
        expectedDiscount: expectedDiscount,
        scheduledFor: scheduledFor,
      );
    } on ApiException catch (e) {
      // A promotion verdict, not a broken checkout: the server refused to
      // place the order at a different discount than the customer saw.
      final promoError = e.fieldErrors?['promo_code']?.firstOrNull;
      final offerError = e.fieldErrors?['promotion']?.firstOrNull;
      if (e.statusCode == 422 && (promoError != null || offerError != null)) {
        return CheckoutOutcome.failed(
          promoError ?? offerError!,
          promoError: promoError,
          repriceNeeded: true,
        );
      }
      return CheckoutOutcome.failed(_readable(e));
    } catch (e) {
      return CheckoutOutcome.failed(_readable(e));
    }

    // Cash and wallet need nothing further — the server already settled them.
    if (method is! GatewayPayment) {
      return CheckoutOutcome(success: true, order: order);
    }

    // A payment still processing at the provider is not a failure: wait on
    // it ("check again") instead of inviting a second charge.
    final result = await settleOrWaitForPayment(
      await _paymentService.payForOrder(
        orderId: order.id,
        option: method.option,
        platformPay: method.platformPay,
      ),
    );

    if (result.succeeded) {
      final refreshed = await _orders.fetchOrder(order.id);
      return CheckoutOutcome(success: true, order: refreshed ?? order);
    }

    // The order exists but is unpaid — say so rather than implying it vanished.
    return CheckoutOutcome(
      success: false,
      order: order,
      message: switch (result.status) {
        PaymentResultStatus.cancelled =>
          l10n.checkoutPaymentCancelledUnpaid(order.number),
        PaymentResultStatus.pending ||
        PaymentResultStatus.processing =>
          l10n.checkoutPaymentProcessing(order.number),
        _ => l10n.checkoutPaymentFailedUnpaid(
            result.message ?? l10n.paymentFailed,
            order.number,
          ),
      },
    );
  }

  String _readable(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
