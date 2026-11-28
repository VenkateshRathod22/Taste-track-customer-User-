import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/location/location_mismatch.dart';
import '../../../core/orders/delivery_instructions.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/orders/address_repository.dart';
import '../../../core/orders/checkout_flow.dart';
import '../../../core/orders/delivery_slots.dart';
import '../../../core/orders/order_repository.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/catalog/shop_repository.dart';
import '../../../core/orders/prescription_cover.dart';
import '../../patients/controllers/patient_controller.dart';
import '../../prescriptions/controllers/checkout_rx_selection.dart';
import '../../screens/data/coupon_memory.dart';
import '../../screens/data/screen_services.dart';
import '../../sellers/data/sellers.dart';
import 'cart_controller.dart';

/// Checkout for a single [ShopCart] — the shop whose id was passed as the
/// route argument by [AppNav.toCheckout].
///
/// Every number on this screen comes from POST /api/orders/quote. The quote is
/// fetched on load and again whenever something that can change the price
/// changes (tip, promo code, address, payment method), so what the customer
/// sees is what the server will charge.
class CheckoutController extends GetxController {
  final loading = false.obs;

  final gateways = <PaymentGatewayOption>[].obs;
  final walletBalance = 0.0.obs;

  /// The wallet's own currency (it can differ from the store's) and whether
  /// the operator lets it pay in other currencies.
  final walletCurrency = Rxn<CurrencyFormat>();
  final walletCrossCurrency = true.obs;
  final cashAvailable = true.obs;

  /// Apple Pay / Google Pay through the Stripe gateway, when this device and
  /// build can (PlatformPay); null hides the option.
  final platformPay = Rxn<PlatformPayKind>();

  /// "Note for the rider" (gate code, landmark…) — sent as `delivery_notes`.
  final deliveryNotes = TextEditingController();

  /// Ordering for someone else: their name and phone go to the rider
  /// (`receiver_name` / `receiver_phone`).
  final forSomeoneElse = false.obs;
  final receiverName = TextEditingController();
  final receiverPhone = TextEditingController();

  /// The phone is somewhere else than the delivery address (a warning chip,
  /// never a block — LocationMismatch).
  final farFromAddress = false.obs;

  void dismissFarFromAddress() {
    LocationMismatch.dismiss();
    farFromAddress.value = false;
  }

  Future<void> _checkFar(SavedAddress? a) async {
    farFromAddress.value = await LocationMismatch.isFarFrom(a?.lat, a?.lng);
  }

  /// Doorstep tiles ticked at checkout — sent as `delivery_instructions`.
  final instructions = <DeliveryInstructionCode>{}.obs;

  void toggleInstruction(DeliveryInstructionCode code) {
    if (!instructions.remove(code)) instructions.add(code);
  }

  /// Matches the server's `delivery_notes` limit.
  static const maxDeliveryNotes = 500;
  final selectedMethod = Rxn<SelectedPaymentMethod>();
  final address = Rxn<SavedAddress>();

  /// Collect at the store instead of delivery (docs/POS_PLAN.md §8). Only
  /// offered when the store's quote says it does pickup.
  final pickup = false.obs;

  void setPickup(bool value) {
    if (pickup.value == value) return;
    pickup.value = value;
    _fetchQuote();
  }

  /// The store offers collection (from the last quote).
  bool get pickupAvailable => quote.value?.pickup?.available ?? false;
  final isPreparing = true.obs;

  /// Payment-method loading problem, or why the last Place order failed.
  final error = ''.obs;

  /// The saved addresses couldn't be loaded — distinct from "no address".
  final addressError = ''.obs;

  /// Latest server quote, and its in-flight / failure state.
  final quote = Rxn<OrderQuote>();
  final isQuoting = false.obs;
  final quoteError = ''.obs;

  /// The basket's store as last seen (open / closed / paused). Read from
  /// the store page the customer came from, refreshed on checkout load and
  /// whenever the quote refuses the items.
  final store = Rxn<StoreStatus>();

  /// Why the server refused the promo code the customer typed, if it did.
  final promoError = ''.obs;

  /// What covers the cart's prescription-only items: prescriptions the
  /// customer picks and/or photos added at checkout (docs/PRESCRIPTIONS.md).
  final rx = CheckoutRxSelection();

  late final CheckoutFlow _flow = CheckoutFlow();

  CartController get _cartController => Get.find<CartController>();
  SessionStore get _session => Get.find<SessionStore>();

  /// Read once: `Get.arguments` changes as soon as another route is pushed.
  late final String shopId;

  Timer? _quoteDebounce;
  int _quoteSeq = 0;

