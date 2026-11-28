import 'dart:async';

import 'package:get/get.dart';

import '../../../core/catalog/restaurant_repository.dart';
import '../../cart/add_to_cart.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/sellers.dart';
import '../../sellers/widgets/store_availability_banner.dart';

/// One heading of the continuous menu and the dishes under it.
class MenuSection {
  const MenuSection(
      {required this.slug, required this.name, required this.items});

  final String slug;
  final String name;
  final List<SearchProduct> items;
}

class RestaurantController extends GetxController {
  /// [restaurantId] is captured once at construction: reading
  /// `Get.parameters` later would pick up whichever route is on top.
  RestaurantController({String? restaurantId})
      : id = restaurantId ?? Get.parameters['id'] ?? '';

  final String id;

  static const _perPage = 40;

  /// The full menu loads in pages this big, one after another, so the page
  /// can show one continuous menu with scroll-following tabs.
  static const _menuPerPage = 100;

  /// Safety cap on full-menu pages (1,000 dishes); past it the rest loads
  /// as the customer scrolls, like search results.
  static const _maxMenuPages = 10;

  /// How many dishes the Bestsellers grid shows.
  static const bestsellerCount = 6;

  final seller = Rxn<Seller>();

  /// Search results (flat) while [query] is set; otherwise every dish
  /// loaded so far, which [menuSections] groups.
  final products = <SearchProduct>[].obs;

  /// The menu grouped under the store's own headings, in the store's order.
  final menuSections = <MenuSection>[].obs;

  /// Dishes people ordered most in the last 30 days (empty for a new store).
  final bestsellers = <SearchProduct>[].obs;
  final isLoading = true.obs;

  /// True when the restaurant itself failed to load (network / server).
  final loadFailed = false.obs;

  /// The menu (or the current search) failed to load — shown as an error
  /// with Retry, never as "no items".
  final menuFailed = false.obs;
  final isLoadingMenu = false.obs;
  final isLoadingMore = false.obs;
  final loadMoreFailed = false.obs;

  /// In-menu search text ('' = none).
  final query = ''.obs;

  bool get isSearching => query.value.trim().isNotEmpty;

  int _page = 1;
  int _lastPage = 1;
  int _menuToken = 0;
  Timer? _debounce;

  RestaurantRepository get _restaurants => Get.find<RestaurantRepository>();
  CartController get _cart => Get.find<CartController>();

  /// This restaurant's basket id (`food:<slug>`), the same rule every add
  /// path uses ([basketFor]).
  String get shopId =>
      basketFor(sellerSlug: seller.value?.id ?? id, module: 'food')?.shopId ??
      ShopCart.idFor(ShopKind.food, id);

  /// This restaurant's basket, or null if nothing's been added to it yet.
  ShopCart? get cart => _cart.cartFor(shopId);

  bool get hasMore => _page < _lastPage;

  @override
  void onInit() {
    super.onInit();
    loadRestaurant();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  Future<void> loadRestaurant() async {
    isLoading.value = true;
    loadFailed.value = false;
    try {
      seller.value = await _restaurants.fetchRestaurant(id);
    } catch (_) {
      seller.value = null;
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
    if (seller.value != null) {
      unawaited(_loadBestsellers());
      await loadMenu();
    }
  }

  Future<void> _loadBestsellers() async {
    try {
      final page = await _restaurants.fetchMenuPage(
        seller.value?.id ?? id,
        perPage: bestsellerCount,
        sort: 'popular',
        soldOnly: true,
      );
      bestsellers.assignAll(page.items);
    } catch (_) {
      // Optional block: the menu below still has every dish.
      bestsellers.clear();
    }
  }

  /// The menu for the current state: every dish (paged in the background)
  /// when there is no search, else the first page of search results.
  Future<void> loadMenu() async {
    final token = ++_menuToken;
    final searching = isSearching;
    isLoadingMenu.value = true;
    menuFailed.value = false;
    loadMoreFailed.value = false;
    try {
      final page = await _restaurants.fetchMenuPage(
        seller.value?.id ?? id,
        perPage: searching ? _perPage : _menuPerPage,
        search: searching ? query.value : null,
      );
      if (token != _menuToken) return;
      products.assignAll(page.items);
      _page = page.currentPage;
      _lastPage = page.lastPage;
      if (!searching) _regroup();
    } catch (_) {
      if (token != _menuToken) return;
      products.clear();
      menuSections.clear();
      menuFailed.value = true;
    } finally {
      if (token == _menuToken) isLoadingMenu.value = false;
    }
    if (!searching && token == _menuToken) await _loadRestOfMenu(token);
  }

  /// Remaining menu pages, one at a time, regrouping after each.
  Future<void> _loadRestOfMenu(int token) async {
    while (hasMore && _page < _maxMenuPages && token == _menuToken) {
      final ok = await _fetchNextPage(token);
      if (!ok) return;
      _regroup();
    }
  }

  /// Next page, when the list nears its end (search results, or a menu past
  /// the background-load cap).
  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore.value || isLoadingMenu.value) return;
    final ok = await _fetchNextPage(_menuToken);
    if (ok && !isSearching) _regroup();
  }

