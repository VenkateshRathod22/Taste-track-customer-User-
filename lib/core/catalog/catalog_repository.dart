import 'package:get/get.dart';

import '../network/api_client.dart';
import '../network/api_media.dart';
import '../../features/categories/data/categories.dart';

class CatalogRepository extends GetxService {
  CatalogRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  final Map<String, List<CategoryItem>> _cacheByModule = {};

  /// Module of every category slug seen so far, subcategories included.
  final Map<String, String> _moduleBySlug = {};

  static const _allKey = '_all';

  /// Pass [module] (e.g. 'grocery', 'pharmacy', 'shops', 'food') to scope
  /// the result to that home module; omit for the full unscoped tree.
  Future<List<CategoryItem>> fetchCategories(
      {String? module, bool force = false}) async {
    final key = module ?? _allKey;
    if (!force && _cacheByModule.containsKey(key)) return _cacheByModule[key]!;

    final response = await _api.get(
      '/api/categories',
      query: module != null ? {'module': module} : null,
    );
    // An empty list is a real answer: screens show their empty state rather
    // than departments this install doesn't have.
    final items = parseList(response['data'], CategoryItem.fromJson);
    _cacheByModule[key] = items;
    _indexModules(response['data']);
    return items;
  }

  void _indexModules(Object? raw) {
    if (raw is! List) return;
    for (final entry in raw.whereType<Map>()) {
      final slug = entry['slug'];
      final module = entry['module'];
      if (slug is String && module is String) _moduleBySlug[slug] = module;
      _indexModules(entry['subcategories']);
    }
  }

  /// The module ('pharmacy', 'grocery', …) a category slug belongs to, when
  /// its catalog has been loaded.
  String? moduleOf(String slug) => _moduleBySlug[slug];

  /// Loads the pharmacy catalog once so its subcategories are recognised.
  Future<void> ensureModule(String module) async {
    if (_cacheByModule.containsKey(module)) return;
    try {
      await fetchCategories(module: module);
    } catch (_) {}
  }

  CategoryItem? findBySlug(String slug) {
    for (final list in _cacheByModule.values) {
      for (final item in list) {
        if (item.id == slug) return item;
      }
    }
    return null;
  }
}
