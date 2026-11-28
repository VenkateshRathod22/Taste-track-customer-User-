import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/catalog/catalog_repository.dart';
import '../../../core/catalog/product_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../data/search_facets.dart';
import '../data/search_products.dart';
import '../data/search_repository.dart';
import '../models/visual_search_result.dart';

class SearchRouteArgs {
  const SearchRouteArgs({
    this.category,
    this.query,
    this.snap = false,
    this.official = false,
    this.visualResult,
    this.sort,
  });

  /// Starting order (e.g. best sellers from a "#3 in Pizza" row).
  final SearchSort? sort;

  final String? category;
  final String? query;
  final bool snap;

  /// When true, results are limited to the official grocery store catalog.
  final bool official;
  final VisualSearchResult? visualResult;
}

/// Result ordering — each maps to a `sort` value the products API accepts.
enum SearchSort {
  relevance('ai'),
  popular('popular'),
  price('price'),
  priceDesc('price_desc'),
  rating('rating'),
  newest('new');

  const SearchSort(this.api);
  final String api;
}

/// Pharmacy-only chip row → `requires_prescription` / `is_brand` params.
enum PharmacyFilter { all, prescription, otc, brand }

/// Photo-search refine chips (applied to the visual matches in memory —
/// the visual search endpoint returns one ranked set).
enum SnapRefine { all, inStock, topRated, lowestPrice }

class SearchController extends GetxController {
  /// Live search pages, oldest first. Routes form a stack, so while a search
  /// page is on top it owns the last entry — [top] reconfigures that page
  /// instead of pushing another.
  static final _live = <SearchController>[];

  /// The top-most live search page's controller, if any.
  static SearchController? get top => _live.isEmpty ? null : _live.last;

  final searchTextController = TextEditingController();
  final searchFocusNode = FocusNode();

  static const _perPage = 24;

  final query = ''.obs;
  final mode = 'text'.obs;
  final sort = SearchSort.relevance.obs;
  final showFilterSheet = false.obs;
  final showRefineSheet = false.obs;

  final activeRefineTag = SnapRefine.all.obs;

  /// Upper price bound set in the refine sheet; null shows every match.
  final snapMaxPrice = RxnDouble();
  final visualSnapResults = false.obs;

  // Filters the products API supports (see ProductController::baseQuery).
  final inStockOnly = true.obs;
  final minPrice = RxnDouble();
  final maxPrice = RxnDouble();
  final pharmacyFilter = PharmacyFilter.all.obs;

  /// Category slug the results are scoped to (from a category page).
  final category = RxnString();

  // Faceted filters (UI_UX_IMPROVEMENTS §4.6) — the filter sheet's panes.
  final categoryFilters = <String>{}.obs;
  final sellerFilters = <String>{}.obs;
  final minRating = RxnDouble();
  final onSaleOnly = false.obs;
  final freeDeliveryOnly = false.obs;

  /// "Lowest price in 30 days" only.
  final priceDropOnly = false.obs;

  /// Counts for the filter sheet's options, refreshed while it is open.
  final facets = Rx<SearchFacets>(SearchFacets.empty);
  final facetsLoading = false.obs;
  int _facetsToken = 0;
  Timer? _facetsDebounce;

  /// The facet filters as query params (both result endpoints take them).
  Map<String, String> get _facetQuery => {
        if (categoryFilters.isNotEmpty) 'categories': categoryFilters.join(','),
        if (sellerFilters.isNotEmpty) 'sellers': sellerFilters.join(','),
        if (minRating.value != null) 'min_rating': minRating.value!.toString(),
        if (onSaleOnly.value) 'on_sale': '1',
        if (freeDeliveryOnly.value) 'free_delivery': '1',
        if (priceDropOnly.value) 'price_drop': '1',
      };

  final recentSearches = <String>[].obs;
  final trendingSearches = <TrendingSearch>[].obs;
  final isLoadingMeta = false.obs;
  final apiProducts = <SearchProduct>[].obs;
  final isLoadingProducts = false.obs;

