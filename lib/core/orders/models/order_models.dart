import '../../payments/models/wallet_charge.dart';
import '../../network/api_media.dart';
import '../../money/money.dart';
import 'bill_lines.dart';

export 'bill_lines.dart';

/// A line the client asks the server to price. Deliberately carries no prices —
/// only what was chosen. The server decides what it costs.
class OrderLineInput {
  const OrderLineInput({
    required this.productId,
    required this.qty,
    this.optionIds = const [],
    this.notes,
  });

  final int productId;
  final int qty;
  final List<int> optionIds;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'qty': qty,
        if (optionIds.isNotEmpty) 'option_ids': optionIds,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };
}

/// Server-computed price breakdown.
///
/// Parsed defensively — every key may be missing on an older backend, and the
/// numbers can arrive as strings from some serialisers.
class OrderQuote {
  const OrderQuote({
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.discount,
    required this.tip,
    required this.total,
    this.etaMinutes,
    this.storeName,
    this.promo,
    this.discountLines = const [],
    this.bill = BillLines.empty,
    this.currency,
    this.wallet,
    this.cashOnDelivery,
    this.originalSubtotal,
    this.savingsTotal = 0,
    this.upsell,
    this.pickup,
  });

  /// Whether the store offers collection and where (null on older backends).
  final PickupInfo? pickup;

  /// "Save Rs 19.25 on this order with CODE" — a code that beats what's
  /// applied (UI_UX_IMPROVEMENTS §4.8). Null when there's nothing better.
  final QuoteUpsell? upsell;

  final double subtotal;

  /// The subtotal before sale prices (null when nothing is on sale).
  final double? originalSubtotal;

  /// Everything saved on this quote: sale prices + discounts.
  final double savingsTotal;
  final double deliveryFee;
  final double serviceFee;
  final double discount;
  final double tip;
  final double total;
  final int? etaMinutes;
  final String? storeName;

  /// What the server made of the promo code, when one was sent.
  final QuotePromo? promo;

  /// Each promotion that contributed to [discount] — automatic ones as well
  /// as a voucher code — so the summary can name them.
  final List<QuoteDiscountLine> discountLines;

  /// Busy-area / small-order fees and tax lines (newer backends).
  final BillLines bill;

  /// The currency the store prices in (`currency` + `currency_format`);
  /// null on an older backend → the active market's.
  final CurrencyFormat? currency;

  /// What paying [total] from the wallet would take, in the wallet's own
  /// currency (`wallet`, docs/CURRENCY_EXCHANGE.md). Null from an older
  /// backend.
  final WalletCharge? wallet;

  /// Whether the store's market takes cash on delivery; null when the
  /// server didn't say.
  final bool? cashOnDelivery;

  /// An amount of this quote, in the store's currency.
  String money(num amount) => Money.format(amount, currency: currency);

  factory OrderQuote.fromJson(Map<String, dynamic> json) {
    final store = json['store'];
    final promo = json['promo'];
    final breakdown = json['promo_breakdown'];
    return OrderQuote(
      subtotal: _toDouble(json['subtotal']),
      originalSubtotal: json['original_subtotal'] == null
          ? null
          : _toDouble(json['original_subtotal']),
      savingsTotal: _toDouble(json['savings_total']),
      deliveryFee: _toDouble(json['delivery_fee']),
      serviceFee: _toDouble(json['service_fee']),
      discount: _toDouble(json['discount']),
      tip: _toDouble(json['tip']),
      total: _toDouble(json['total']),
      etaMinutes: _toInt(json['eta_minutes']),
      storeName: store is Map ? store['name']?.toString() : null,
      promo: promo is Map
          ? QuotePromo.fromJson(Map<String, dynamic>.from(promo))
          : null,
      discountLines: breakdown is List
          ? breakdown
              .whereType<Map>()
              .map((l) =>
                  QuoteDiscountLine.fromJson(Map<String, dynamic>.from(l)))
              .where((l) => l.amount > 0)
              .toList(growable: false)
          : const [],
      bill: BillLines.fromJson(json),
      currency: json['currency'] is String
          ? CurrencyFormat.resolve(json['currency'] as String,
              json: json['currency_format'])
          : null,
      wallet: WalletCharge.fromJson(json['wallet']),
      cashOnDelivery: json['cash_on_delivery'] is bool
          ? json['cash_on_delivery'] as bool
          : null,
      upsell: QuoteUpsell.fromJson(json['upsell']),
      pickup: PickupInfo.fromJson(json['pickup']),
    );
  }
}

