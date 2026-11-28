import 'dart:async';

import 'package:get/get.dart';

import '../../../core/catalog/product_repository.dart';
import '../../../core/catalog/shop_repository.dart';
import '../../search/data/search_products.dart';
import '../data/sellers.dart';

/// Storefront product tabs. Each one is a server-side sort of the store's
/// catalog, so every tab paginates independently and stays correct past the
/// first page. Labels are localized in the screen — never compare on them.
enum StorefrontTab {
  all(null),
  topRated('rating'),
  newest('new'),
  lowestPrice('price');

  const StorefrontTab(this.apiSort);

  /// `sort` value for `GET /api/shops/{slug}/products`; null = server default.
  final String? apiSort;
}

/// One tab's paginated product list.
class StorefrontFeed {
  final items = <SearchProduct>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;

  /// First page failed — the screen shows an error with Retry.
  final failed = false.obs;

  /// A later page failed — the screen shows an inline Retry under the grid.
  final loadMoreFailed = false.obs;

  /// Product count reported by the server (`meta.total`).
  final total = 0.obs;

  final hasMore = false.obs;

  bool loaded = false;
  int page = 0;
  int lastPage = 1;

  /// Bumped on every first-page load so stale responses are dropped.
  int generation = 0;
}

class SellerStorefrontController extends GetxController {
  /// [sellerId] is captured when the route is pushed — reading
  /// `Get.parameters` later returns whatever page is on top (a product id
  /// after storefront → product → back, '' after → search → back).
  SellerStorefrontController({String? sellerId})
      : id = sellerId ?? Get.parameters['id'] ?? '';

  final String id;

  final selectedTab = StorefrontTab.all.obs;

  /// In-store search text ('' = whole catalog).
  final query = ''.obs;

  /// One of the store's own aisles (category slug); null = every aisle.
  final selectedSection = RxnString();
  Timer? _debounce;
  final seller = Rxn<Seller>();
  final isLoading = true.obs;

  /// The store request failed (network/server) — distinct from [notFound].
  final hasError = false.obs;
  final notFound = false.obs;

  static const tabs = StorefrontTab.values;
  static const _perPage = 24;

  final Map<StorefrontTab, StorefrontFeed> _feeds = {};

  ShopRepository get _shops => Get.find<ShopRepository>();
  ProductRepository get _products => Get.find<ProductRepository>();

  StorefrontFeed feedFor(StorefrontTab tab) =>
      _feeds.putIfAbsent(tab, StorefrontFeed.new);

  StorefrontFeed get currentFeed => feedFor(selectedTab.value);

  /// Real catalog size for the "All" tab, or null until it is known.
  int? get allCount {
    final feed = feedFor(StorefrontTab.all);
    return feed.loaded ? feed.total.value : null;
  }

  @override
  void onInit() {
    super.onInit();
    loadStorefront();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  /// The store's own aisles, for the section chips.
  List<SellerCategory> get sections => seller.value?.categories ?? const [];

  bool get isFiltered =>
      query.value.trim().isNotEmpty || selectedSection.value != null;

  void setQuery(String value) {
    if (value == query.value) return;
    query.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _resetFeeds);
  }

  void selectSection(String? slug) {
    if (selectedSection.value == slug) return;
    selectedSection.value = slug;
    _resetFeeds();
  }

  /// Search / aisle changed: every tab's pages are stale.
  void _resetFeeds() {
    for (final feed in _feeds.values) {
      feed.generation++;
      feed.loaded = false;
      feed.items.clear();
      feed.isLoading.value = false;
      feed.isLoadingMore.value = false;
    }
    _loadFirstPage(selectedTab.value);
  }

  Future<void> loadStorefront() async {
    if (id.isEmpty) {
      notFound.value = true;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    hasError.value = false;
    notFound.value = false;

    // The catalog loads alongside the store; its failure is shown inside the
    // product area rather than failing the whole page.
    _loadFirstPage(selectedTab.value);

    try {
      final shop = await _shops.fetchShop(id);
      seller.value = shop;
      notFound.value = shop == null;
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void selectTab(StorefrontTab tab) {
    selectedTab.value = tab;
    final feed = feedFor(tab);
    if (!feed.loaded && !feed.isLoading.value) _loadFirstPage(tab);
  }

  /// Retry the current tab's first page.
  void retryProducts() => _loadFirstPage(selectedTab.value);

  Future<void> _loadFirstPage(StorefrontTab tab) async {
    final feed = feedFor(tab);
    final token = ++feed.generation;
    feed.isLoading.value = true;
    feed.isLoadingMore.value = false;
    feed.failed.value = false;
    feed.loadMoreFailed.value = false;

    try {
      final page = await _products.fetchShopProductsPage(
        id,
        perPage: _perPage,
        sort: tab.apiSort,
        search: query.value,
        category: selectedSection.value,
      );
      if (token != feed.generation) return;
      feed.items.assignAll(page.items);
      feed.page = page.currentPage;
      feed.lastPage = page.items.isEmpty ? page.currentPage : page.lastPage;
      feed.total.value = page.total;
      feed.hasMore.value = feed.page < feed.lastPage;
      feed.loaded = true;
    } catch (_) {
      if (token == feed.generation) feed.failed.value = true;
    } finally {
      if (token == feed.generation) feed.isLoading.value = false;
    }
  }

  /// Loads the next page of the current tab. Safe to call repeatedly from
  /// scroll callbacks: it no-ops while a load is in flight, when there is no
  /// next page, or after a failure until [retry] is passed.
  Future<void> loadMore({bool retry = false}) async {
    final tab = selectedTab.value;
    final feed = feedFor(tab);
    if (!feed.loaded ||
        !feed.hasMore.value ||
        feed.isLoading.value ||
        feed.isLoadingMore.value) {
      return;
    }
    if (feed.loadMoreFailed.value && !retry) return;

    final token = feed.generation;
    feed.isLoadingMore.value = true;
    feed.loadMoreFailed.value = false;

    try {
      final page = await _products.fetchShopProductsPage(
        id,
        perPage: _perPage,
        page: feed.page + 1,
        sort: tab.apiSort,
        search: query.value,
        category: selectedSection.value,
      );
      if (token != feed.generation) return;

      final seen = feed.items.map((p) => p.id).toSet();
      feed.items.addAll(page.items.where((p) => seen.add(p.id)));

      // Stop if the server didn't advance or ran dry, so a misbehaving
      // paginator can't loop forever.
      final advanced = page.currentPage > feed.page && page.items.isNotEmpty;
      feed.page = advanced ? page.currentPage : feed.page;
      feed.lastPage = advanced ? page.lastPage : feed.page;
      feed.total.value = page.total;
      feed.hasMore.value = feed.page < feed.lastPage;
    } catch (_) {
      if (token == feed.generation) feed.loadMoreFailed.value = true;
    } finally {
      if (token == feed.generation) feed.isLoadingMore.value = false;
    }
  }
}
