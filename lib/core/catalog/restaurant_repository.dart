import 'package:get/get.dart';

import '../../features/search/data/search_products.dart';
import '../../features/sellers/data/sellers.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../network/api_media.dart';
import 'models/product_detail.dart';
import 'product_repository.dart';

/// Food module data access.
///
/// Restaurants and dishes live in the same marketplace tables as every other
/// module — a restaurant is a seller with `module = food`, a dish is one of its
/// products — so this hits the shared endpoints with a food scope. It exists as
/// its own repository (rather than reusing [ShopRepository]/[ProductRepository])
/// so every request is pinned to `module = food` and groceries never surface
/// inside the Food module.
class RestaurantRepository extends GetxService {
  RestaurantRepository({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<Seller>> fetchRestaurants({
    String? category,
    int? zoneId,
    String? search,
    bool verified = false,
    bool openNow = false,
    int perPage = 20,
  }) async {
    final query = <String, String>{
      'per_page': '$perPage',
      'module': 'food',
      if (category != null && category.isNotEmpty) 'category': category,
      if (zoneId != null) 'zone_id': '$zoneId',
      if (search != null && search.isNotEmpty) 'search': search,
      if (verified) 'verified': '1',
      // Only restaurants open right now (per their opening hours).
      if (openNow) 'open_now': '1',
    };

    final response = await _api.get('/api/shops', query: query);
    return parseList(response['data'], Seller.fromJson);
  }

  /// Null only when the store doesn't exist (404); network and server
  /// failures throw so the screen can offer Retry instead of "not found".
  Future<Seller?> fetchRestaurant(String slug) async {
    try {
      final response = await _api.get('/api/shops/$slug');
      final data = response['data'];
      if (data is! Map) return null;
      return Seller.fromJson(Map<String, dynamic>.from(data));
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// One page of a restaurant's menu, optionally one menu section
  /// ([category] slug), an in-menu [search] or a [sort]. Throws on network / server
  /// errors so the menu can show a real error state instead of "empty".
  Future<ProductPage> fetchMenuPage(
    String slug, {
    int page = 1,
    int perPage = 40,
    String? category,
    String? search,
    String? sort,
    bool soldOnly = false,
  }) async {
    final response = await _api.get(
      '/api/shops/$slug/products',
      query: {
        'per_page': '$perPage',
        if (page > 1) 'page': '$page',
        if (category != null && category.isNotEmpty) 'category': category,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        // `popular` = most units sold in 30 days; `sold_only` drops the rest.
        if (sort != null) 'sort': sort,
        if (soldOnly) 'sold_only': '1',
      },
    );
    return ProductPage.fromResponse(response);
  }

  Future<List<SearchProduct>> searchDishes({
    String? search,
    int? zoneId,
    int perPage = 40,
  }) async {
    final query = <String, String>{
      'per_page': '$perPage',
      'module': 'food',
      if (zoneId != null) 'zone_id': '$zoneId',
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final response = await _api.get('/api/products', query: query);
    return parseList(response['data'], SearchProduct.fromJson);
  }

  /// Null only when the dish doesn't exist (404); network and server
  /// failures throw so the sheet says "couldn't load" with Retry rather
  /// than "dish not found".
  Future<ProductDetail?> fetchMenuItem(int id) async {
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
}
