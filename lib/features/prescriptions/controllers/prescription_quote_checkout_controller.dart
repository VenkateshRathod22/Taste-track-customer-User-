import 'dart:async';

import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/address_repository.dart';
import '../../../core/orders/checkout_flow.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/orders/prescription_cover.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../../core/routes/app_routes.dart';
import '../data/prescription_repository.dart';
import '../models/prescription.dart';
import '../models/prescription_quote.dart';

/// Accepting a pharmacy quote is a normal checkout of its orderable lines
/// (docs/PRESCRIPTIONS.md): the server prices them like any cart (delivery
/// fee, service fee, currency of the pharmacy's market), every payment
/// method works, and `prescription_quote_id` ties the order to the quote —
/// the pharmacist already verified these lines, so the order needs no second
/// prescription check.
class PrescriptionQuoteCheckoutController extends GetxController {
  PrescriptionQuoteCheckoutController({
    PrescriptionRepository? repository,
    CheckoutFlow? flow,
  })  : _repository = repository ?? Get.find<PrescriptionRepository>(),
        _flowOverride = flow;

  final PrescriptionRepository _repository;
  final CheckoutFlow? _flowOverride;
  late final CheckoutFlow _flow = _flowOverride ?? CheckoutFlow();

  final prescriptionId = int.tryParse(Get.parameters['id'] ?? '') ?? 0;

  final prescription = Rxn<Prescription>();
  final address = Rxn<SavedAddress>();
  final gateways = <PaymentGatewayOption>[].obs;
  final walletBalance = RxnDouble();

  /// The wallet's own currency, which can differ from the pharmacy's.
  final walletCurrency = Rxn<CurrencyFormat>();
  final walletCrossCurrency = true.obs;
  final cashAvailable = true.obs;

  /// Apple Pay / Google Pay through the Stripe gateway, when this device and
  /// build can (PlatformPay); null hides the option.
  final platformPay = Rxn<PlatformPayKind>();
  final selectedMethod = Rxn<SelectedPaymentMethod>();
  final quote = Rxn<OrderQuote>();

  final isPreparing = true.obs;
  final isQuoting = false.obs;
  final isPlacing = false.obs;
  final loadError = ''.obs;
  final quoteError = ''.obs;
  final placeError = ''.obs;

  int _quoteSeq = 0;

  PrescriptionQuote? get rxQuote => prescription.value?.quote;

  /// The quote's orderable lines, as checkout lines.
  List<OrderLineInput> get lines => linesForQuote(rxQuote);

  @override
  void onInit() {
    super.onInit();
    prepare();
  }

  Future<void> prepare() async {
    isPreparing.value = true;
    loadError.value = '';
    try {
      final loaded = await _repository.show(prescriptionId);
      prescription.value = loaded;
      if (!(loaded.quote?.isOpen ?? false)) {
        loadError.value = l10n.rxQuoteNotOpen;
        return;
      }

      final methodsFuture = _flow.loadMethods();
      address.value = await _flow.defaultAddress();
      final methods = await methodsFuture;
      if (methods != null) {
        gateways.assignAll(methods.gateways);
        walletBalance.value = methods.walletBalance;
        walletCurrency.value = methods.walletCurrency;
        walletCrossCurrency.value = methods.crossCurrencyEnabled;
        cashAvailable.value = methods.cashOnDelivery;
        // Probed in the background: the picker gains the option when ready.
        _flow.platformPayFor(methods.gateways).then((kind) {
          if (!isClosed) platformPay.value = kind;
        });
      }
      selectedMethod.value ??= cashAvailable.value
          ? const CashPayment()
          : (gateways.isEmpty ? null : GatewayPayment(gateways.first));
    } on ApiException catch (e) {
      loadError.value = e.message;
    } catch (_) {
      loadError.value = l10n.rxStatusLoadError;
    } finally {
      isPreparing.value = false;
    }
    if (loadError.value.isEmpty) await refreshQuote();
  }

  Future<void> refreshAddress() async {
    try {
      address.value = await _flow.defaultAddress();
    } catch (_) {}
    await refreshQuote();
  }

  void selectMethod(SelectedPaymentMethod method) {
    selectedMethod.value = method;
    unawaited(refreshQuote());
  }

  Future<void> refreshQuote() async {
    if (lines.isEmpty) return;
    final seq = ++_quoteSeq;
    isQuoting.value = true;
    quoteError.value = '';
    final attempt = await _flow.quote(
      items: lines,
      addressId: address.value?.id,
      method: selectedMethod.value,
    );
    if (seq != _quoteSeq || isClosed) return;
    quote.value = attempt.quote;
    quoteError.value = attempt.quote == null
        ? (attempt.error ?? l10n.checkoutQuoteNetworkError)
        : '';
    isQuoting.value = false;
  }

  bool get canPlace =>
      !isPreparing.value &&
      !isQuoting.value &&
      !isPlacing.value &&
      quote.value != null &&
      address.value != null &&
      selectedMethod.value != null &&
      (rxQuote?.isOpen ?? false);

  Future<void> placeOrder() async {
    final method = selectedMethod.value;
    final open = rxQuote;
    if (!canPlace || method == null || open == null) return;

    isPlacing.value = true;
    placeError.value = '';
    try {
      final outcome = await _flow.submit(
        items: lines,
        method: method,
        addressId: address.value?.id,
        prescription: PrescriptionCover(quoteId: open.id),
      );

      final order = outcome.order;
      if (order == null) {
        placeError.value = outcome.message ?? l10n.checkoutPlaceFailed;
        return;
      }

      if (!outcome.success) {
        // Placed but not paid: the order shows as unpaid (pay from there).
        // If it's never paid it is cancelled and this quote opens again.
        AppNav.offNamed(AppRoutes.orderTrackingWithId('${order.id}'));
        RapidToast.warning(
          outcome.message ?? l10n.checkoutPaymentCancelledUnpaid(order.number),
          title: l10n.checkoutOrderUnpaidTitle,
        );
        return;
      }

      AppNav.toOrderConfirmed(order.number,
          storeName: open.pharmacyName ?? order.storeName ?? '',
          orderId: order.id);
    } finally {
      isPlacing.value = false;
    }
  }
}

/// Checkout lines for a pharmacy quote: one per orderable product, with the
/// quoted quantity. Unavailable lines are left out.
List<OrderLineInput> linesForQuote(PrescriptionQuote? quote) {
  if (quote == null) return const [];
  final quantities = <int, int>{};
  for (final item in quote.orderableItems) {
    final productId = item.productId;
    if (productId == null) continue;
    quantities[productId] = (quantities[productId] ?? 0) + item.qty;
  }
  return [
    for (final entry in quantities.entries)
      OrderLineInput(productId: entry.key, qty: entry.value),
  ];
}