  /// The basket the last quote was asked for; when the cart changes under
  /// an open checkout (edited from the store or the basket screen) the
  /// total on screen must follow it, never lag behind what gets placed.
  String? _quotedLines;
  Worker? _cartWorker;

  /// The coupon memory (codes copied from a coupon_strip, spec P2.11).
  CouponMemory? get _coupons => ScreenServices.couponMemory;

  String get deliveryLabel =>
      address.value?.display ??
      _session.deliveryLabel ??
      l10n.checkoutSetDeliveryLocation;

  /// The cart may already be gone (e.g. deep-linked after it was checked
  /// out elsewhere) — screens should guard on this being null.
  ShopCart? get cart => _cartController.cartFor(shopId);

  String get shopName => cart?.shopName ?? '';

  String? get promoCode => cart?.appliedPromoCode.value;

  /// No rider to tip when the customer collects it.
  double get tip => pickup.value ? 0 : (cart?.tipAmount.value ?? 0);

  @override
  void onInit() {
    super.onInit();
    shopId = Get.arguments as String;
    store.value = StoreStatusRegistry.of(_storeSlug);
    ever<SavedAddress?>(address, _checkFar);
    _cartWorker = ever<List<ShopCart>>(_cartController.carts, (_) {
      if (_quotedLines != null && _linesKey(_lines) != _quotedLines) {
        _scheduleQuote();
      }
    });
    void prefill() {
      if (isClosed) return;
      prefillCopiedCoupon(
        cart: _cartController,
        shopId: shopId,
        coupons: _coupons,
      );
    }

    // The route's binding creates this controller while the page builds;
    // touching the cart then would rebuild its listeners mid-build. The
    // first quote waits on network calls, so the code is still in time.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => prefill());
    } else {
      prefill();
    }
    _prepare();
  }

  @override
  void onClose() {
    _quoteDebounce?.cancel();
    _cartWorker?.dispose();
    deliveryNotes.dispose();
    receiverName.dispose();
    receiverPhone.dispose();
    super.onClose();
  }

  /// Cash is offered only when the payment methods allow it AND the store's
  /// market does (the quote's `cash_on_delivery`; placement refuses it
  /// otherwise).
  bool get cashOffered =>
      cashAvailable.value && (quote.value?.cashOnDelivery ?? true);

  Future<void> retryPrepare() => _prepare();

  /// The store slug behind [shopId] (`food:<slug>` → `<slug>`).
  String? get _storeSlug {
    final i = shopId.indexOf(':');
    return i < 0 ? null : shopId.substring(i + 1);
  }

  /// Re-reads the store's open/paused status. Failures keep what we had.
  Future<void> _refreshStore() async {
    final slug = _storeSlug;
    if (slug == null || slug.isEmpty || !Get.isRegistered<ShopRepository>()) {
      return;
    }
    try {
      final seller = await Get.find<ShopRepository>().fetchShop(slug);
      if (seller != null && !isClosed) store.value = seller.status;
    } catch (_) {}
  }

  /// The store can't take this order right now, per its latest status and
  /// the quote. A successful quote always wins — the server decides.
  bool get storeUnavailable {
    if (quote.value != null || isQuoting.value) return false;
    final status = store.value;
    // Closed but schedulable is fine once there are slots to pick.
    return status != null && !status.canOrder && !mustSchedule;
  }

  /// Retry the quote after re-reading the store ("Check again").
  Future<void> recheckStore() async {
    await _refreshStore();
    retryQuote();
  }

  Future<void> _prepare() async {
    isPreparing.value = true;
    error.value = '';
    addressError.value = '';

    final methodsFuture = _flow.loadMethods();
    final storeFuture = _refreshStore();
    SavedAddress? loadedAddress;
    try {
      loadedAddress = await _flow.defaultAddress();
    } catch (_) {
      addressError.value = l10n.checkoutAddressLoadError;
    }
    final methods = await methodsFuture;
    await storeFuture;
    await _loadSlots();
    address.value = loadedAddress;

    if (methods == null) {
      // A failed request is not the same as an operator disabling everything —
      // say which it was, so this isn't mistaken for a config problem.
      error.value = _flow.lastLoadError ?? l10n.checkoutErrorLoadMethodsOffline;
    } else {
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

    // Default to cash where available — it always works and needs no setup.
    selectedMethod.value ??= cashAvailable.value
        ? const CashPayment()
        : (gateways.isEmpty ? null : GatewayPayment(gateways.first));

    // Loaded for the picker; nothing is chosen on the customer's behalf.
    if (hasRxItems) await rx.load();

    isPreparing.value = false;
    await _fetchQuote();
  }

  // ---------------------------------------------------------------------------
  // Things that change the price — each one re-asks the server.
  // ---------------------------------------------------------------------------

  void setTip(double amount) {
    _cartController.setTip(shopId, amount);
    _scheduleQuote();
  }

  // ── Delivery time (UI_UX_IMPROVEMENTS §4.8 "Now / Schedule") ───────────

  /// Slots the store offers for a scheduled order (empty = it doesn't).
  final slotDays = <DeliveryDay>[].obs;

  /// The picked slot; null = as soon as possible.
  final scheduledSlot = Rxn<DeliverySlot>();

  /// Closed now but taking scheduled orders: only a slot works.
  bool get mustSchedule {
    final status = store.value;
    return status != null &&
        !status.canOrder &&
        status.canSchedule &&
        slotDays.isNotEmpty;
  }

  Future<void> _loadSlots() async {
    final slug = _storeSlug;
    if (slug == null || slug.isEmpty || !Get.isRegistered<OrderRepository>()) {
      return;
    }
    try {
      final days = await Get.find<OrderRepository>().deliverySlots(slug);
      if (isClosed) return;
      slotDays.assignAll(days);
      // A picked slot that's gone is dropped; a closed store starts on the first one.
      final picked = scheduledSlot.value;
      if (picked != null &&
          !days.any((d) => d.slots.any((s) => s.start == picked.start))) {
        scheduledSlot.value = null;
      }
      if (mustSchedule && scheduledSlot.value == null) {
        scheduledSlot.value = days.first.slots.first;
      }
    } catch (_) {
      // No slots → as soon as possible only.
    }
  }

  void chooseAsap() {
    if (mustSchedule || scheduledSlot.value == null) return;
    scheduledSlot.value = null;
    _scheduleQuote(immediate: true);
  }

  void chooseSlot(DeliverySlot slot) {
    scheduledSlot.value = slot;
    _scheduleQuote(immediate: true);
  }

  /// The customer closed the "Save X with CODE" banner for this checkout.
  final upsellDismissed = false.obs;

  /// The customer closed the docked tip panel (any tip stays applied).
  final tipPanelHidden = false.obs;

  void applyPromo(String code) {
    promoError.value = '';
    _cartController.applyPromo(shopId, code);
    _scheduleQuote(immediate: true);
  }

  void removePromo() {
    promoError.value = '';
    // Removing a copied code means "not for this basket".
    final code = promoCode;
    if (code != null) _coupons?.markDeclined(shopId, code);
    _cartController.removePromo(shopId);
    _scheduleQuote(immediate: true);
  }

  void selectMethod(SelectedPaymentMethod method) {
    selectedMethod.value = method;
    _scheduleQuote();
  }

  /// Re-reads the address the order will be sent to — called after the
  /// address picker (and any add-address flow it opened) finishes.
  Future<void> refreshAddress() async {
    try {
      address.value = await _flow.defaultAddress();
      addressError.value = '';
    } catch (_) {
      addressError.value = l10n.checkoutAddressLoadError;
    }
    await _fetchQuote();
  }

  /// The picker may have pushed the location-setup screen on top of checkout;
  /// refresh again once checkout is the visible route, so an address added
  /// there is the one the order goes to.
  Future<void> refreshAddressWhenVisible() async {
    await refreshAddress();
    if (Get.currentRoute == AppRoutes.checkout) return;

    const step = Duration(milliseconds: 500);
    const limit = Duration(minutes: 15);
    var waited = Duration.zero;
    while (!isClosed && waited < limit) {
      await Future<void>.delayed(step);
      waited += step;
      if (Get.currentRoute == AppRoutes.checkout) {
        if (!isClosed) await refreshAddress();
        return;
      }
    }
  }

  void retryQuote() => _scheduleQuote(immediate: true);

  void _scheduleQuote({bool immediate = false}) {
    _quoteDebounce?.cancel();
    if (immediate) {
      _fetchQuote();
      return;
    }
    // Tapping through tip chips shouldn't fire one request per tap.
    isQuoting.value = true;
    _quoteDebounce = Timer(const Duration(milliseconds: 350), _fetchQuote);
  }

  Future<void> _fetchQuote() async {
    final lines = _lines;
    if (lines.isEmpty) {
      quote.value = null;
      isQuoting.value = false;
      return;
    }

    final seq = ++_quoteSeq;
    _quotedLines = _linesKey(lines);
    isQuoting.value = true;
    quoteError.value = '';

    var attempt = await _flow.quote(
      items: lines,
      pickup: pickup.value,
      addressId: address.value?.id,
      tip: tip,
      promoCode: promoCode,
      method: selectedMethod.value,
      scheduledFor: scheduledSlot.value?.start,
    );
    if (seq != _quoteSeq || isClosed) return;

    if (attempt.promoError != null) {
      // Drop the refused code so the order can still be placed, keep the
      // server's reason next to the promo field, and price without it.
      promoError.value = attempt.promoError!;
      final refused = promoCode;
      if (refused != null) _coupons?.markDeclined(shopId, refused);
      _cartController.removePromo(shopId);
      attempt = await _flow.quote(
        items: lines,
        pickup: pickup.value,
        addressId: address.value?.id,
        tip: tip,
        method: selectedMethod.value,
        scheduledFor: scheduledSlot.value?.start,
      );
      if (seq != _quoteSeq || isClosed) return;
    }

    final priced = attempt.quote;
    if (priced == null) {
      // A refused basket is usually a closed or paused store — re-read it so
      // the screen can say so (and when it opens) instead of a bare error.
      if (attempt.itemsRejected) {
        await _refreshStore();
        if (seq != _quoteSeq || isClosed) return;
      }
      // The slot was taken off (time passed): reload them so another can be picked.
      if (attempt.slotRejected) {
        await _loadSlots();
        if (seq != _quoteSeq || isClosed) return;
      }
      quoteError.value = attempt.error ?? l10n.checkoutQuoteNetworkError;
      quote.value = null;
    } else {
      final verdict = priced.promo;
      if (verdict != null && !verdict.valid && promoCode != null) {
        promoError.value = verdict.message?.isNotEmpty == true
            ? verdict.message!
            : l10n.checkoutPromoInvalid;
        _coupons?.markDeclined(shopId, promoCode!);
        _cartController.removePromo(shopId);
      } else if (promoCode != null &&
          ((verdict?.valid ?? false) || priced.discount > 0)) {
        // In the basket and accepted: a copied code has done its job.
        _coupons?.markApplied(promoCode!);
      }
      quote.value = priced;
      // The store's market doesn't take cash: don't leave it selected.
      if (selectedMethod.value is CashPayment && !cashOffered) {
        selectedMethod.value =
            gateways.isEmpty ? null : GatewayPayment(gateways.first);
      }
    }
    isQuoting.value = false;
  }

  // ---------------------------------------------------------------------------
  // Server numbers for the summary.
  // ---------------------------------------------------------------------------

  double get subtotal => quote.value?.subtotal ?? cart?.subtotal ?? 0;
  double? get deliveryFee => quote.value?.deliveryFee;
  double? get serviceFee => quote.value?.serviceFee;
  double get discount => quote.value?.discount ?? 0;
  double? get total => quote.value?.total;

  /// The promo the server actually applied, for the summary row label.
  String? get appliedPromoLabel {
    final verdict = quote.value?.promo;
    if (verdict != null && verdict.valid && verdict.code.isNotEmpty) {
      return verdict.code;
    }
    return discount > 0 ? promoCode : null;
  }

  /// Server message for an accepted code (e.g. "You saved 20%").
  String? get promoSuccessMessage {
    final verdict = quote.value?.promo;
    if (verdict == null || !verdict.valid) return null;
    return verdict.message?.isNotEmpty == true ? verdict.message : null;
  }

  /// Whether the cart contains any pharmacy item that legally needs a
  /// prescription — independent of whether one has been approved yet.
  bool get hasRxItems =>
      cart?.items.any((item) => item.requiresPrescription) ?? false;

  /// Blocks checkout until a prescription is attached for the Rx items
  /// (the pharmacy verifies it before accepting the order).
  bool get hasUnapprovedRxItems => hasRxItems && !rx.isCovered;

  /// Food lines carry the exact option ids picked on the customize screen;
  /// grocery/shop lines encode their chosen variants in `variantKey`. Both
  /// arrive as option ids the server reprices from.
  List<OrderLineInput> get _lines => (cart?.items ?? const [])
      .map((item) => OrderLineInput(
            productId: item.productId,
            qty: item.qty,
            optionIds: item.optionIds.isNotEmpty
                ? item.optionIds
                : _parseVariantKey(item.variantKey),
            notes: item.notes,
          ))
      .toList(growable: false);

  static String _linesKey(List<OrderLineInput> lines) =>
      lines.map((l) => jsonEncode(l.toJson())).join('|');

  /// `variantKey` is the chosen variant ids, sorted and joined with `-`.
  List<int> _parseVariantKey(String key) {
    if (key.isEmpty) return const [];
    return key
        .split('-')
        .map(int.tryParse)
        .whereType<int>()
        .toList(growable: false);
  }

  bool get canPlace =>
      !loading.value &&
      !isPreparing.value &&
      !isQuoting.value &&
      quote.value != null &&
      (address.value != null || pickup.value) &&
      (cart?.items.isNotEmpty ?? false) &&
      selectedMethod.value != null &&
      !hasUnapprovedRxItems &&
      (!mustSchedule || scheduledSlot.value != null);

  Future<void> placeOrder() async {
    final basket = cart;
    final method = selectedMethod.value;
    if (basket == null || basket.items.isEmpty || method == null) return;
    if (loading.value) return;
    // Someone else receives it: the rider needs both their name and phone.
    if (forSomeoneElse.value &&
        (receiverName.text.trim().isEmpty ||
            receiverPhone.text.trim().length < 6)) {
      error.value = l10n.checkoutReceiverMissing;
      return;
    }

    loading.value = true;
    error.value = '';

    try {
      PrescriptionCover? prescription;
      if (hasRxItems) {
        try {
          prescription = await rx.buildCover(
            patientId: Get.isRegistered<PatientController>()
                ? Get.find<PatientController>().selected.value?.id
                : null,
          );
        } catch (_) {
          error.value = l10n.rxCheckoutUploadFailed;
          return;
        }
      }

      final outcome = await _flow.submit(
        items: _lines,
        method: method,
        pickup: pickup.value,
        addressId: address.value?.id,
        tip: tip,
        promoCode: promoCode,
        deliveryNotes: deliveryNotes.text.trim().isEmpty
            ? null
            : deliveryNotes.text.trim(),
        receiverName:
            forSomeoneElse.value && receiverName.text.trim().isNotEmpty
                ? receiverName.text.trim()
                : null,
        receiverPhone:
            forSomeoneElse.value && receiverPhone.text.trim().isNotEmpty
                ? receiverPhone.text.trim()
                : null,
        // In the order the tiles are shown, so the rider reads them that way.
        deliveryInstructions: [
          for (final code in DeliveryInstructionCode.values)
            if (instructions.contains(code)) code.wire,
        ],
        prescription: prescription,
        expectedDiscount: quote.value?.discount,
        scheduledFor: scheduledSlot.value?.start,
      );

      final order = outcome.order;

      if (!outcome.success) {
        if (order == null) {
          error.value = outcome.message ?? l10n.checkoutPlaceFailed;
          final refused = outcome.promoError;
          if (refused != null) {
            // Same as a refused code at quote time: keep the reason by the
            // promo field and take the code out of the basket.
            promoError.value = refused;
            final code = promoCode;
            if (code != null) _coupons?.markDeclined(shopId, code);
            _cartController.removePromo(shopId);
          }
          // Show the new total before the customer tries again.
          if (outcome.repriceNeeded) unawaited(_fetchQuote());
          return;
        }
        // The order exists but the card payment didn't go through. Placing
        // again would create a second order, so the basket is spent: send the
        // customer to that order, where it shows as unpaid.
        _cartController.clearShop(shopId);
        rx.reset();
        ScreenServices.maybe?.ordersChanged();
        AppNav.offNamed(AppRoutes.orderTrackingWithId('${order.id}'));
        RapidToast.warning(
          outcome.message ?? l10n.checkoutPaymentCancelledUnpaid(order.number),
          title: l10n.checkoutOrderUnpaidTitle,
          duration: const Duration(seconds: 6),
        );
        return;
      }

      final placed = order!;
      final store = basket.shopName.isNotEmpty
          ? basket.shopName
          : (placed.storeName ??
              Get.find<AppConfigController>().branding.siteTitle);

      _cartController.clearShop(shopId);
      // Home shows the new order in its active_order card.
      ScreenServices.maybe?.ordersChanged();
      AppNav.toOrderConfirmed(placed.number,
          storeName: store, orderId: placed.id);
    } finally {
      loading.value = false;
    }
  }
}

/// Pre-fills basket [shopId]'s promo field with a code the customer copied
/// from a coupon_strip ([CouponMemory]) — a store coupon only in its own
/// store's basket, any other in the next checkout. A code the customer
/// already typed is never replaced. Returns the code it filled in.
String? prefillCopiedCoupon({
  required CartController cart,
  required String shopId,
  required CouponMemory? coupons,
}) {
  final basket = cart.cartFor(shopId);
  if (basket == null || coupons == null) return null;
  if (basket.appliedPromoCode.value != null) return null;
  final code = coupons.codeForCheckout(shopId);
  if (code == null) return null;
  cart.applyPromo(shopId, code);
  return code;
}
