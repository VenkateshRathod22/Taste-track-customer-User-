import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_media.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/add_to_cart.dart' as cart_add;
import '../../cart/add_to_cart.dart' show basketFor;
import '../../cart/screens/cart_screen.dart' show ShopCartDetailScreen;
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/address_picker_sheet.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/store_status.dart';
import '../../sellers/widgets/store_availability_banner.dart';
import '../data/ad_events.dart';
import '../data/coupon_memory.dart';
import '../data/screen_dismissals.dart';
import '../data/screen_events_batcher.dart';
import '../data/screen_repository.dart';
import 'app_screen_navigator.dart';
import 'screen_action_router.dart';
import '../../engagement/data/favourites_controller.dart';
import '../../engagement/widgets/favourite_button.dart';

/// The customer app's [ScreenHost]: routes actions through AppNav, reads and
/// writes the CartController baskets, persists announcement dismissals and
/// batches analytics.
///
/// It is a [ChangeNotifier] and serves as [changes]: cart, address and
/// dismissal changes rebuild the steppers, header and free-delivery bar.
class CustomerScreenHost extends ScreenHost with ChangeNotifier {
  CustomerScreenHost({
    required this.screenKey,
    required ScreenRepository repository,
    required ScreenStrings strings,
    ScreenEventsBatcher? events,
    ScreenDismissals? dismissals,
    CouponMemory? coupons,
    ScreenNavigator navigator = const AppScreenNavigator(),
    this.module,
    this.onToast,
    bool listenToApp = true,
  })  : _repository = repository,
        _strings = strings,
        _events = events,
        _dismissals = dismissals,
        _coupons = coupons,
        router = ScreenActionRouter(
          navigator: navigator,
          screenKey: screenKey,
          // White-label: the bootstrap names the official grocery store.
          officialGrocerySlug: CartController.officialGrocerySlug,
        ) {
    if (listenToApp) _listen();
  }

  final String screenKey;

  /// The module this screen belongs to when the key doesn't say
  /// (`category.*` opened from a module).
  final String? module;
  final ScreenActionRouter router;
  final ScreenRepository _repository;
  final ScreenEventsBatcher? _events;
  final ScreenDismissals? _dismissals;
  final CouponMemory? _coupons;

  /// Shows a short message; defaults to a bottom snackbar (tests record).
  final ValueChanged<String>? onToast;
  final Set<String> _sessionDismissed = {};
  final List<Worker> _workers = [];
  ScreenStrings _strings;

  /// The screen's module: `module.grocery` → grocery, else [module].
  String? get screenModule =>
      screenKey.startsWith('module.') ? screenKey.substring(7) : module;

  set strings(ScreenStrings value) => _strings = value;

  @override
  ScreenStrings get strings => _strings;

  @override
  Listenable get changes => this;

  CartController? get _cart =>
      Get.isRegistered<CartController>() ? Get.find<CartController>() : null;

  void _listen() {
    final cart = _cart;
    if (cart != null) _workers.add(ever(cart.carts, (_) => _notify()));
    if (Get.isRegistered<HomeController>()) {
      _workers.add(
          ever(Get.find<HomeController>().deliveryLabel, (_) => _notify()));
    }
    final favourites = FavouritesController.maybe;
    if (favourites != null) {
      _workers.add(ever(favourites.productIds, (_) => _notify()));
      _workers.add(ever(favourites.loaded, (_) => _notify()));
    }
  }

  // ── favourites (docs/ENGAGEMENT.md) ─────────────────────────────────────

  /// Hearts show for a signed-in customer once their saved ids are known.
  @override
  bool? isFavouriteProduct(ProductCardData product) {
    final favourites = FavouritesController.maybe;
    if (favourites == null || !favourites.signedIn || product.id <= 0) {
      return null;
    }
    favourites.ensureLoaded();
    return favourites.isProduct(product.id);
  }

