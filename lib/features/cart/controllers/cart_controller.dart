import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/product_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../sellers/data/store_status.dart';
import '../models/cart_item.dart';
import '../models/shop_cart.dart';
import 'cart_refresh.dart';

export '../models/cart_item.dart';
export '../models/shop_cart.dart';
export 'cart_refresh.dart' show CartLineIssue, CartLineIssueKind;

/// Holds one basket per shop the customer currently has items from —
/// grocery, any number of restaurants, any number of seller shops — so
/// adding to a new shop never clears what's already in another one.
/// Each [ShopCart] checks out independently as its own order.
class CartController extends GetxController {
  /// Preset tip chips, in whole currency units. No preset is selected by
  /// default — the tip starts at zero until the customer picks one.
  static const tipOptions = [1.0, 2.0, 3.0];

  /// Upper bound the backend accepts for a tip (`tip` max:1000).
  static const maxTip = 1000.0;

  /// The platform's own grocery store (bootstrap
  /// `links.official_grocery_slug`) — never hard-coded: white-label builds
  /// name their own. Null until the bootstrap says; products and store
  /// actions can still mark themselves official.
  static String? get officialGrocerySlug =>
      debugOfficialGrocerySlug ??
      (Get.isRegistered<AppConfigController>()
          ? Get.find<AppConfigController>().bootstrap?.links.officialGrocerySlug
          : null);

  /// Tests: stands in for the bootstrap's slug.
  @visibleForTesting
  static String? debugOfficialGrocerySlug;

  /// The official grocery store's basket. Only that store gets the
  /// [ShopKind.grocery] basket (see `basketFor`), so this needs no slug.
  ShopCart? get officialGroceryCart =>
      carts.firstWhereOrNull((c) => c.kind == ShopKind.grocery);

  /// Most of one line (and of one product across lines) the cart, the
  /// steppers, the dish sheet and the product page allow — the backend's
  /// `items.*.qty` max.
  static const maxLineQty = 99;

  final carts = <ShopCart>[].obs;

  /// Problems the last refresh found, keyed by `shopId|lineKey`: the item
  /// is gone, sold out, an option is no longer available, or less stock
  /// is left than the line asks for.
  final lineIssues = <String, CartLineIssue>{}.obs;

  /// True while a refresh is talking to the server.
  final isRefreshing = false.obs;

  static const _storageKey = 'carts_state_v1';
  SharedPreferences? _prefs;

  final _ready = Completer<void>();

  /// Completes once the saved carts have been read back.
  Future<void> get ready => _ready.future;

  DateTime? _lastRefresh;
  static const _refreshEvery = Duration(seconds: 30);

  @override
  void onInit() {
    super.onInit();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      var restored = <ShopCart>[];
      if (raw != null) {
        try {
          final decoded = jsonDecode(raw) as List<dynamic>;
          restored = decoded
              .map((e) => ShopCart.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {
          // Corrupt or pre-multi-cart payload — drop it and start fresh.
          await prefs.remove(_storageKey);
        }
      }

      // Anything added while the saved carts were still loading is kept
      // on top of them instead of being overwritten.
      final addedMeanwhile = carts.toList();
      carts.assignAll(restored);
      for (final cart in addedMeanwhile) {
        final target = cartFor(cart.shopId);
        if (target == null) {
          carts.add(cart);
          continue;
        }
        for (final item in cart.items) {
          _mergeLine(target, item);
        }
      }

      _prefs = prefs;
      if (addedMeanwhile.isNotEmpty) _persist();
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }

    // Prices, stock and store hours may have changed since the app last ran.
    if (carts.isNotEmpty) unawaited(refreshFromServer(force: true));
  }

  void _mergeLine(ShopCart cart, CartItem item) {
    final index = cart.items.indexWhere((entry) => entry.matches(item));
    if (index >= 0) {
      final current = cart.items[index];
      cart.items[index] = current.copyWith(
        qty: (current.qty + item.qty).clamp(1, maxLineQty),
      );
    } else {
      cart.items.add(item);
    }
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _storageKey,
      jsonEncode(carts.map((cart) => cart.toJson()).toList()),
    );
  }

  ShopCart? cartFor(String shopId) =>
      carts.firstWhereOrNull((cart) => cart.shopId == shopId);

  ShopCart _ensureCart({
    required String shopId,
    required ShopKind kind,
    required String shopName,
    String shopEta = '',
    String? shopImage,
  }) {
    // Add-to-cart paths only hold a product; the store's logo comes from
    // the last seller payload that carried it.
    if (shopImage == null || shopImage.isEmpty) {
      shopImage =
          StoreStatusRegistry.logoOf(shopId.substring(kind.name.length + 1));
    }
    final existing = cartFor(shopId);
    if (existing != null) {
      if (shopName.trim().isNotEmpty) existing.shopName = shopName.trim();
      if (shopEta.trim().isNotEmpty) existing.shopEta = shopEta.trim();
      if (shopImage != null && shopImage.isNotEmpty) {
        existing.shopImage = shopImage;
      }
      return existing;
    }
    final created = ShopCart(
      shopId: shopId,
      kind: kind,
      shopName: shopName.trim(),
      shopEta: shopEta.trim(),
      shopImage: shopImage,
    );
    carts.add(created);
    return created;
  }

