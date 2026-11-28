import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/catalog/product_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../categories/data/categories.dart';
import '../../search/data/search_products.dart';

class GroceryCategoryController extends GetxController {
  /// The aisle slug and title are captured when the route is pushed:
  /// `Get.parameters` / `Get.arguments` change with later navigation, so a
  /// Retry after product → back would otherwise load the product's id.
  GroceryCategoryController()
      : categorySlug = Get.arguments is CategoryItem
            ? (Get.arguments as CategoryItem).id
            : (Get.parameters['id'] ?? ''),
        _passed = Get.arguments is CategoryItem
            ? Get.arguments as CategoryItem
            : null;

  final String categorySlug;
  final CategoryItem? _passed;

  final isLoading = true.obs;

  /// No delivery zone yet — the screen asks for a location.
  final needsLocation = false.obs;

  /// The fetch failed (offline / server error) — the screen offers Retry
  /// instead of saying the aisle is empty.
  final loadFailed = false.obs;
  final products = <SearchProduct>[].obs;
  final category = Rxn<CategoryItem>();

  ProductRepository get _products => Get.find<ProductRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();

  String get title => category.value?.label ?? categorySlug;

  @override
  void onInit() {
    super.onInit();
    if (_passed != null) category.value = _passed;
    loadProducts();
  }

  Future<void> loadProducts() async {
    final slug = categorySlug;
    if (slug.isEmpty) {
      products.clear();
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    loadFailed.value = false;
    needsLocation.value = false;

    try {
      final zoneId = _zones.activeZone?.id;
      if (zoneId == null) {
        products.clear();
        needsLocation.value = true;
        return;
      }

      final page = await _products.fetchProductsPage(
        category: slug,
        official: true,
        zoneId: zoneId,
        perPage: _perPage,
      );
      final items = page.items;
      _zoneId = zoneId;
      _page = page.currentPage;
      _lastPage = page.lastPage;

      products.assignAll(items);
      if (items.isNotEmpty) {
        _ensureCategoryLabel(slug, items.first.categoryLabel);
      }
    } catch (_) {
      loadFailed.value = true;
      products.clear();
    } finally {
      isLoading.value = false;
    }
  }

  static const _perPage = 40;
  int _page = 1;
  int _lastPage = 1;
  int? _zoneId;
  final isLoadingMore = false.obs;
  final loadMoreFailed = false.obs;

  bool get hasMore => _page < _lastPage;

  /// Next page of the aisle, when the grid nears its end.
  Future<void> loadMore() async {
    final zoneId = _zoneId;
    if (!hasMore || isLoadingMore.value || isLoading.value || zoneId == null) {
      return;
    }
    isLoadingMore.value = true;
    loadMoreFailed.value = false;
    try {
      final page = await _products.fetchProductsPage(
        category: categorySlug,
        official: true,
        zoneId: zoneId,
        perPage: _perPage,
        page: _page + 1,
      );
      final seen = products.map((p) => p.id).toSet();
      products.addAll(page.items.where((p) => !seen.contains(p.id)));
      _page = page.currentPage;
      _lastPage = page.lastPage;
    } catch (_) {
      loadMoreFailed.value = true;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _ensureCategoryLabel(String slug, String? label) {
    if (category.value != null) return;
    category.value = CategoryItem(
      id: slug,
      image: '',
      label: (label != null && label.isNotEmpty) ? label : slug,
      bg: const Color(0xFFF7FAF7),
    );
  }
}
