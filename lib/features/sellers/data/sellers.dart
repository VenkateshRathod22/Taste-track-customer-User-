import 'package:flutter/material.dart';

import '../../../core/network/api_media.dart';
import 'store_hours.dart';
import 'store_status.dart';

export 'store_hours.dart';
export 'store_status.dart';

class Seller {
  const Seller({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.orders,
    required this.reviews,
    required this.eta,
    required this.badge,
    required this.color,
    required this.soft,
    this.hoursLabel = '',
    this.deliveryFee = 0,
    this.freeDeliveryMin,
    this.minOrder,
    this.acceptsScheduled = false,
    this.priceLevel,
    this.cuisines = const [],
    this.deliveryHint,
    this.returnsLabel = '',
    this.replyTime = '',
    this.logoUrl,
    this.coverUrl,
    this.verified = false,
    this.isAcceptingOrders = true,
    this.hours = const StoreHours(),
    bool isOpenNow = true,
    this.opensAt,
    this.closesAt,
    bool? canOrder,
    this.module = '',
    this.isOfficial = false,
    this.categories = const [],
  })  : _openAtFetch = isOpenNow,
        _serverBlocked = canOrder == false && isAcceptingOrders && isOpenNow;

  final String id;
  final String name;
  final String category;
  final double rating;
  final String orders;
  final int reviews;
  final String eta;

  /// Server-provided badge text; empty when the store has none.
  final String badge;
  final Color color;
  final Color soft;
  final String hoursLabel;
  final double deliveryFee;

  /// Basket value above which delivery is free; null when the store has no
  /// such offer.
  final double? freeDeliveryMin;

  /// Minimum order (goods subtotal); null when the store has none.
  final double? minOrder;

  /// Takes scheduled orders (checkout's "Schedule").
  final bool acceptsScheduled;

  /// Admin-set price level 1–4 ($–$$$$), or null.
  final int? priceLevel;

  /// What the store serves ("Pizza, Italian") — store rows and the header.
  final List<String> cuisines;
  final String? deliveryHint;
  final String returnsLabel;
  final String replyTime;
  final String? logoUrl;
  final String? coverUrl;

  /// Admin-verified store (`verified` on SellerProfileResource). Gates every
  /// verified seal in the app.
  final bool verified;

  /// False while the seller has paused new orders (backend
  /// `is_accepting_orders`); checkout would be refused.
  final bool isAcceptingOrders;

  /// Weekly schedule; `hours.isSet` is false when the seller never set
  /// hours (always open, no schedule shown).
  final StoreHours hours;

  /// Next opening while closed (`opens_at`).
  final DateTime? opensAt;

  /// End of the current opening while open (`closes_at`).
  final DateTime? closesAt;

  final bool _openAtFetch;
  final bool _serverBlocked;

  /// The store's module (`food`, `grocery`, `pharmacy`, `shops`).
  final String module;

  /// The platform's own grocery store.
  final bool isOfficial;

  /// The aisles / menu sections this store sells in (store payload only).
  final List<SellerCategory> categories;

  /// The server's open/paused answer, rolled forward with the clock.
  StoreStatus get status => StoreStatus(
        name: name,
        isAcceptingOrders: isAcceptingOrders,
        openAtFetch: _openAtFetch,
        opensAt: opensAt,
        closesAt: closesAt,
        serverBlocked: _serverBlocked,
        freeDeliveryMin: freeDeliveryMin,
        minOrder: minOrder,
        acceptsScheduled: acceptsScheduled,
      );

  /// `is_open_now` (true when hours aren't set), re-checked against
  /// `closes_at` / `opens_at` so a long-open page doesn't go stale.
  bool get isOpenNow => status.isOpenNow;

  /// `can_order`: accepting orders and open right now.
  bool get canOrder => status.canOrder;

  factory Seller.fromJson(Map<String, dynamic> json) {
    final color = parseHexColor(json['brand_color'] as String?) ??
        const Color(0xFF2563EB);
    final soft = parseHexColor(json['brand_soft_color'] as String?) ??
        const Color(0xFFDBEAFE);

    final seller = Seller(
      id: json['slug'] as String? ?? json['id'] as String? ?? '',
      name: json['store_name'] as String? ?? json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      orders: json['orders'] as String? ?? '0',
      reviews: json['reviews'] as int? ?? 0,
      eta: json['eta'] as String? ?? '',
      badge: json['badge'] as String? ?? '',
      color: color,
      soft: soft,
      hoursLabel: json['hours_label'] as String? ?? '',
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      freeDeliveryMin: (json['free_delivery_min'] as num?)?.toDouble(),
      minOrder: (json['min_order_amount'] as num?)?.toDouble(),
      acceptsScheduled: json['accepts_scheduled_orders'] == true,
      priceLevel: (json['price_level'] as num?)?.toInt(),
      cuisines: [
        for (final c in json['cuisines'] as List? ?? const [])
          if (c is String && c.isNotEmpty) c,
      ],
      deliveryHint: json['delivery_hint'] as String?,
      returnsLabel: json['returns_label'] as String? ?? '',
      replyTime: json['reply_time'] as String? ?? '',
      logoUrl: resolveMediaUrl(json['logo_url'] as String?),
      coverUrl: resolveMediaUrl(json['cover_url'] as String?),
      verified: json['verified'] == true,
      isAcceptingOrders: json['is_accepting_orders'] != false,
      hours: StoreHours.fromJson(json['hours']),
      isOpenNow: json['is_open_now'] != false,
      opensAt: _parseDate(json['opens_at']),
      closesAt: _parseDate(json['closes_at']),
      canOrder: json['can_order'] is bool ? json['can_order'] as bool : null,
      module: json['module'] as String? ?? '',
      isOfficial: json['is_official'] == true,
      categories: json['categories'] is List
          ? (json['categories'] as List)
              .whereType<Map>()
              .map((c) => SellerCategory.fromJson(Map<String, dynamic>.from(c)))
              .where((c) => c.slug.isNotEmpty)
              .toList(growable: false)
          : const [],
    );
    StoreStatusRegistry.remember(seller.id, seller.status);
    StoreStatusRegistry.rememberLogo(seller.id, seller.logoUrl);

    return seller;
  }
  static int? _parseId(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime? _parseDate(Object? raw) =>
      raw is String && raw.isNotEmpty ? DateTime.tryParse(raw) : null;
}

/// One of a store's categories (`categories` on SellerProfileResource).
class SellerCategory {
  const SellerCategory({required this.slug, required this.name});

  final String slug;
  final String name;

  factory SellerCategory.fromJson(Map<String, dynamic> json) => SellerCategory(
        slug: json['slug'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}

/// Open stores first, keeping each group's existing order (closed and
/// paused stores stay listed — they can still be browsed).
List<Seller> openFirst(Iterable<Seller> sellers) {
  final open = <Seller>[];
  final unavailable = <Seller>[];
  for (final s in sellers) {
    (s.canOrder ? open : unavailable).add(s);
  }
  return [...open, ...unavailable];
}