  /// No delivery zone yet: results depend on it, so the screen asks for a
  /// location instead of saying "no products".
  final needsLocation = false.obs;
  final isLoadingMore = false.obs;
  final productsFailed = false.obs;
  final loadMoreFailed = false.obs;

  /// Total matches on the server (pagination meta), not just loaded rows.
  final totalResults = 0.obs;
  final visualResult = Rxn<VisualSearchResult>();
  final detectedAttributes = <DetectedAttribute>[].obs;
  final usedFallback = false.obs;

  Timer? _debounce;
  bool _officialFilter = false;
  bool _shouldRecordNextFetch = false;
  int _page = 1;
  int _lastPage = 1;

  /// Guards against a slower earlier request landing after a newer one —
  /// typing then submitting can leave two fetches in flight.
  int _requestToken = 0;

  ProductRepository get _products => Get.find<ProductRepository>();
  SearchRepository get _search => Get.find<SearchRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();

  bool get isOfficialGrocery => _officialFilter;

  final _pharmacyCatalog = 0.obs;

  /// The pharmacy department or any of its subcategories (Cold & Flu,
  /// Vitamins…) — they all get the Rx / OTC / brand filters.
  bool get isPharmacyCategory {
    _pharmacyCatalog.value; // rebuild once the pharmacy tree is known
    final slug = category.value;
    if (slug == null || slug.isEmpty) return false;
    if (slug == 'pharmacy') return true;
    return Get.isRegistered<CatalogRepository>() &&
        Get.find<CatalogRepository>().moduleOf(slug) == 'pharmacy';
  }

  bool get hasMore => _page < _lastPage;

  /// Display name for [category] from the cached catalog, else the slug.
  String? get categoryLabel {
    final slug = category.value;
    if (slug == null || slug.isEmpty) return null;
    final known = Get.isRegistered<CatalogRepository>()
        ? Get.find<CatalogRepository>().findBySlug(slug)
        : null;
    return (known?.label.isNotEmpty ?? false) ? known!.label : slug;
  }

  /// Number of filter-sheet settings away from their defaults (badge).
  int get activeFilterCount {
    var count = 0;
    if (minPrice.value != null || maxPrice.value != null) count++;
    if (!inStockOnly.value) count++;
    if (sort.value != SearchSort.relevance) count++;
    count += categoryFilters.length + sellerFilters.length;
    if (minRating.value != null) count++;
    if (onSaleOnly.value) count++;
    if (freeDeliveryOnly.value) count++;
    if (priceDropOnly.value) count++;
    return count;
  }

