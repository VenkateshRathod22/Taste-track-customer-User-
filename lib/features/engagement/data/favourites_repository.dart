import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_media.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/sellers.dart';

/// The saved ids, for hearts on every card (`GET /api/favourites/ids`).
class FavouriteIds {
  const FavouriteIds({this.products = const {}, this.shops = const {}});

  final Set<int> products;

  /// Stores by slug — the apps know stores by slug.
  final Set<String> shops;
}

/// `/api/favourites` (docs/ENGAGEMENT.md §Favourites). Saving and unsaving
/// are idempotent on the server, so retries are safe.
abstract class FavouritesApi {
  Future<FavouriteIds> fetchIds();
  Future<void> add(String type, String id);
  Future<void> remove(String type, String id);
}

class FavouritesRepository extends GetxService implements FavouritesApi {
  FavouritesRepository({SessionStore? sessionStore, ApiClient? apiClient})
      : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  bool get signedIn => (_sessionStore.accessToken ?? '').isNotEmpty;

  @override
  Future<FavouriteIds> fetchIds() async {
    final response = await _client.get('/api/favourites/ids', auth: true);
    final data = response['data'];
    if (data is! Map) return const FavouriteIds();
    final products = data['products'];
    final shops = data['shops'];
    return FavouriteIds(
      products: products is List
          ? products
              .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
              .whereType<int>()
              .toSet()
          : const {},
      shops: shops is List ? shops.map((e) => '$e').toSet() : const {},
    );
  }

  @override
  Future<void> add(String type, String id) async {
    await _client.post('/api/favourites',
        body: {'type': type, 'id': id}, auth: true);
  }

  @override
  Future<void> remove(String type, String id) async {
    await _client.delete('/api/favourites/$type/${Uri.encodeComponent(id)}',
        auth: true);
  }

  Future<({List<SearchProduct> items, int lastPage})> fetchProducts(
      {int page = 1}) async {
    final response = await _client.get('/api/favourites',
        query: {'type': 'product', 'page': '$page'}, auth: true);
    return (
      items: parseList(response['data'], SearchProduct.fromJson),
      lastPage: _lastPage(response),
    );
  }

  Future<({List<Seller> items, int lastPage})> fetchShops(
      {int page = 1}) async {
    final response = await _client.get('/api/favourites',
        query: {'type': 'shop', 'page': '$page'}, auth: true);
    return (
      items: parseList(response['data'], Seller.fromJson),
      lastPage: _lastPage(response),
    );
  }

  static int _lastPage(Map<String, dynamic> response) {
    final meta = response['meta'];
    final last = meta is Map ? meta['last_page'] : null;
    return last is num ? last.toInt() : 1;
  }
}