/// Collecting an order at the store (docs/POS_PLAN.md §8).
class PickupInfo {
  const PickupInfo({
    required this.available,
    this.store,
    this.address,
    this.lat,
    this.lng,
    this.instructions,
  });

  final bool available;
  final String? store;
  final String? address;
  final double? lat;
  final double? lng;
  final String? instructions;

  static PickupInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    double? d(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
    return PickupInfo(
      available: json['available'] != false,
      store: json['store']?.toString(),
      address: json['address']?.toString(),
      lat: d(json['lat']),
      lng: d(json['lng']),
      instructions: json['instructions']?.toString(),
    );
  }
}

/// The checkout savings banner: apply [code] to save [saving] more.
class QuoteUpsell {
  const QuoteUpsell({
    required this.code,
    required this.saving,
    required this.label,
    this.savingLabel,
  });

  final String code;
  final double saving;
  final String label;
  final String? savingLabel;

  static QuoteUpsell? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['code']?.toString() ?? '';
    final saving = _toDouble(json['saving']);
    if (code.isEmpty || saving <= 0) return null;
    return QuoteUpsell(
      code: code,
      saving: saving,
      label: json['label']?.toString() ?? code,
      savingLabel: json['saving_label']?.toString(),
    );
  }
}

/// One promotion's share of the quote's discount.
class QuoteDiscountLine {
  const QuoteDiscountLine({
    required this.label,
    required this.amount,
    this.category,
  });

  final String label;
  final double amount;
  final String? category;

  factory QuoteDiscountLine.fromJson(Map<String, dynamic> json) {
    return QuoteDiscountLine(
      label: json['label']?.toString() ?? '',
      amount: _toDouble(json['amount']).abs(),
      category: json['category']?.toString(),
    );
  }
}

/// The server's verdict on a promo code inside a quote.
class QuotePromo {
  const QuotePromo({
    required this.code,
    required this.valid,
    this.message,
    this.discount = 0,
  });

  final String code;
  final bool valid;
  final String? message;
  final double discount;