  Future<bool> _fetchNextPage(int token) async {
    if (isLoadingMore.value) return false;
    final searching = isSearching;
    isLoadingMore.value = true;
    loadMoreFailed.value = false;
    try {
      final page = await _restaurants.fetchMenuPage(
        seller.value?.id ?? id,
        page: _page + 1,
        perPage: searching ? _perPage : _menuPerPage,
        search: searching ? query.value : null,
      );
      if (token != _menuToken) return false;
      final seen = products.map((p) => p.id).toSet();
      products.addAll(page.items.where((p) => !seen.contains(p.id)));
      _page = page.currentPage;
      _lastPage = page.lastPage;
      return true;
    } catch (_) {
      if (token == _menuToken) loadMoreFailed.value = true;
      return false;
    } finally {
      if (token == _menuToken) isLoadingMore.value = false;
    }
  }

  /// Groups [products] under their categories: the store's own headings
  /// first, in the store's order, then any other category in the order its
  /// first dish appears. Headings with no dishes are skipped.
  void _regroup() {
    menuSections.assignAll(groupMenu(
      products,
      order: seller.value?.categories ?? const [],
      fallbackName: fallbackSectionName,
    ));
  }

  /// Heading for dishes without a category ("Menu"); set by the screen.
  String fallbackSectionName = '';

  void setQuery(String value) {
    if (value == query.value) return;
    query.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), loadMenu);
  }

  /// Total quantity of [productId] in this restaurant's cart across every
  /// customization — the menu tile stepper shows one combined count.
  int qtyFor(int productId) => _cart.productQty(shopId, productId);

  /// "Add" on a menu tile: dishes with options open the sheet; a plain dish
  /// goes straight into this restaurant's basket.
  void add(SearchProduct product) {
    if (StoreAvailabilityBanner.blockIfUnavailable(seller.value)) return;
    addToCart(product, silent: true);
  }

  /// "+" on a tile already in the cart: a dish with options opens the sheet
  /// again (the customer may want a different size — a new line); a plain
  /// dish bumps its single line, within its stock.
  void increment(SearchProduct product) {
    if (StoreAvailabilityBanner.blockIfUnavailable(seller.value)) return;
    if (needsOptionSheet(product)) {
      addToCart(product, silent: true);
      return;
    }
    _cart.incrementAnyByProductId(shopId, product.id);
  }

  void decrement(SearchProduct product) {
    _cart.decrementAnyByProductId(shopId, product.id);
  }
}

/// Groups [items] into menu sections — see [RestaurantController._regroup].
List<MenuSection> groupMenu(
  List<SearchProduct> items, {
  required List<SellerCategory> order,
  required String fallbackName,
}) {
  final bySlug = <String, List<SearchProduct>>{};
  final names = <String, String>{};
  final firstSeen = <String>[];
  for (final item in items) {
    final slug = item.categorySlug ?? '';
    final list = bySlug.putIfAbsent(slug, () {
      firstSeen.add(slug);
      return <SearchProduct>[];
    });
    list.add(item);
    final label = item.categoryLabel;
    if (label != null && label.isNotEmpty) names.putIfAbsent(slug, () => label);
  }

  final ordered = <String>[
    for (final c in order)
      if (bySlug.containsKey(c.slug)) c.slug,
  ];
  for (final slug in firstSeen) {
    if (!ordered.contains(slug)) ordered.add(slug);
  }
  final storeNames = {for (final c in order) c.slug: c.name};

  return [
    for (final slug in ordered)
      MenuSection(
        slug: slug,
        name: storeNames[slug] ?? names[slug] ?? fallbackName,
        items: bySlug[slug]!,
      ),
  ];
}
