import 'dart:convert';

import 'package:rapidmart_screens/rapidmart_screens.dart' show CouponData;
import 'package:shared_preferences/shared_preferences.dart';

/// A voucher code the customer copied from a coupon_strip (spec P2.5),
/// waiting to be pre-filled at checkout.
class RememberedCoupon {
  const RememberedCoupon({
    required this.code,
    required this.savedAt,
    this.promotionId = 0,
    this.storeSlug,
    this.storeName,
    this.expiresAt,
    this.declinedShops = const {},
  });

  factory RememberedCoupon.fromCoupon(CouponData coupon, DateTime now) =>
      RememberedCoupon(
        code: coupon.code.trim().toUpperCase(),
        savedAt: now,
        promotionId: coupon.promotionId,
        storeSlug: _text(coupon.store?.slug),
        storeName: _text(coupon.store?.name),
        expiresAt: coupon.expiresAt,
      );

  static RememberedCoupon? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final code = _text(raw['code']);
    final savedAt = DateTime.tryParse(raw['saved_at'] as String? ?? '');
    if (code == null || savedAt == null) return null;
    final declined = raw['declined_shops'];
    return RememberedCoupon(
      code: code,
      savedAt: savedAt,
      promotionId: raw['promotion_id'] is int ? raw['promotion_id'] as int : 0,
      storeSlug: _text(raw['store_slug']),
      storeName: _text(raw['store_name']),
      expiresAt: DateTime.tryParse(raw['expires_at'] as String? ?? ''),
      declinedShops: declined is List
          ? {
              for (final s in declined)
                if (s is String) s
            }
          : const {},
    );
  }

  /// Upper-cased, as the cart stores promo codes.
  final String code;
  final DateTime savedAt;
  final int promotionId;

  /// Set for a store-specific coupon: it is only pre-filled in that store's
  /// basket. Null = any basket (the next checkout).
  final String? storeSlug;
  final String? storeName;
  final DateTime? expiresAt;

  /// Baskets whose checkout refused (or the customer removed) the code —
  /// it isn't pre-filled there again.
  final Set<String> declinedShops;

  Map<String, dynamic> toJson() => {
        'code': code,
        'saved_at': savedAt.toUtc().toIso8601String(),
        'promotion_id': promotionId,
        'store_slug': storeSlug,
        'store_name': storeName,
        'expires_at': expiresAt?.toUtc().toIso8601String(),
        'declined_shops': declinedShops.toList(),
      };

  bool isExpiredAt(DateTime now) {
    final expires = expiresAt;
    if (expires != null && !now.isBefore(expires)) return true;
    return now.difference(savedAt) > CouponMemory.maxAge;
  }

  /// Whether this coupon belongs in basket [shopId] (`food:<slug>`,
  /// `shop:<slug>`, `grocery:<slug>`).
  bool matchesShop(String shopId) {
    final store = storeSlug;
    if (store == null) return true;
    return CouponMemory.slugOf(shopId) == store;
  }

  RememberedCoupon copyWith({Set<String>? declinedShops}) => RememberedCoupon(
        code: code,
        savedAt: savedAt,
        promotionId: promotionId,
        storeSlug: storeSlug,
        storeName: storeName,
        expiresAt: expiresAt,
        declinedShops: declinedShops ?? this.declinedShops,
      );

  static String? _text(Object? v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;
}

/// Remembers the last coupon code copied from a coupon_strip so checkout
/// can pre-fill its promo field (spec P2.11):
///
/// - a store coupon pre-fills only that store's basket; any other coupon
///   pre-fills the next checkout;
/// - it is forgotten once the server accepts it in a quote, when it expires
///   (its `expires_at`, else after [maxAge]), or when another code is copied;
/// - a basket that refused it (or where the customer removed it) is not
///   pre-filled again, but other baskets still are.
///
/// Persisted in SharedPreferences so copying a code and checking out later
/// (after the app was killed) still works.
class CouponMemory {
  CouponMemory(this._prefs, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  static const _key = 'screen_copied_coupon_v1';

  /// A copied code without an expiry is kept this long.
  static const maxAge = Duration(days: 7);

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  /// The basket slug of a cart shop id (`food:kaiso` → `kaiso`).
  static String slugOf(String shopId) {
    final i = shopId.indexOf(':');
    return i < 0 ? shopId : shopId.substring(i + 1);
  }

  /// The remembered coupon, or null (an expired one is dropped).
  RememberedCoupon? get current {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    RememberedCoupon? coupon;
    try {
      coupon = RememberedCoupon.fromJson(jsonDecode(raw));
    } catch (_) {}
    if (coupon == null || coupon.isExpiredAt(_now())) {
      clear();
      return null;
    }
    return coupon;
  }

  /// Copy tapped: remember [coupon], replacing any earlier one.
  RememberedCoupon? remember(CouponData coupon) {
    final remembered = RememberedCoupon.fromCoupon(coupon, _now());
    if (remembered.code.isEmpty || remembered.isExpiredAt(_now())) return null;
    _write(remembered);
    return remembered;
  }

  /// The code to pre-fill in basket [shopId]'s checkout, or null.
  String? codeForCheckout(String shopId) {
    final coupon = current;
    if (coupon == null) return null;
    if (!coupon.matchesShop(shopId)) return null;
    if (coupon.declinedShops.contains(shopId)) return null;
    return coupon.code;
  }

  /// The server accepted [code] in a quote: it is in the basket now.
  void markApplied(String code) {
    final coupon = current;
    if (coupon != null && coupon.code == code.trim().toUpperCase()) clear();
  }

  /// Basket [shopId] refused [code] (or the customer removed it there).
  void markDeclined(String shopId, String code) {
    final coupon = current;
    if (coupon == null || coupon.code != code.trim().toUpperCase()) return;
    _write(coupon.copyWith(declinedShops: {...coupon.declinedShops, shopId}));
  }

  void clear() => _prefs.remove(_key);

  void _write(RememberedCoupon coupon) =>
      _prefs.setString(_key, jsonEncode(coupon.toJson()));
}