  @override
  void toggleFavouriteProduct(ProductCardData product) =>
      toggleFavourite(null, productId: product.id);

  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final worker in _workers) {
      worker.dispose();
    }
    _workers.clear();
    super.dispose();
  }

  // ── navigation ──────────────────────────────────────────────────────────

  /// Finds a section on the current screen by uid (set by ScreenPage).
  ResolvedSection? Function(String uid)? sectionLookup;

  @override
  void onAction(ScreenAction action, {ResolvedSection? section}) =>
      router.route(action, section: section, lookup: sectionLookup);

  @override
  void onSearchTap(String? placeholder) {
    final key = screenKey;
    if (key == 'module.food') return AppNav.openFoodSearch();
    if (key == 'module.grocery') return AppNav.openSearch(official: true);
    if (key == 'module.pharmacy') {
      return AppNav.openSearch(category: 'pharmacy');
    }
    if (key.startsWith('category.')) {
      return AppNav.openSearch(
        category: key.substring(9),
        official: module == 'grocery',
      );
    }
    AppNav.openSearch();
  }

  @override
  void onAddressTap() => AddressPickerSheet.show();

  @override
  String? deliveryAddressLabel() {
    String? label;
    if (Get.isRegistered<HomeController>()) {
      label = Get.find<HomeController>().deliveryLabel.value;
    } else if (Get.isRegistered<SessionStore>()) {
      label = Get.find<SessionStore>().deliveryLabel;
    }
    label = label?.trim();
    return label == null || label.isEmpty ? null : label;
  }

  // ── data ────────────────────────────────────────────────────────────────

  @override
  Future<ResolvedSection?> loadSection(String uid) async {
    final section = await _repository.loadSection(screenKey, uid);
    if (section != null) rememberStoreStatuses([section]);
    return section;
  }

  @override
  Future<ScreenItemsPage?> loadMoreItems(
      String sectionUid, int page, String? chip) async {
    final result = await _repository.loadItems(screenKey, sectionUid,
        page: page, chip: chip);
    if (result != null) rememberPageStatuses(result);
    return result;
  }

  // ── cart ────────────────────────────────────────────────────────────────

  static bool isOfficial(ProductCardData product) {
    final official = CartController.officialGrocerySlug;
    return product.official ||
        (official != null && product.seller.slug == official);
  }

  /// The basket a product's line lives in (the shared [basketFor] rule),
  /// or null without a store.
  static String? shopIdFor(ProductCardData product) => basketFor(
        sellerSlug: product.seller.slug,
        module: product.seller.module,
        official: isOfficial(product),
      )?.shopId;

  /// The catalog model the existing cart helpers take.
  static SearchProduct toSearchProduct(ProductCardData product) {
    final official = isOfficial(product);
    return SearchProduct(
      id: product.id,
      title: product.title,
      seller: product.seller.name,
      sellerSlug: product.seller.slug.isEmpty ? null : product.seller.slug,
      sellerModule:
          product.seller.module.isEmpty ? null : product.seller.module,
      price: product.priceLabel,
      compare: product.compareLabel,
      discount: product.discountLabel,
      rating: product.rating,
      reviews: 0,
      inStock: product.inStock,
      stockQty: product.stockQty,
      hasOptions: product.hasOptions,
      official: official,
      imageUrl: resolveMediaUrl(product.imageUrl),
      priceValue: product.price > 0 ? product.price : null,
      // The official-store helper files `categoryLabel` as the line's unit.
      categoryLabel: official ? product.unit : null,
      requiresPrescription: product.requiresPrescription,
      packSize: product.unit,
    );
  }

  @override
  int cartQuantity(ProductCardData product) {
    final cart = _cart;
    final shopId = shopIdFor(product);
    if (cart == null || shopId == null) return 0;
    // Lines differ by options; the stepper shows them combined.
    return cart.productQty(shopId, product.id);
  }

  @override
  void addToCart(ProductCardData product) {
    if (_cart == null) return;
    final slug = product.seller.slug;
    if (StoreAvailabilityBanner.blockIfKnownUnavailable(slug)) return;
    if (!product.seller.canOrder && !product.seller.canSchedule) {
      StoreAvailabilityBanner.blockIfStatusUnavailable(
        StoreStatusRegistry.of(slug) ??
            StoreStatus(name: product.seller.name, isAcceptingOrders: false),
      );
      return;
    }
    // The shared rules: stock cap, option sheet for dishes / products
    // with options, product page for unpriced items.
    cart_add.addToCart(toSearchProduct(product), silent: true);
  }

  @override
  void changeCartQuantity(ProductCardData product, int delta) {
    final cart = _cart;
    final shopId = shopIdFor(product);
    if (cart == null || shopId == null || delta == 0) return;
    if (delta > 0) {
      // Through the shared path: stock caps, and products with options
      // open the sheet (a new size is a new line).
      addToCart(product);
      return;
    }
    for (var i = 0; i < delta.abs(); i++) {
      cart.decrementAnyByProductId(shopId, product.id);
    }
  }

  /// free_delivery_progress: free delivery is per store, so the bar tracks
  /// one basket — the official grocery basket on grocery screens (the only
  /// screens the server sends a threshold for by default), otherwise the
  /// customer's largest basket. Null (hidden) when that basket is empty.
  @override
  double? cartSubtotal() {
    final subtotal = _basket()?.subtotal ?? 0;
    return subtotal > 0 ? subtotal : null;
  }

  /// The basket free_delivery_progress and the basket_bar describe.
  ShopCart? _basket() {
    final cart = _cart;
    if (cart == null) return null;
    if (screenModule == 'grocery') return cart.officialGroceryCart;
    ShopCart? best;
    for (final basket in cart.carts) {
      if (basket.subtotal > (best?.subtotal ?? 0)) best = basket;
    }
    return best;
  }

  // ── basket bar (spec P3.9) ──────────────────────────────────────────────

  @override
  BasketSummary? basketSummary() {
    final basket = _basket();
    if (basket == null || basket.itemCount <= 0) return null;
    return BasketSummary(
      itemCount: basket.itemCount,
      subtotal: basket.subtotal,
      subtotalLabel: formatMoney(basket.subtotal),
    );
  }

  /// Opens that basket — to add or edit, then check out from there.
  @override
  void onBasketTap() {
    final basket = _basket();
    if (basket == null) return;
    Get.to(() => ShopCartDetailScreen(shopId: basket.shopId));
  }

  // ── coupons (P2.5) ──────────────────────────────────────────────────────

  /// "Copy code" on a coupon_strip card: clipboard, toast, and remember the
  /// code so checkout pre-fills it ([CouponMemory]).
  @override
  void copyCoupon(CouponData coupon) {
    final code = coupon.code.trim();
    if (code.isEmpty) return;
    Clipboard.setData(ClipboardData(text: code)).catchError((Object e) {
      debugPrint('could not copy coupon: $e');
    });
    final remembered = _coupons?.remember(coupon);
    final strings = l10n;
    final storeName = remembered?.storeName ?? coupon.store?.name.trim();
    final message = storeName != null && storeName.isNotEmpty
        ? strings.screenCouponCopiedStore(code, storeName)
        : strings.screenCouponCopied(code);
    final toast = onToast;
    if (toast != null) return toast(message);
    RapidToast.success(message);
  }

  // ── misc ────────────────────────────────────────────────────────────────

  @override
  bool isDismissed(String key) =>
      _sessionDismissed.contains(key) || (_dismissals?.contains(key) ?? false);

  @override
  void dismiss(String key) {
    _sessionDismissed.add(key);
    _dismissals?.add(key);
    _notify();
  }

  /// Sections of the bundled offline defaults (`bundled_*`) are not on any
  /// published version, so they are not reported.
  @override
  void track(ScreenEvent event) {
    if (event.section.startsWith('bundled_')) return;
    _events?.add(event);
  }

  @override
  void trackAd(int adId, ScreenEventType type) =>
      AdEvents.instance.add(adId, type);

  @override
  void onUnknownSection(String type) =>
      debugPrint('screen $screenKey: skipped unknown section type "$type"');

  @override
  String formatMoney(double amount) => Money.format(amount);

  @override
  Widget? moduleImage(String module, {required double size}) {
    const known = {'food', 'grocery', 'pharmacy', 'shops', 'parcel'};
    if (!known.contains(module)) return null;
    return Image.asset(
      'assets/images/category_$module.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
  }

  @override
  ImageProvider imageProvider(String url) =>
      NetworkImage(resolveMediaUrl(url) ?? url);

  // ── store status ────────────────────────────────────────────────────────

  /// Feeds store open/paused state from the payload into
  /// [StoreStatusRegistry], so add-to-cart elsewhere (search, product page)
  /// and the cart know a store is closed.
  static void rememberStoreStatuses(Iterable<ResolvedSection> sections) {
    for (final section in sections) {
      switch (section.data) {
        case StoreRailData(:final items):
          _rememberStores(items);
        case StoreListData(:final items):
          _rememberStores(items);
        case OrderAgainData(:final stores, :final products):
          _rememberStores(stores);
          _rememberProducts(products);
        case ProductRailData(:final items):
          _rememberProducts(items);
        default:
          break;
      }
    }
  }

  static void rememberPageStatuses(ScreenItemsPage page) {
    _rememberStores(page.stores);
    _rememberProducts(page.products);
  }

  static void _rememberStores(List<StoreCardData> stores) {
    for (final store in stores) {
      if (store.slug.isEmpty) continue;
      StoreStatusRegistry.rememberLogo(
          store.slug, resolveMediaUrl(store.logoUrl));
      StoreStatusRegistry.rememberPartial(
        store.slug,
        StoreStatus(
          name: store.name,
          isAcceptingOrders: !store.isPaused,
          openAtFetch: store.isOpenNow,
          acceptsScheduled: store.canSchedule,
        ),
      );
    }
  }

  /// A product card only says whether its store can order; it never
  /// overrides a fuller status already known.
  static void _rememberProducts(List<ProductCardData> products) {
    for (final product in products) {
      final slug = product.seller.slug;
      StoreStatusRegistry.rememberLogo(
          slug, resolveMediaUrl(product.seller.logoUrl));
      // The basket bars need the store's minimum before its page is seen.
      StoreStatusRegistry.rememberMinOrder(
          slug, product.seller.name, product.seller.minOrder);
      if (slug.isEmpty || StoreStatusRegistry.of(slug) != null) continue;
      if (product.seller.canOrder) continue;
      StoreStatusRegistry.remember(
        slug,
        // Closed but schedulable reads as closed-yet-orderable, not blocked.
        product.seller.canSchedule
            ? StoreStatus(
                name: product.seller.name,
                openAtFetch: false,
                acceptsScheduled: true)
            : StoreStatus(name: product.seller.name, serverBlocked: true),
      );
    }
  }
}
