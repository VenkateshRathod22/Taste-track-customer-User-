import 'package:get/get.dart';

/// Whether a store can take an order, as last reported by the server
/// (`is_accepting_orders`, `is_open_now`, `opens_at`, `closes_at`,
/// `can_order` on SellerProfileResource).
///
/// [isOpenAt] rolls the server's answer forward with the clock, so a page
/// left open past `closes_at` / `opens_at` doesn't keep the stale state.
/// Checkout still asks the server, which has the final word.
class StoreStatus {
  const StoreStatus({
    this.name = '',
    this.isAcceptingOrders = true,
    this.openAtFetch = true,
    this.opensAt,
    this.closesAt,
    this.serverBlocked = false,
    this.freeDeliveryMin,
    this.minOrder,
    this.acceptsScheduled = false,
  });

  final String name;

  /// Takes scheduled orders (`accepts_scheduled_orders`): while closed the
  /// customer can still fill a basket and pick a delivery slot at checkout.
  final bool acceptsScheduled;

  /// The store's minimum order (goods subtotal); null when it has none.
  /// Checkout refuses below it; the basket bars say how much is missing.
  final double? minOrder;

  /// Basket value from which this store delivers free; null when it has no
  /// such offer (or the payload didn't say). Drives the cart's progress bar.
  final double? freeDeliveryMin;

  /// False while the seller has paused new orders.
  final bool isAcceptingOrders;

  /// `is_open_now` when the payload was built (true when hours aren't set).
  final bool openAtFetch;

  /// Next opening, when closed.
  final DateTime? opensAt;

  /// End of the current opening, when open.
  final DateTime? closesAt;

  /// `can_order: false` although the store was accepting and open — some
  /// other server-side reason; honoured as "can't order".
  final bool serverBlocked;

  static const unknown = StoreStatus();

  /// Reads the status fields off a seller JSON block. Missing fields keep
  /// the permissive defaults, so older payloads behave as before.
  factory StoreStatus.fromJson(Map<dynamic, dynamic> json) {
    final accepting = json['is_accepting_orders'] != false;
    final open = json['is_open_now'] != false;
    return StoreStatus(
      name: json['store_name'] as String? ?? json['name'] as String? ?? '',
      isAcceptingOrders: accepting,
      openAtFetch: open,
      opensAt: _parseDate(json['opens_at']),
      closesAt: _parseDate(json['closes_at']),
      serverBlocked: json['can_order'] == false && accepting && open,
      freeDeliveryMin: _parseAmount(json['free_delivery_min']),
      minOrder: _parseAmount(json['min_order_amount']),
      acceptsScheduled: json['accepts_scheduled_orders'] == true ||
          json['can_schedule'] == true,
    );
  }

  static double? _parseAmount(Object? raw) {
    final value = raw is num ? raw.toDouble() : double.tryParse('${raw ?? ''}');
    return value != null && value > 0 ? value : null;
  }

  bool isOpenAt(DateTime now) {
    if (openAtFetch) {
      final closes = closesAt;
      return closes == null || now.isBefore(closes);
    }
    final opens = opensAt;
    return opens != null && !now.isBefore(opens);
  }

  bool get isOpenNow => isOpenAt(DateTime.now());

  bool canOrderAt(DateTime now) =>
      isAcceptingOrders && !serverBlocked && isOpenAt(now);

  bool get canOrder => canOrderAt(DateTime.now());

  /// Not open now, but a delivery can be scheduled for later.
  bool get canSchedule =>
      isAcceptingOrders && !serverBlocked && acceptsScheduled;

  /// A basket can be filled: open now, or schedulable for later.
  bool get canTakeOrders => canOrder || canSchedule;

  /// Paused wins over closed: it's the seller's explicit choice.
  bool get isPaused => !isAcceptingOrders;

  bool get isClosed => isAcceptingOrders && !isOpenNow;

  static DateTime? _parseDate(Object? raw) =>
      raw is String && raw.isNotEmpty ? DateTime.tryParse(raw) : null;
}

/// Latest [StoreStatus] per store slug, filled whenever a seller payload is
/// parsed. Lets add-to-cart paths that only hold a product (home rails,
/// search, dish sheet) refuse a store the app already knows is closed, and
/// lets the cart flag a closed basket. Reactive so the cart updates.
abstract final class StoreStatusRegistry {
  static const _limit = 300;
  // Map literals are insertion-ordered, so the first key is the oldest.
  static final _statuses = <String, StoreStatus>{}.obs;

  // Store logos, kept apart from the statuses so every payload that carries
  // a `logo_url` can record one without touching what's known about hours.
  static final _logos = <String, String>{};

  static StoreStatus? of(String? slug) =>
      slug == null || slug.isEmpty ? null : _statuses[slug];

  /// The store's logo, when a seller payload has carried one.
  static String? logoOf(String? slug) =>
      slug == null || slug.isEmpty ? null : _logos[slug];

  static void rememberLogo(String slug, String? url) {
    if (slug.isEmpty || url == null || url.isEmpty) return;
    _logos.remove(slug);
    _logos[slug] = url;
    if (_logos.length > _limit) _logos.remove(_logos.keys.first);
  }

  static void remember(String slug, StoreStatus status) {
    if (slug.isEmpty) return;
    _statuses.remove(slug);
    _statuses[slug] = status;
    if (_statuses.length > _limit) _statuses.remove(_statuses.keys.first);
  }

  /// Records a store's minimum order from a product card's seller block,
  /// keeping everything else already known (or the permissive defaults).
  static void rememberMinOrder(String slug, String name, double? minOrder) {
    if (slug.isEmpty || minOrder == null) return;
    final previous = _statuses[slug];
    if (previous?.minOrder == minOrder) return;
    remember(
      slug,
      StoreStatus(
        name: previous?.name.isNotEmpty == true ? previous!.name : name,
        isAcceptingOrders: previous?.isAcceptingOrders ?? true,
        openAtFetch: previous?.openAtFetch ?? true,
        opensAt: previous?.opensAt,
        closesAt: previous?.closesAt,
        serverBlocked: previous?.serverBlocked ?? false,
        freeDeliveryMin: previous?.freeDeliveryMin,
        minOrder: minOrder,
        acceptsScheduled: previous?.acceptsScheduled ?? false,
      ),
    );
  }

  /// [remember] for a status without `opens_at` / `closes_at` (a product's
  /// seller block): keeps the times from the previous status when the
  /// open/closed state hasn't changed.
  static void rememberPartial(String slug, StoreStatus status) {
    final previous = _statuses[slug];
    final keepTimes =
        previous != null && previous.openAtFetch == status.openAtFetch;
    remember(
      slug,
      StoreStatus(
        name: status.name.isNotEmpty ? status.name : (previous?.name ?? ''),
        isAcceptingOrders: status.isAcceptingOrders,
        openAtFetch: status.openAtFetch,
        opensAt: status.opensAt ?? (keepTimes ? previous.opensAt : null),
        closesAt: status.closesAt ?? (keepTimes ? previous.closesAt : null),
        serverBlocked: status.serverBlocked,
        freeDeliveryMin: status.freeDeliveryMin ?? previous?.freeDeliveryMin,
        minOrder: status.minOrder ?? previous?.minOrder,
        acceptsScheduled: status.acceptsScheduled,
      ),
    );
  }
}
