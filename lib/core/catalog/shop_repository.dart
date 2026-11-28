import 'package:get/get.dart';

import '../../features/sellers/data/sellers.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../network/api_media.dart';

class ShopRepository extends GetxService {
  ShopRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<Seller>> fetchShops({
    String? category,
    String? module,
    int? zoneId,
    String? search,
    bool verified = false,
    bool openNow = false,
    int perPage = 20,
  }) async {
    final page = await fetchShopsPage(
      category: category,
      module: module,
      zoneId: zoneId,
      search: search,
      verified: verified,
      openNow: openNow,
      perPage: perPage,
    );
    return page.items;
  }

  /// One page of `/api/shops` plus the server's `meta.total` (falls back to
  /// the number of items when the response isn't paginated).
  Future<({List<Seller> items, int total})> fetchShopsPage({
    String? category,
    String? module,
    int? zoneId,
    String? search,
    bool verified = false,
    bool openNow = false,
    int perPage = 20,
    int page = 1,
  }) async {
    final query = <String, String>{
      'per_page': '$perPage',
      if (page > 1) 'page': '$page',
      if (category != null && category.isNotEmpty) 'category': category,
      if (module != null && module.isNotEmpty) 'module': module,
      if (zoneId != null) 'zone_id': '$zoneId',
      if (search != null && search.isNotEmpty) 'search': search,
      if (verified) 'verified': '1',
      // Only stores open right now (per their opening hours).
      if (openNow) 'open_now': '1',
    };

    final response = await _api.get('/api/shops', query: query);
    final items = parseList(response['data'], Seller.fromJson);
    final meta = response['meta'];
    final rawTotal = meta is Map ? meta['total'] : null;
    final total = rawTotal is num
        ? rawTotal.toInt()
        : int.tryParse('${rawTotal ?? ''}') ?? items.length;
    return (items: items, total: total);
  }

  /// The store behind [slug], or null when it doesn't exist (404 / no data).
  /// Network and server failures are rethrown so the screen can offer Retry
  /// instead of claiming the store is gone.
  Future<Seller?> fetchShop(String slug) async {
    try {
      final response = await _api.get('/api/shops/$slug');
      final data = response['data'];
      if (data is! Map) return null;
      return Seller.fromJson(Map<String, dynamic>.from(data));
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }
}
