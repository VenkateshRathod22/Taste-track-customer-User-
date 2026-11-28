import 'package:get/get.dart';

import '../../features/search/data/search_facets.dart';
import '../../features/search/data/search_products.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../network/api_media.dart';
import 'models/product_detail.dart';

/// One page of a paginated product listing plus the server's totals, so
/// screens can show real counts and load further pages.
class ProductPage {
  const ProductPage({
    required this.items,
    required this.total,
    required this.currentPage,
    required this.lastPage,
  });

  const ProductPage.empty()
      : items = const [],
        total = 0,
        currentPage = 1,
        lastPage = 1;

  final List<SearchProduct> items;
  final int total;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory ProductPage.fromResponse(Map<String, dynamic> response) {
    final items = parseList(response['data'], SearchProduct.fromJson);
    final meta = response['meta'];
    int read(String key, int fallback) {
      if (meta is! Map) return fallback;
      final value = meta[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse('${value ?? ''}') ?? fallback;
    }

    return ProductPage(
      items: items,
      total: read('total', items.length),
      currentPage: read('current_page', 1),
      lastPage: read('last_page', 1),
    );
  }
}

class ProductRepository extends GetxService {
  ProductRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<SearchProduct>> fetchProducts({
    String? category,
    String? seller,
    String? module,
    bool? official,
    int? zoneId,
    bool? featured,
    bool? inStock,
    double? minPrice,
    double? maxPrice,
    String? search,
    String? sort,
    bool? requiresPrescription,
    bool? isBrand,
    int perPage = 20,
  }) async {
    // An empty result is a real answer — screens show their empty state
    // rather than a demo catalog a white-label install doesn't stock.
    final page = await fetchProductsPage(
      category: category,
      seller: seller,
      module: module,
      official: official,
      zoneId: zoneId,
      featured: featured,
      inStock: inStock,
      minPrice: minPrice,
      maxPrice: maxPrice,
      search: search,
      sort: sort,
      requiresPrescription: requiresPrescription,
      isBrand: isBrand,
      perPage: perPage,
    );
    return page.items;
  }

  /// Same filters as [fetchProducts] but keeps the pagination meta
  /// (`total`, `last_page`) for counts and infinite scroll.
  Future<ProductPage> fetchProductsPage({
    String? category,
    String? seller,
    String? module,
    bool? official,
    int? zoneId,
    bool? featured,
    bool? inStock,
    double? minPrice,
    double? maxPrice,
    String? search,
    String? sort,
    bool? requiresPrescription,
    bool? isBrand,
    List<int>? ids,
    int perPage = 20,
    int page = 1,
    Map<String, String> extraQuery = const {},
  }) async {
    final query = <String, String>{
      ...extraQuery,
      'per_page': '$perPage',
      if (page > 1) 'page': '$page',
      if (category != null && category.isNotEmpty) 'category': category,
      if (seller != null && seller.isNotEmpty) 'seller': seller,
      if (module != null && module.isNotEmpty) 'module': module,
      if (official == true) 'official': '1',
      if (zoneId != null) 'zone_id': '$zoneId',
      if (featured == true) 'featured': '1',
      if (inStock == true) 'in_stock': '1',
      if (minPrice != null) 'min_price': minPrice.toString(),
      if (maxPrice != null) 'max_price': maxPrice.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (requiresPrescription != null)
        'requires_prescription': requiresPrescription ? '1' : '0',
      if (isBrand == true) 'is_brand': '1',
      if (ids != null && ids.isNotEmpty) 'ids': ids.join(','),
    };

    final response = await _api.get('/api/products', query: query);
    return ProductPage.fromResponse(response);
  }

  /// Filter-sheet counts for the same filters (GET /api/products/facets):
  /// [query] is what the products request would send, minus paging.
  Future<SearchFacets> fetchFacets(Map<String, String> query) async {
    final response = await _api.get('/api/products/facets', query: query);
    final data = response['data'];
    return data is Map
        ? SearchFacets.fromJson(Map<String, dynamic>.from(data))
        : SearchFacets.empty;
  }

  /// Null when the product doesn't exist (404); other failures throw so
  /// the screen can offer a retry instead of claiming "not found".
  Future<ProductDetail?> fetchProduct(int id) async {
    try {
      final response = await _api.get('/api/products/$id');
      final data = response['data'];
      if (data is! Map) return null;
      return ProductDetail.fromJson(Map<String, dynamic>.from(data));
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Similar items from stores that deliver to [zoneId] (all stores when
  /// the zone isn't known).
  Future<List<SearchProduct>> fetchSimilar(int id, {int? zoneId}) async {
    try {
      final response = await _api.get(
        '/api/products/$id/similar',
        query: {if (zoneId != null) 'zone_id': '$zoneId'},
      );
      return parseList(response['data'], SearchProduct.fromJson);
    } catch (_) {
      return const [];
    }
  }

  /// Co-purchase recommendations; backend falls back to same category.
  /// Zone-scoped like [fetchSimilar].
  Future<List<SearchProduct>> fetchFrequentlyBoughtTogether(int id,
      {int? zoneId}) async {
    try {
      final response = await _api.get(
        '/api/products/$id/frequently-bought-together',
        query: {if (zoneId != null) 'zone_id': '$zoneId'},
      );
      return parseList(response['data'], SearchProduct.fromJson);
    } catch (_) {
      return const [];
    }
  }

  /// Full product payloads (variants + option groups) for [ids] — what the
  /// cart re-prices its lines from. Hidden / deleted products are missing.
  /// At most 100 ids per call (the API's limit); throws on failure.
  Future<List<ProductDetail>> fetchDetailsByIds(List<int> ids) async {
    if (ids.isEmpty) return const [];
    final unique = ids.toSet().take(100).toList(growable: false);
    final response = await _api.get('/api/products', query: {
      'ids': unique.join(','),
      'per_page': '${unique.length}',
      'with_options': '1',
    });
    final data = response['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => ProductDetail.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  /// Exactly these products (`GET /api/products?ids=1,2,3`), returned in
  /// the order of [ids]. Unknown / hidden ids are simply missing.
  Future<List<SearchProduct>> fetchByIds(List<int> ids, {int? zoneId}) async {
    if (ids.isEmpty) return const [];

    // The API takes up to 100 ids and returns them all on one page.
    final unique = ids.toSet().take(100).toList(growable: false);
    final page = await fetchProductsPage(
      ids: unique,
      zoneId: zoneId,
      perPage: unique.length.clamp(1, 100),
    );
    final order = {for (var i = 0; i < unique.length; i++) unique[i]: i};
    final items = page.items
        .where((product) => order.containsKey(product.id))
        .toList()
      ..sort((a, b) => order[a.id]!.compareTo(order[b.id]!));
    return items;
  }

  /// One page of a store's catalog (`GET /api/shops/{slug}/products`).
  /// [sort] accepts the same values as the product feed (`new`, `price`,
  /// `rating`, `ai`); [search] searches inside the store and [category]
  /// narrows to one of its aisles / menu sections (category slug).
  Future<ProductPage> fetchShopProductsPage(
    String slug, {
    int perPage = 40,
    int page = 1,
    String? sort,
    String? search,
    String? category,
  }) async {
    final response = await _api.get(
      '/api/shops/$slug/products',
      query: {
        'per_page': '$perPage',
        if (page > 1) 'page': '$page',
        if (sort != null && sort.isNotEmpty) 'sort': sort,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
      },
    );
    return ProductPage.fromResponse(response);
  }
}