  factory QuotePromo.fromJson(Map<String, dynamic> json) {
    return QuotePromo(
      code: json['code']?.toString() ?? '',
      valid: json['valid'] == true || json['valid'] == 1,
      message: json['message']?.toString(),
      discount: _toDouble(json['discount']),
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

class OrderTrackerStep {
  const OrderTrackerStep({
    required this.status,
    required this.label,
    required this.reached,
    this.at,
  });

  final String status;
  final String label;
  final bool reached;
  final DateTime? at;

  factory OrderTrackerStep.fromJson(Map<String, dynamic> json) {
    return OrderTrackerStep(
      status: json['status'] as String? ?? '',
      label: json['label'] as String? ?? '',
      reached: json['reached'] as bool? ?? false,
      at: DateTime.tryParse(json['at'] as String? ?? ''),
    );
  }
}

class CustomerOrderItem {
  const CustomerOrderItem({
    required this.title,
    required this.qty,
    required this.lineTotal,
    this.productId,
    this.unitPrice = 0,
    this.imageUrl,
    this.optionsSummary,
    this.notes,
    this.optionIds = const [],
    this.optionsTotal = 0,
  });

  final String title;
  final int qty;
  final double lineTotal;

  /// The option ids (product_variants) picked for this line, so "order
  /// again" can rebuild the same configuration.
  final List<int> optionIds;

  /// Sum of the picked options' price deltas (per unit).
  final double optionsTotal;

  /// Null for a product that has since been deleted — reorder skips those.
  final int? productId;
  final double unitPrice;
  final String? imageUrl;
  final String? optionsSummary;
  final String? notes;

  factory CustomerOrderItem.fromJson(Map<String, dynamic> json) {
    return CustomerOrderItem(
      title: json['title'] as String? ?? '',
      qty: json['qty'] as int? ?? 1,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
      productId: json['product_id'] as int?,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      imageUrl: resolveMediaUrl(json['image_url'] as String?),
      optionsSummary: json['options_summary'] as String?,
      notes: json['notes'] as String?,
      optionIds: (json['option_ids'] as List? ?? const [])
          .whereType<num>()
          .map((id) => id.toInt())
          .toList(growable: false),
      optionsTotal: (json['options_total'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// `payment.wallet` on an order paid from a wallet in another currency.
class OrderWalletPayment {
  const OrderWalletPayment(
      {required this.currency, required this.amountLabel, this.rateLabel});

  final String currency;
  final String amountLabel;

  /// "1 AED = 75.42 PKR".
  final String? rateLabel;

  static OrderWalletPayment? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final label = raw['amount_label']?.toString().trim() ?? '';
    if (label.isEmpty) return null;
    final rate = raw['rate_label']?.toString().trim() ?? '';
    return OrderWalletPayment(
      currency: raw['currency']?.toString() ?? '',
      amountLabel: label,
      rateLabel: rate.isEmpty ? null : rate,
    );
  }
}

class OrderRider {
  const OrderRider({
    required this.name,
    this.phone,
    this.statusLabel,
    this.status,
    this.lat,
    this.lng,
    this.heading,
    this.locatedAt,
  });

  final String name;
  final String? phone;
  final String? statusLabel;

  /// The rider's own step (`heading_to_pickup`, `at_dropoff`,
  /// `returning_to_store`, `returned`…; docs/RIDER_DISPATCH.md).
  final String? status;

  /// Last known position (the customer's own active order, fresh fixes
  /// only), so the map shows the rider before the first live ping — or
  /// without a socket at all.
  final double? lat;
  final double? lng;
  final double? heading;
  final DateTime? locatedAt;

  bool get hasPosition => lat != null && lng != null;

  factory OrderRider.fromJson(Map<String, dynamic> json) {
    double? number(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
    return OrderRider(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      statusLabel: json['status_label'] as String?,
      status: json['status'] as String?,
      lat: number(json['lat']),
      lng: number(json['lng']),
      heading: number(json['heading']),
      locatedAt: DateTime.tryParse('${json['located_at'] ?? ''}'),
    );
  }
}

/// Where a delivery stands at the customer's door (docs/RIDER_DISPATCH.md).
enum OrderDoorstep {
  /// Nothing special: not at the door yet, delivered, or never dispatched.
  none,

  /// The rider tapped "I've arrived" and is waiting at the door.
  atDoor,

  /// The rider couldn't hand it over; it's going back to the store.
  returning,

  /// It went back to the store and the order was closed.
  returned,
}

/// The pharmacy's check of the order's prescription (`rx_status`).
enum OrderRxCheck { none, pending, approved, rejected }

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.total,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.discount,
    required this.tip,
    required this.items,
    required this.tracker,
    required this.canCancel,
    required this.isTerminal,
    required this.paymentStatus,
    this.module,
    this.storeName,
    this.storeSlug,
    this.storeIsOfficial = false,
    this.storeLogoUrl,
    this.etaMinutes,
    this.scheduledFor,
    this.scheduledUntil,
    this.scheduledLabel,
    this.rider,
    this.placedAt,
    this.deliveredAt,
    this.destination,
    this.pickup,
    this.pickupName,
    this.isPickupOrder = false,
    this.pickupAddress,
    this.pickupInstructions,
    this.canRate = false,
    this.sellerRating,
    this.riderRating,
    this.ratingComment,
    this.ratedAt,
    this.currencyCode,
    this.currencyFormat,
    this.paymentMethod,
    this.awaitingPaymentFlag,
    this.refundedAmount = 0,
    this.walletPayment,
    this.cancelledAt,
    this.cancellationReason,
    this.cancellationReasonCode,
    this.cancellationNote,
    this.deliveryProofUrl,
    this.timeline = const [],
    this.arrivedAtDropoffAt,
    this.deliveryFailedAt,
    this.deliveryFailureReason,
    this.deliveryFailureReasonLabel,
    this.returnedAt,
    this.rxStatus,
    this.rxStatusLabel,
    this.rxReviewNote,
    this.bill = BillLines.empty,
  });

  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final double total;
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double discount;
  final double tip;
  final List<CustomerOrderItem> items;
  final List<OrderTrackerStep> tracker;
  final bool canCancel;
  final bool isTerminal;
  final String paymentStatus;

  /// Which vertical this order came from: grocery, food, pharmacy, shops…
  /// Drives the module badge and tint on the orders list.
  final String? module;

  /// A lab test booking's order: it has its own screen (visit slot, its own
  /// cancel window) instead of delivery tracking.
  bool get isLabBooking => module == 'lab_test';

  /// A doctor consultation's payment shell order.
  bool get isConsultation => module == 'consultation';

  /// Whether to offer the generic "Cancel order". Health bookings have their
  /// own rules (a lab visit can be cancelled until shortly before the slot,
  /// from the booking screen), so the delivery cancel is never offered there.
  bool get offersGenericCancel => canCancel && !isLabBooking && !isConsultation;
  final String? storeName;

  /// Store slug — the id carts and storefront routes are keyed by.
  final String? storeSlug;

  /// The platform's official grocery store (its own basket).
  final bool storeIsOfficial;
  final String? storeLogoUrl;
  final int? etaMinutes;

  /// A scheduled delivery slot (null = as soon as possible) and its
  /// "Tomorrow, 7:30 – 8:00 PM" label from the server.
  final DateTime? scheduledFor;
  final DateTime? scheduledUntil;
  final String? scheduledLabel;

  /// The slot is still more than an hour off: show it instead of an ETA.
  bool isScheduledAhead(DateTime now) =>
      scheduledFor != null && scheduledFor!.difference(now).inMinutes > 60;
  final OrderRider? rider;
  final DateTime? placedAt;
  final DateTime? deliveredAt;

  /// Where it's going and where it's coming from. Either can be null — an
  /// address saved before geocoding existed, or a store with no pin.
  final OrderLatLng? destination;
  final OrderLatLng? pickup;
  final String? pickupName;

  /// Collected at the store instead of delivered (docs/POS_PLAN.md §8).
  final bool isPickupOrder;
  final String? pickupAddress;
  final String? pickupInstructions;

  /// Delivered, paid, inside the review window and not rated yet — the
  /// server decides (`rating.can_rate`).
  final bool canRate;

  /// What the customer submitted, once rated (`rating.*`).
  final int? sellerRating;
  final int? riderRating;
  final String? ratingComment;
  final DateTime? ratedAt;

  /// The currency the order was priced in (`totals.currency`) and how to
  /// print it (`totals.currency_format`) — not the market the customer is
  /// browsing now. Use [money] for every amount on the order.
  final String? currencyCode;
  final CurrencyFormat? currencyFormat;

  /// `cash`, `card`, `wallet`, `apple_pay`, `google_pay`, or null.
  final String? paymentMethod;

  /// The server's `payment.awaiting`; null from an older backend.
  final bool? awaitingPaymentFlag;

  /// Given back so far, wallet + card (`payment.refunded_amount`).
  final double refundedAmount;

  /// Paid from a wallet in another currency (`payment.wallet`): what left
  /// the wallet, in its currency, and the rate — null otherwise.
  final OrderWalletPayment? walletPayment;

  final DateTime? cancelledAt;

  /// Readable reason (seller rejection, auto-cancel, the customer's own).
  final String? cancellationReason;

  /// The customer's picker code (CustomerCancelReason) when they cancelled.
  final String? cancellationReasonCode;
  final String? cancellationNote;

  /// Photo the rider took at the door (short-lived signed URL).
  final String? deliveryProofUrl;

  /// Every status change, oldest first (`timeline`, detail endpoint only).
  final List<OrderTimelineEvent> timeline;

  /// Busy-area / small-order fees and tax lines, frozen at placement.
  final BillLines bill;

  /// When the rider reached the door ("I've arrived").
  final DateTime? arrivedAtDropoffAt;

  /// The rider couldn't deliver (no-show, refused…); with the reason code
  /// and the server's localised wording.
  final DateTime? deliveryFailedAt;
  final String? deliveryFailureReason;
  final String? deliveryFailureReasonLabel;

  /// The failed delivery went back to the store (the order is cancelled).
  final DateTime? returnedAt;

  /// Prescription check: `pending_review`, `approved`, `rejected` or null
  /// (no prescription items), the server's label and the pharmacy's note.
  final String? rxStatus;
  final String? rxStatusLabel;
  final String? rxReviewNote;

  /// Doorstep state from the rider's step and the failure / return stamps.
  OrderDoorstep get doorstep {
    final riderStatus = rider?.status;
    if (returnedAt != null || riderStatus == 'returned') {
      return OrderDoorstep.returned;
    }
    if (status == 'delivered') return OrderDoorstep.none;
    if (deliveryFailedAt != null || riderStatus == 'returning_to_store') {
      return isTerminal ? OrderDoorstep.returned : OrderDoorstep.returning;
    }
    if (riderStatus == 'at_dropoff' && !isTerminal) {
      return OrderDoorstep.atDoor;
    }
    return OrderDoorstep.none;
  }

  OrderRxCheck get rxCheck => switch (rxStatus) {
        'pending_review' => OrderRxCheck.pending,
        'approved' => OrderRxCheck.approved,
        'rejected' => OrderRxCheck.rejected,
        _ => OrderRxCheck.none,
      };

  /// The pharmacy still has to check the prescription of a live order.
  bool get awaitsRxCheck => rxCheck == OrderRxCheck.pending && !isTerminal;

  bool get isRated => ratedAt != null || (sellerRating ?? 0) > 0;

  bool get isPaid => paymentStatus == 'paid';

  bool get isCancelled => status == 'cancelled' || status == 'rejected';

  /// Real status transitions only — the timeline also holds same-status
  /// bookkeeping rows (refund notes) that are for staff, not customers.
  List<OrderTimelineEvent> get statusChanges =>
      timeline.where((e) => e.from != e.to).toList(growable: false);

  /// An amount on this order, in the order's own currency.
  String money(num amount, {bool signed = false}) =>
      Money.format(amount, signed: signed, currency: currencyFormat);

  /// A card/wallet order whose payment hasn't gone through: the store can't
  /// see it yet and it auto-cancels, so the customer should pay, not wait.
  bool get awaitingPayment {
    if (isTerminal || isPaid) return false;
    final flag = awaitingPaymentFlag;
    if (flag != null) return flag;
    final method = paymentMethod;
    if (method == null || method == 'cash') return false;
    return paymentStatus == 'pending' || paymentStatus == 'failed';
  }

  /// What the payment chip on the orders list says. See [OrderPaymentBadge].
  OrderPaymentBadge get paymentBadge {
    final refundedSome = refundedAmount >= 0.005;
    final refundedAll = refundedSome && refundedAmount >= total - 0.005;
    if (paymentStatus == 'refunded') {
      return refundedSome && !refundedAll
          ? OrderPaymentBadge.partiallyRefunded
          : OrderPaymentBadge.refunded;
    }
    if (refundedSome) {
      return refundedAll
          ? OrderPaymentBadge.refunded
          : OrderPaymentBadge.partiallyRefunded;
    }
    if (isPaid) return OrderPaymentBadge.paid;
    if (awaitingPayment) return OrderPaymentBadge.awaitingPayment;
    // Nothing was taken for a cancelled unpaid order — no chip to show.
    if (isCancelled) return OrderPaymentBadge.none;
    if (paymentMethod == 'cash') return OrderPaymentBadge.cashOnDelivery;
    return OrderPaymentBadge.unpaid;
  }

  /// When it should land: the store's acceptance (else placement) plus the
  /// promised minutes — the same rule as the Home active-order card.
  DateTime? get arrivesAt {
    // A scheduled order is due by the end of its slot.
    if (scheduledUntil != null) return scheduledUntil;
    final eta = etaMinutes;
    if (eta == null || eta <= 0) return null;
    DateTime? accepted;
    for (final step in tracker) {
      if (step.status == 'accepted' && step.reached) accepted = step.at;
    }
    final from = accepted ?? placedAt;
    return from?.add(Duration(minutes: eta));
  }

  /// Whole minutes left until [arrivesAt] (rounded up), 0 once it is due,
  /// null when there is no promise to count down.
  int? minutesLeft(DateTime now) {
    if (isScheduledAhead(now)) return null;
    final at = arrivesAt;
    if (at == null) return null;
    final seconds = at.difference(now).inSeconds;
    if (seconds <= 0) return 0;
    return (seconds / 60).ceil();
  }

  /// The tracking map needs at least one fixed point to frame itself around.
  bool get isMappable => destination != null || pickup != null;

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    final store = json['store'] as Map<String, dynamic>?;
    final payment = json['payment'] as Map<String, dynamic>? ?? const {};
    final rider = json['rider'];
    final rating = json['rating'] is Map
        ? Map<String, dynamic>.from(json['rating'] as Map)
        : const <String, dynamic>{};

    return CustomerOrder(
      id: json['id'] as int? ?? 0,
      number: json['number'] as String? ?? '',
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      total: (totals['total'] as num?)?.toDouble() ?? 0,
      subtotal: (totals['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (totals['delivery_fee'] as num?)?.toDouble() ?? 0,
      serviceFee: (totals['service_fee'] as num?)?.toDouble() ?? 0,
      discount: (totals['discount'] as num?)?.toDouble() ?? 0,
      tip: (totals['tip'] as num?)?.toDouble() ?? 0,
      items: (json['items'] as List? ?? const [])
          .whereType<Map>()
          .map((i) => CustomerOrderItem.fromJson(Map<String, dynamic>.from(i)))
          .toList(growable: false),
      tracker: (json['tracker'] as List? ?? const [])
          .whereType<Map>()
          .map((t) => OrderTrackerStep.fromJson(Map<String, dynamic>.from(t)))
          .toList(growable: false),
      canCancel: json['can_cancel'] as bool? ?? false,
      isTerminal: json['is_terminal'] as bool? ?? false,
      paymentStatus: payment['status'] as String? ?? 'pending',
      module: json['module'] as String?,
      storeName: store?['name'] as String?,
      storeSlug: store?['slug'] as String?,
      storeIsOfficial: store?['is_official'] == true,
      storeLogoUrl: resolveMediaUrl(store?['logo_url'] as String?),
      etaMinutes: json['eta_minutes'] as int?,
      scheduledFor: DateTime.tryParse(json['scheduled_for'] as String? ?? ''),
      scheduledUntil:
          DateTime.tryParse(json['scheduled_until'] as String? ?? ''),
      scheduledLabel:
          (json['scheduled_label'] as String?)?.trim().isEmpty ?? true
              ? null
              : (json['scheduled_label'] as String).trim(),
      rider: rider is Map
          ? OrderRider.fromJson(Map<String, dynamic>.from(rider))
          : null,
      placedAt: DateTime.tryParse(json['placed_at'] as String? ?? ''),
      deliveredAt: DateTime.tryParse(json['delivered_at'] as String? ?? ''),
      destination: OrderLatLng.fromJson(json['address']),
      pickup: OrderLatLng.fromJson(json['pickup']),
      pickupName: (json['pickup'] as Map?)?['name'] as String?,
      isPickupOrder: json['fulfillment_type'] == 'pickup',
      pickupAddress: (json['pickup'] as Map?)?['address'] as String?,
      pickupInstructions: (json['pickup'] as Map?)?['instructions'] as String?,
      canRate: rating['can_rate'] == true,
      sellerRating: _toInt(rating['seller']),
      riderRating: _toInt(rating['rider']),
      ratingComment: rating['comment'] as String?,
      ratedAt: DateTime.tryParse(rating['rated_at'] as String? ?? ''),
      currencyCode: totals['currency'] as String?,
      currencyFormat: totals['currency'] is String
          ? CurrencyFormat.resolve(totals['currency'] as String,
              json: totals['currency_format'])
          : null,
      paymentMethod: payment['method'] as String?,
      awaitingPaymentFlag:
          payment['awaiting'] is bool ? payment['awaiting'] as bool : null,
      refundedAmount: _toDouble(payment['refunded_amount']),
      walletPayment: OrderWalletPayment.fromJson(payment['wallet']),
      cancelledAt: DateTime.tryParse(json['cancelled_at'] as String? ?? ''),
      cancellationReason: _nonEmpty(json['cancellation_reason']),
      cancellationReasonCode: _nonEmpty(json['cancellation_reason_code']),
      cancellationNote: _nonEmpty(json['cancellation_note']),
      deliveryProofUrl: resolveMediaUrl(_nonEmpty(json['delivery_proof_url'])),
      bill: BillLines.fromJson(totals),
      timeline: (json['timeline'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => OrderTimelineEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      arrivedAtDropoffAt:
          DateTime.tryParse(json['arrived_at_dropoff_at'] as String? ?? ''),
      deliveryFailedAt:
          DateTime.tryParse(json['delivery_failed_at'] as String? ?? ''),
      deliveryFailureReason: _nonEmpty(json['delivery_failure_reason']),
      deliveryFailureReasonLabel:
          _nonEmpty(json['delivery_failure_reason_label']),
      returnedAt:
          DateTime.tryParse(json['returned_to_store_at'] as String? ?? ''),
      rxStatus: _nonEmpty(json['rx_status']),
      rxStatusLabel: _nonEmpty(json['rx_status_label']),
      rxReviewNote: _nonEmpty(json['rx_review_note']),
    );
  }
}

String? _nonEmpty(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

/// The payment chip on an order card.
enum OrderPaymentBadge {
  paid,
  refunded,
  partiallyRefunded,

  /// Card/wallet order not paid yet — "Payment pending · Pay now".
  awaitingPayment,
  cashOnDelivery,
  unpaid,

  /// Nothing worth saying (a cancelled order that was never charged).
  none,
}

/// One status change from the order's `timeline`.
class OrderTimelineEvent {
  const OrderTimelineEvent({
    required this.to,
    required this.label,
    this.from,
    this.actor,
    this.note,
    this.at,
  });

  final String? from;
  final String to;
  final String label;

  /// customer, seller, rider, admin, system.
  final String? actor;
  final String? note;
  final DateTime? at;

  factory OrderTimelineEvent.fromJson(Map<String, dynamic> json) {
    return OrderTimelineEvent(
      from: json['from'] as String?,
      to: json['to'] as String? ?? '',
      label: json['label'] as String? ?? '',
      actor: json['actor'] as String?,
      note: _nonEmpty(json['note']),
      at: DateTime.tryParse(json['at'] as String? ?? ''),
    );
  }
}

/// A map pin. Separate from the address text so a coordinate-less order simply
/// has none rather than a (0, 0) pin in the Atlantic.
class OrderLatLng {
  const OrderLatLng(this.lat, this.lng);

  final double lat;
  final double lng;

  static OrderLatLng? fromJson(dynamic json) {
    if (json is! Map) return null;

    final lat = (json['lat'] as num?)?.toDouble();
    final lng = (json['lng'] as num?)?.toDouble();

    if (lat == null || lng == null) return null;

    return OrderLatLng(lat, lng);
  }
}
