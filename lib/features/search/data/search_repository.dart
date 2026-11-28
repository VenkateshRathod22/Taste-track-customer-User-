import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/catalog/product_repository.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_media.dart';
import '../data/search_products.dart';

class TrendingSearch {
  const TrendingSearch({required this.query, required this.rising});

  final String query;
  final bool rising;

  factory TrendingSearch.fromJson(Map<String, dynamic> json) {
    return TrendingSearch(
      query: (json['query'] as String? ?? '').trim(),
      rising: json['rising'] == true,
    );
  }
}

class SearchResult {
  const SearchResult({
    required this.products,
    this.recent = const [],
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  final List<SearchProduct> products;
  final List<String> recent;

  /// Server-side match count and paging (Laravel `meta`).
  final int total;
  final int currentPage;
  final int lastPage;
}

/// Search API: product results via GET /api/search (also logs + updates recent).
class SearchRepository extends GetxService {
  SearchRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  bool get _isLoggedIn =>
      _sessionStore.accessToken != null && _sessionStore.user != null;

  /// Runs a recorded text search (logs query + updates recent when [q] is set).
  /// Empty result counts are still recorded.
  Future<SearchResult> search({
    String? category,
    String? seller,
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
    Map<String, String> extraQuery = const {},
  }) async {
    final query = <String, String>{
      ...extraQuery,
      'per_page': '$perPage',
      if (category != null && category.isNotEmpty) 'category': category,
      if (seller != null && seller.isNotEmpty) 'seller': seller,
      if (official == true) 'official': '1',
      if (zoneId != null) 'zone_id': '$zoneId',
      if (featured == true) 'featured': '1',
      if (inStock == true) 'in_stock': '1',
      if (minPrice != null) 'min_price': minPrice.toString(),
      if (maxPrice != null) 'max_price': maxPrice.toString(),
      if (search != null && search.isNotEmpty) 'q': search,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (requiresPrescription != null)
        'requires_prescription': requiresPrescription ? '1' : '0',
      if (isBrand == true) 'is_brand': '1',
    };

    final response =
        await _client.get('/api/search', query: query, auth: _isLoggedIn);
    final page = ProductPage.fromResponse(response);
    final products = page.items;

    var recent = const <String>[];
    final trimmed = search?.trim() ?? '';
    if (trimmed.length >= 2) {
      final recentRaw = response['recent'];
      if (recentRaw is List && recentRaw.isNotEmpty) {
        final remote = recentRaw
            .whereType<String>()
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
        recent = _mergeRecent([trimmed], remote);
      } else {
        // Guest / unauthenticated: server returns [] but still keep local history.
        recent = await rememberLocal(trimmed);
      }
      await _sessionStore.saveLocalRecentSearches(recent);
    }

    return SearchResult(
      products: products,
      recent: recent,
      total: page.total,
      currentPage: page.currentPage,
      lastPage: page.lastPage,
    );
  }

  Future<List<TrendingSearch>> fetchTrending(
      {int? zoneId, int limit = 8}) async {
    try {
      final response = await _client.get(
        '/api/search/trending',
        query: {
          if (zoneId != null) 'zone_id': '$zoneId',
          'limit': '$limit',
        },
      );
      return parseList(response['data'], TrendingSearch.fromJson)
          .where((item) => item.query.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> fetchRecent({int limit = 8}) async {
    final local = _sessionStore.localRecentSearches(limit: limit);

    if (_isLoggedIn) {
      try {
        final response = await _client.get(
          '/api/search/recent',
          auth: true,
          query: {'limit': '$limit'},
        );
        final data = response['data'];
        if (data is List) {
          final remote = data
              .whereType<String>()
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList(growable: false);
          final merged = _mergeRecent(remote, local, limit: limit);
          await _sessionStore.saveLocalRecentSearches(merged);
          return merged;
        }
      } catch (_) {}
    }

    return local;
  }

  Future<List<String>> rememberLocal(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return _sessionStore.localRecentSearches();
    }
    return _pushLocalRecent(trimmed);
  }

  Future<void> clearRecent() async {
    await _sessionStore.clearLocalRecentSearches();
    if (!_isLoggedIn) return;

    try {
      await _client.delete('/api/search/recent', auth: true);
    } catch (_) {}
  }

  Future<void> removeRecent(String query) async {
    final trimmed = query.trim();
    final local = _sessionStore
        .localRecentSearches()
        .where((item) => item != trimmed)
        .toList(growable: false);
    await _sessionStore.saveLocalRecentSearches(local);

    if (!_isLoggedIn || trimmed.isEmpty) return;

    try {
      await _client.delete(
        '/api/search/recent',
        auth: true,
        query: {'q': trimmed},
      );
    } catch (_) {}
  }

  Future<List<String>> _pushLocalRecent(String query) async {
    final next = _mergeRecent([query], _sessionStore.localRecentSearches());
    await _sessionStore.saveLocalRecentSearches(next);
    return next;
  }

  List<String> _mergeRecent(
    List<String> primary,
    List<String> secondary, {
    int limit = 8,
  }) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in [...primary, ...secondary]) {
      final trimmed = item.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      if (seen.contains(key)) continue;
      seen.add(key);
      out.add(trimmed);
      if (out.length >= limit) break;
    }
    return out;
  }
}