  /// Adds [qty] of a product to the [shopId] basket (created on first add).
  /// Same [productId] + [variantKey] + [optionIds] merges quantities.
  void addItem({
    required String shopId,
    required ShopKind shopKind,
    required String shopName,
    String shopEta = '',
    String? shopImage,
    required int productId,
    required String title,
    required double price,
    int qty = 1,
    String? imageUrl,
    String unit = '',
    String variantKey = '',
    String? variantLabel,
    List<int> optionIds = const [],
    String? notes,
    bool requiresPrescription = false,
    int? stockQty,
  }) {
    final cart = _ensureCart(
      shopId: shopId,
      kind: shopKind,
      shopName: shopName,
      shopEta: shopEta,
      shopImage: shopImage,
    );

    final nextQty = qty.clamp(1, maxLineQty);
    final candidate = CartItem(
      productId: productId,
      title: title,
      price: price,
      qty: nextQty,
      imageUrl: imageUrl,
      unit: unit,
      variantKey: variantKey.trim(),
      variantLabel:
          variantLabel?.trim().isEmpty == true ? null : variantLabel?.trim(),
      optionIds: optionIds,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      requiresPrescription: requiresPrescription,
      stockQty: stockQty,
    );

    _mergeLine(cart, candidate);
    // Every line of the product shares one stock count.
    if (stockQty != null) _syncStock(cart, productId, stockQty);
    lineIssues.remove('$shopId|${candidate.lineKey}');

    carts.refresh();
    _persist();
  }

  void _syncStock(ShopCart cart, int productId, int? stockQty) {
    for (var i = 0; i < cart.items.length; i++) {
      final item = cart.items[i];
      if (item.productId != productId) continue;
      cart.items[i] = stockQty == null
          ? item.copyWith(clearStock: true)
          : item.copyWith(stockQty: stockQty);
    }
  }

  /// Units of [productId] across every line of [shopId]'s basket.
  int productQty(String shopId, int productId) {
    var total = 0;
    for (final item in cartFor(shopId)?.items ?? const <CartItem>[]) {
      if (item.productId == productId) total += item.qty;
    }
    return total;
  }

  /// How many more units of [productId] fit in [shopId]'s basket given
  /// tracked [stockQty] (falls back to what the basket last saw); null
  /// when the stock isn't tracked — only [maxLineQty] applies then.
  int? remainingStock(String shopId, int productId, int? stockQty) {
    final known = stockQty ??
        cartFor(shopId)
            ?.items
            .firstWhereOrNull((item) => item.productId == productId)
            ?.stockQty;
    if (known == null) return null;
    final left = known - productQty(shopId, productId);
    return left < 0 ? 0 : left;
  }

  /// Changes [item]'s quantity by [delta] within the [shopId] basket.
  /// Removing the last item drops the whole shop basket from [carts].
  void changeQty(String shopId, CartItem item, int delta) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    final index = cart.items.indexWhere((entry) => entry.matches(item));
    if (index < 0) return;

    final line = cart.items[index];
    if (delta > 0) {
      final left = remainingStock(shopId, line.productId, line.stockQty);
      if (left != null && left <= 0) return;
    }
    final qty = (line.qty + delta).clamp(0, maxLineQty);
    if (qty == 0) {
      lineIssues.remove('$shopId|${line.lineKey}');
      cart.items.removeAt(index);
      if (cart.items.isEmpty) {
        carts.remove(cart);
      }
    } else {
      cart.items[index] = cart.items[index].copyWith(qty: qty);
    }