  @override
  void onInit() {
    super.onInit();
    _live.add(this);
    searchTextController.addListener(_onQueryChanged);
    _syncQuery();
    if (Get.isRegistered<CatalogRepository>()) {
      Get.find<CatalogRepository>()
          .ensureModule('pharmacy')
          .then((_) => _pharmacyCatalog.value++);
    }
    everAll([sort, inStockOnly, pharmacyFilter, category], (_) {
      if (!visualSnapResults.value) _fetchProducts();
    });
    everAll([
      categoryFilters,
      sellerFilters,
      minRating,
      onSaleOnly,
      freeDeliveryOnly,
      priceDropOnly
    ], (_) {
      if (visualSnapResults.value || _suppressFetch) return;
      _fetchProducts();
    });
    // While the sheet is open its counts follow every change.
    everAll([
      showFilterSheet,
      sort,
      inStockOnly,
      minPrice,
      maxPrice,
      categoryFilters,
      sellerFilters,
      minRating,
      onSaleOnly,
      freeDeliveryOnly,
      priceDropOnly
    ], (_) {
      if (showFilterSheet.value) _scheduleFacets();
    });
    // Price edits arrive per keystroke from the sheet — debounce them.
    everAll([minPrice, maxPrice], (_) {
      if (visualSnapResults.value || _suppressFetch) return;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 450), _fetchProducts);
    });

    final args = Get.arguments;
    if (args is SearchRouteArgs) {
      configure(
        category: args.category,
        searchQuery: args.query,
        snap: args.snap,
        official: args.official,
        visualResult: args.visualResult,
        sort: args.sort,
      );
    } else {
      loadSearchMeta();
      _fetchProducts();
    }
  }

  void _onQueryChanged() {
    final previous = query.value;
    _syncQuery();
    if (previous == query.value) return; // selection / composing changes
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _fetchProducts);
  }

  void _syncQuery() => query.value = searchTextController.text;

  bool get showEntry =>
      !visualSnapResults.value &&
      query.value.trim().isEmpty &&
      !_officialFilter &&
      category.value == null;

  Future<void> loadSearchMeta() async {
    isLoadingMeta.value = true;
    try {
      final zoneId = _zones.activeZone?.id;
      final results = await Future.wait([
        _search.fetchRecent(),
        _search.fetchTrending(zoneId: zoneId),
      ]);
      recentSearches.assignAll(results[0] as List<String>);
      trendingSearches.assignAll(results[1] as List<TrendingSearch>);
    } catch (_) {
      // Keep whatever is already shown.
    } finally {
      isLoadingMeta.value = false;
    }
  }

  void configure({
    String? category,
    String? searchQuery,
    bool snap = false,
    bool official = false,
    VisualSearchResult? visualResult,
    SearchSort? sort,
  }) {
    visualSnapResults.value = snap || visualResult != null;
    _suppressFetch = true;
    if (sort != null) this.sort.value = sort;
    _suppressFetch = false;
    _officialFilter = official;
    this.visualResult.value = visualResult;
    usedFallback.value = visualResult?.fallback ?? false;
    activeRefineTag.value = SnapRefine.all;
    snapMaxPrice.value = null;

    // Set the category without triggering the `everAll` fetch; the explicit
    // fetch below covers it.
    _suppressFetch = true;
    this.category.value = (category != null && category.isNotEmpty && !official)
        ? category
        : null;
    pharmacyFilter.value = PharmacyFilter.all;
    _suppressFetch = false;

    if (visualResult != null) {
      detectedAttributes.assignAll(visualResult.attributes);
      apiProducts.assignAll(visualResult.products);
      totalResults.value = visualResult.products.length;
      _page = _lastPage = 1;
      mode.value = 'photo';
      searchTextController.text = '';
      _syncQuery();
      return;
    }

    detectedAttributes.clear();
    if (snap) {
      mode.value = 'photo';
      searchTextController.text = '';
      apiProducts.clear();
    } else if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      searchTextController.text = searchQuery.trim();
      mode.value = 'text';
      _shouldRecordNextFetch = true;
    } else {
      // A category opens its own products — no invented query text.
      searchTextController.text = '';
      mode.value = 'text';
    }
    _syncQuery();
    if (!snap) _fetchProducts();
    if (showEntry) loadSearchMeta();
  }

  bool _suppressFetch = false;

  void setSort(SearchSort value) => sort.value = value;

  /// Quick chip: tap to sort by [value], tap again to go back to relevance.
  void toggleSort(SearchSort value) =>
      sort.value = sort.value == value ? SearchSort.relevance : value;

  void clearCategory() => category.value = null;

  Future<void> applySearch(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _debounce?.cancel();
    searchTextController.text = trimmed;
    _syncQuery();
    searchFocusNode.unfocus();
    _shouldRecordNextFetch = true;
    await _fetchProducts();
  }

  Future<void> clearRecent() async {
    recentSearches.clear();
    await _search.clearRecent();
  }

  Future<void> removeRecent(String term) async {
    recentSearches.remove(term);
    await _search.removeRecent(term);
  }

  void clearQuery({bool remember = true}) {
    final previous = searchTextController.text.trim();
    searchTextController.clear();
    searchFocusNode.requestFocus();
    if (remember && previous.length >= 2) {
      _search.rememberLocal(previous).then(recentSearches.assignAll);
    }
    loadSearchMeta();
  }

  void exitSnap() {
    visualSnapResults.value = false;
    visualResult.value = null;
    detectedAttributes.clear();
    apiProducts.clear();
    usedFallback.value = false;
    mode.value = 'text';
    searchTextController.clear();
    _syncQuery();
    loadSearchMeta();
  }

  /// Handles back: dismiss sheets / clear query / exit snap first.
  /// Returns `true` when the route should pop.
  bool handleBack() {
    if (showFilterSheet.value) {
      showFilterSheet.value = false;
      return false;
    }
    if (showRefineSheet.value) {
      showRefineSheet.value = false;
      return false;
    }
    if (visualSnapResults.value) {
      exitSnap();
      return false;
    }
    if (query.value.trim().isNotEmpty && category.value == null) {
      clearQuery();
      return false;
    }
    return true;
  }

  void resetFilters() {
    _suppressFetch = true;
    minPrice.value = null;
    maxPrice.value = null;
    inStockOnly.value = true;
    sort.value = SearchSort.relevance;
    categoryFilters.clear();
    sellerFilters.clear();
    minRating.value = null;
    onSaleOnly.value = false;
    freeDeliveryOnly.value = false;
    priceDropOnly.value = false;
    _suppressFetch = false;
    _fetchProducts();
  }

  void toggleCategoryFilter(String slug) {
    if (!categoryFilters.remove(slug)) categoryFilters.add(slug);
  }

  void toggleSellerFilter(String slug) {
    if (!sellerFilters.remove(slug)) sellerFilters.add(slug);
  }

  void _scheduleFacets() {
    _facetsDebounce?.cancel();
    _facetsDebounce = Timer(const Duration(milliseconds: 300), loadFacets);
  }

  /// Counts for the filter sheet over the current query and filters.
  Future<void> loadFacets() async {
    final zoneId = _zones.activeZone?.id;
    if (zoneId == null || visualSnapResults.value) return;
    final token = ++_facetsToken;
    facetsLoading.value = true;
    final searchTerm = query.value.trim();
    try {
      final result = await _products.fetchFacets({
        ..._facetQuery,
        'zone_id': '$zoneId',
        if (category.value != null && category.value!.isNotEmpty)
          'category': category.value!,
        if (_officialFilter) 'official': '1',
        if (searchTerm.isNotEmpty) 'search': searchTerm,
        if (inStockOnly.value) 'in_stock': '1',
        if (minPrice.value != null) 'min_price': minPrice.value.toString(),
        if (maxPrice.value != null) 'max_price': maxPrice.value.toString(),
        if (_pharmacyRequiresPrescription != null)
          'requires_prescription': _pharmacyRequiresPrescription! ? '1' : '0',
        if (_pharmacyIsBrand == true) 'is_brand': '1',
      });
      if (token == _facetsToken) facets.value = result;
    } catch (_) {
      // The sheet still works without counts.
    } finally {
      if (token == _facetsToken) facetsLoading.value = false;
    }
  }

  Future<void> _fetchProducts() async {
    if (visualSnapResults.value || _suppressFetch) return;

    _debounce?.cancel();
    final token = ++_requestToken;
    isLoadingProducts.value = true;
    isLoadingMore.value = false;
    productsFailed.value = false;
    loadMoreFailed.value = false;
    final record = _shouldRecordNextFetch;
    _shouldRecordNextFetch = false;

    try {
      final searchTerm = query.value.trim();
      final zoneId = _zones.activeZone?.id;
      needsLocation.value = zoneId == null;
      if (zoneId == null) {
        apiProducts.clear();
        totalResults.value = 0;
        _page = _lastPage = 1;
        return;
      }

      // Explicit submits go through GET /api/search (logs + updates recent).
      // Live typing and later pages use the products endpoint, which runs
      // the same query.
      if (record && searchTerm.isNotEmpty) {
        final result = await _search.search(
          category: category.value,
          official: _officialFilter ? true : null,
          search: searchTerm,
          sort: sort.value.api,
          inStock: inStockOnly.value ? true : null,
          minPrice: minPrice.value,
          maxPrice: maxPrice.value,
          zoneId: zoneId,
          requiresPrescription: _pharmacyRequiresPrescription,
          isBrand: _pharmacyIsBrand,
          perPage: _perPage,
          extraQuery: _facetQuery,
        );
        if (token != _requestToken) return;
        recentSearches.assignAll(result.recent);
        apiProducts.assignAll(result.products);
        totalResults.value = result.total;
        _page = result.currentPage;
        _lastPage = result.lastPage;
      } else {
        final page = await _fetchPage(1, zoneId);
        if (token != _requestToken) return;
        apiProducts.assignAll(page.items);
        totalResults.value = page.total;
        _page = page.currentPage;
        _lastPage = page.lastPage;
      }
    } catch (_) {
      if (token != _requestToken) return;
      productsFailed.value = true;
      apiProducts.clear();
      totalResults.value = 0;
    } finally {
      if (token == _requestToken) isLoadingProducts.value = false;
    }
  }

  Future<ProductPage> _fetchPage(int page, int zoneId) {
    final searchTerm = query.value.trim();
    return _products.fetchProductsPage(
      category: category.value,
      official: _officialFilter ? true : null,
      search: searchTerm.isEmpty ? null : searchTerm,
      sort: sort.value.api,
      inStock: inStockOnly.value ? true : null,
      minPrice: minPrice.value,
      maxPrice: maxPrice.value,
      zoneId: zoneId,
      requiresPrescription: _pharmacyRequiresPrescription,
      isBrand: _pharmacyIsBrand,
      perPage: _perPage,
      page: page,
      extraQuery: _facetQuery,
    );
  }

  /// Next page for infinite scroll; no-op while loading or at the end.
  Future<void> loadMore() async {
    if (visualSnapResults.value ||
        isLoadingProducts.value ||
        isLoadingMore.value ||
        !hasMore) {
      return;
    }
    final zoneId = _zones.activeZone?.id;
    if (zoneId == null) return;

    final token = _requestToken;
    isLoadingMore.value = true;
    loadMoreFailed.value = false;
    try {
      final page = await _fetchPage(_page + 1, zoneId);
      if (token != _requestToken) return;
      final seen = apiProducts.map((p) => p.id).toSet();
      apiProducts.addAll(page.items.where((p) => seen.add(p.id)));
      totalResults.value = page.total;
      // Stop if the server didn't advance (avoids a request loop).
      _lastPage = page.currentPage > _page ? page.lastPage : _page;
      _page = page.currentPage > _page ? page.currentPage : _page;
    } catch (_) {
      if (token == _requestToken) loadMoreFailed.value = true;
    } finally {
      if (token == _requestToken) isLoadingMore.value = false;
    }
  }

  /// Re-runs the current query — used by the results error state.
  Future<void> retry() => _fetchProducts();

  bool? get _pharmacyRequiresPrescription {
    if (!isPharmacyCategory) return null;
    return switch (pharmacyFilter.value) {
      PharmacyFilter.prescription => true,
      PharmacyFilter.otc => false,
      _ => null,
    };
  }

  bool? get _pharmacyIsBrand =>
      isPharmacyCategory && pharmacyFilter.value == PharmacyFilter.brand
          ? true
          : null;

  List<SearchProduct> get products {
    if (visualSnapResults.value) {
      final max = snapMaxPrice.value;
      var list = apiProducts
          .where((p) => max == null || (p.priceValue ?? 0) <= max)
          .toList();
      switch (activeRefineTag.value) {
        case SnapRefine.inStock:
          list = list.where((p) => p.inStock).toList();
        case SnapRefine.topRated:
          list = list.where((p) => p.reviews > 0 && p.rating >= 4.5).toList();
        case SnapRefine.all:
        case SnapRefine.lowestPrice:
          break;
      }
      if (activeRefineTag.value == SnapRefine.lowestPrice) {
        list.sort((a, b) => (a.priceValue ?? 0).compareTo(b.priceValue ?? 0));
      } else {
        list.sort((a, b) => (b.similarity ?? 0).compareTo(a.similarity ?? 0));
      }
      return list;
    }
    return apiProducts;
  }

  @override
  void onClose() {
    _live.remove(this);
    _debounce?.cancel();
    _facetsDebounce?.cancel();
    searchTextController.removeListener(_onQueryChanged);
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }
}
