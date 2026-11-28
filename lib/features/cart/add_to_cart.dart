import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../core/i18n/l10n.dart';
import '../../core/navigation/app_nav.dart';
import '../search/data/search_products.dart';
import '../sellers/widgets/store_availability_banner.dart';
import 'controllers/cart_controller.dart';

/// Which basket a store's products go into.
class BasketRef {
  const BasketRef(this.kind, this.slug);

  final ShopKind kind;
  final String slug;

  String get shopId => ShopCart.idFor(kind, slug);

  @override
  bool operator ==(Object other) =>
      other is BasketRef && other.kind == kind && other.slug == slug;

  @override
  int get hashCode => Object.hash(kind, slug);

  @override
  String toString() => shopId;
}

/// The one rule for basket ids, used by every add path so a store never
/// ends up split across two baskets (two checkouts, two delivery fees):
///  - the official grocery store → `grocery:<slug>`;
///  - a food store (restaurant) → `food:<slug>`;
///  - every other store, including non-official grocers → `shop:<slug>`.
///
/// Null when the product carries no store.
BasketRef? basketFor({
  required String? sellerSlug,
  String? module,
  bool official = false,
}) {
  final slug = sellerSlug?.trim() ?? '';
  if (slug.isEmpty) return null;
  final officialSlug = CartController.officialGrocerySlug;
  final isOfficial = official || (officialSlug != null && slug == officialSlug);
  if (module == 'food') return BasketRef(ShopKind.food, slug);
  if (isOfficial) return BasketRef(ShopKind.grocery, slug);
  return BasketRef(ShopKind.shop, slug);
}

/// [basketFor] for a catalog product.
BasketRef? basketForProduct(SearchProduct product) => basketFor(
      sellerSlug: product.sellerSlug,
      module: product.sellerModule,
      official: product.official,
    );

/// Anything with option groups (sizes, add-ons) is added through the option
/// sheet, never straight from a card. A dish whose payload doesn't say goes
/// to the sheet too — dishes usually have options.
bool needsOptionSheet(SearchProduct product) =>
    product.hasOptions == true ||
    (product.sellerModule == 'food' && product.hasOptions == null);

/// Opens the right product page: a restaurant dish opens its option sheet,
/// the official grocery store has its own page, everything else the
/// generic one.
void openProductPage(SearchProduct product) {
  if (product.sellerModule == 'food') {
    AppNav.toDishCustomize('${product.id}');
  } else if (product.official) {
    AppNav.toGroceryProduct('${product.id}');
  } else {
    AppNav.toProduct('${product.id}');
  }
}

enum AddToCartOutcome {
  /// Added to its basket.
  added,

  /// Options must be picked first; the option sheet was opened.
  needsOptions,

  /// It couldn't be added from here (no price/store); its page was opened.
  openedProduct,

  /// Refused with a message: out of stock, the stock cap, or the store is
  /// closed / paused.
  blocked,
}

/// The single "add to cart" entry point for catalog cards (search, store
/// pages, promotions, similar items, grocery aisles, frequently bought
/// together, Screen Builder sections).
///
/// It normalises the basket id ([basketFor]), refuses out-of-stock items, a
/// tracked stock cap (counting what's already in the basket) and stores the
/// app knows are closed or paused, and sends food dishes / products with
/// option groups to the option sheet.
AddToCartOutcome addToCart(
  SearchProduct product, {
  int qty = 1,
  bool silent = false,
}) {
  if (!product.inStock) {
    _snack(l10n.productOutOfStock, l10n.cartItemOutOfStock(product.title));
    return AddToCartOutcome.blocked;
  }
  if (StoreAvailabilityBanner.blockIfKnownUnavailable(product.sellerSlug)) {
    return AddToCartOutcome.blocked;
  }
  if (needsOptionSheet(product)) {
    AppNav.toDishCustomize('${product.id}');
    return AddToCartOutcome.needsOptions;
  }

  final price = product.priceValue;
  final basket = basketForProduct(product);
  if (price == null || basket == null) {
    openProductPage(product);
    return AddToCartOutcome.openedProduct;
  }

  final cart = Get.find<CartController>();
  var addQty = qty < 1 ? 1 : qty;
  final left = cart.remainingStock(basket.shopId, product.id, product.stockQty);
  if (left != null && left < addQty) {
    _snack(
      l10n.optStockLimitTitle,
      l10n.optStockOnlyLeft(product.stockQty ?? 0, product.title),
    );
    if (left <= 0) return AddToCartOutcome.blocked;
    addQty = left;
  }

  cart.addItem(
    shopId: basket.shopId,
    shopKind: basket.kind,
    shopName: product.seller,
    productId: product.id,
    title: product.title,
    price: price,
    qty: addQty,
    imageUrl: product.imageUrl,
    unit: product.packSize ?? product.categoryLabel ?? '',
    requiresPrescription: product.requiresPrescription,
    stockQty: product.stockQty,
  );

  if (!silent) {
    RapidToast.success(
      product.title,
      title: l10n.cartAddedTitle,
      actionLabel: l10n.cartViewCart,
      onAction: AppNav.toCart,
    );
  }
  return AddToCartOutcome.added;
}

/// The in-card stepper's "−": takes one off the product's basket line.
void removeOneFromCart(SearchProduct product) {
  final basket = basketForProduct(product);
  if (basket == null) return;
  Get.find<CartController>().decrementAnyByProductId(basket.shopId, product.id);
}

/// Units of [product] in its basket (every line), for in-card steppers.
int cartQtyFor(SearchProduct product) {
  final basket = basketForProduct(product);
  if (basket == null) return 0;
  return Get.find<CartController>().productQty(basket.shopId, product.id);
}

void _snack(String title, String body) {
  if (Get.key.currentContext == null) return;
  RapidToast.warning(body, title: title);
}