    carts.refresh();
    _persist();
  }

  /// Cart quantity for [productId] (+ optional [variantKey]/[optionIds]) in
  /// the [shopId] basket, or 0.
  int qtyFor(
    String shopId,
    int productId, {
    String variantKey = '',
    List<int> optionIds = const [],
  }) {
    final cart = cartFor(shopId);
    if (cart == null) return 0;
    final probe = CartItem(
      productId: productId,
      title: '',
      price: 0,
      qty: 0,
      variantKey: variantKey,
      optionIds: optionIds,
    );
    for (final item in cart.items) {
      if (item.matches(probe)) return item.qty;
    }
    return 0;
  }

  /// Increments *any* existing line for [productId] in [shopId]'s basket,
  /// regardless of variant/options — used by menu tiles whose inline
  /// stepper shows one combined quantity across every customization of a
  /// dish (see RestaurantController.qtyFor). Only reachable once a line
  /// already exists, since a fresh add always goes through the dish
  /// customize flow first.
  void incrementAnyByProductId(String shopId, int productId) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    final index =
        cart.items.indexWhere((entry) => entry.productId == productId);
    if (index < 0) return;
    changeQty(shopId, cart.items[index], 1);
  }

  /// Decrements *any* existing line for [productId], regardless of
  /// variant/options — the decrement counterpart to
  /// [incrementAnyByProductId]. Fixes the inline stepper's minus button
  /// being a no-op for dishes added with a specific customization, since
  /// it used to probe only for a line with no variant/options at all.
  void decrementAnyByProductId(String shopId, int productId) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    final index =
        cart.items.indexWhere((entry) => entry.productId == productId);
    if (index < 0) return;
    changeQty(shopId, cart.items[index], -1);
  }

  void changeQtyByProductId(
    String shopId,
    int productId,
    int delta, {
    String variantKey = '',
    List<int> optionIds = const [],
  }) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    final probe = CartItem(
      productId: productId,
      title: '',
      price: 0,
      qty: 0,
      variantKey: variantKey,
      optionIds: optionIds,
    );
    final index = cart.items.indexWhere((entry) => entry.matches(probe));
    if (index < 0) return;
    changeQty(shopId, cart.items[index], delta);
  }

  /// Remembers the code the customer typed. It is not validated here —
  /// checkout sends it to POST /api/orders/quote, which decides.
  void applyPromo(String shopId, String code) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    final normalized = code.trim().toUpperCase();
    cart.appliedPromoCode.value = normalized.isEmpty ? null : normalized;
    carts.refresh();
    _persist();
  }

  void removePromo(String shopId) {
    cartFor(shopId)?.appliedPromoCode.value = null;
    carts.refresh();
    _persist();
  }

  void setTip(String shopId, double amount) {
    cartFor(shopId)?.tipAmount.value = amount.clamp(0, maxTip).toDouble();
    carts.refresh();
    _persist();
  }

  void clearShop(String shopId) {
    final cart = cartFor(shopId);
    if (cart == null) return;
    carts.remove(cart);
    lineIssues.removeWhere((key, _) => key.startsWith('$shopId|'));
    _persist();
  }

  void clearAll() {
    carts.clear();
    lineIssues.clear();
    _persist();
  }

  /// Issue the last refresh found for [item] in [shopId]'s basket.
  CartLineIssue? issueFor(String shopId, CartItem item) =>
      lineIssues['$shopId|${item.lineKey}'];

  /// True when a basket has a line that can't be ordered as it stands.
  bool hasBlockingIssues(String shopId) => lineIssues.entries
      .any((e) => e.key.startsWith('$shopId|') && e.value.blocksCheckout);

  /// Re-reads every cart product from the server (`GET /api/products?ids=
  /// …&with_options=1`): current prices (base + option deltas), stock and
  /// availability, and — through the products' seller blocks — each
  /// store's open / paused state and free-delivery threshold. Runs on
  /// restore and whenever the cart is opened (at most every 30 s unless
  /// [force]d). Failures keep the cart as it is; checkout re-quotes anyway.
  Future<void> refreshFromServer({bool force = false}) async {
    if (carts.isEmpty || isRefreshing.value) return;
    final last = _lastRefresh;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < _refreshEvery) {
      return;
    }
    if (!Get.isRegistered<ProductRepository>()) return;

    final ids = <int>{
      for (final cart in carts)
        for (final item in cart.items) item.productId,
    }.toList(growable: false);
    if (ids.isEmpty) return;

    isRefreshing.value = true;
    try {
      final details = <int, ProductDetail>{};
      // The products endpoint takes at most 100 ids per request.
      for (var i = 0; i < ids.length; i += 100) {
        final chunk = ids.sublist(i, (i + 100).clamp(0, ids.length));
        final found =
            await Get.find<ProductRepository>().fetchDetailsByIds(chunk);
        for (final detail in found) {
          details[detail.summary.id] = detail;
        }
      }
      applyRefresh(details);
      _lastRefresh = DateTime.now();
    } catch (_) {
      // Offline or server error: keep what we have.
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Applies fresh product data to every line (see [CartRefresh]). Public
  /// for tests.
  void applyRefresh(Map<int, ProductDetail> details) {
    final issues = <String, CartLineIssue>{};
    for (final cart in carts) {
      for (var i = 0; i < cart.items.length; i++) {
        final item = cart.items[i];
        final result = CartRefresh.line(item, details[item.productId],
            productQtyInBasket: productQty(cart.shopId, item.productId));
        cart.items[i] = result.item;
        if (result.issue != null) {
          issues['${cart.shopId}|${item.lineKey}'] = result.issue!;
        }
      }
    }
    lineIssues.assignAll(issues);
    carts.refresh();
    _persist();
  }
}
