import 'package:get/get.dart';

import '../../../core/catalog/shop_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../categories/data/categories.dart';
import '../data/sellers.dart';

class SellersController extends GetxController {
  final shops = <Seller>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  /// "Open now" chip: asks the server for open stores only.
  final openNow = false.obs;
  int _loadSeq = 0;

  /// No delivery zone yet — the screen asks for a location.
  final needsLocation = false.obs;

  static const _perPage = 30;
  int _page = 1;
  int _total = 0;
  final isLoadingMore = false.obs;
  final loadMoreFailed = false.obs;

  bool get hasMore => shops.length < _total;

  ShopRepository get _shops => Get.find<ShopRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();

  /// Set when opened from a category page's "See all N stores".
  CategoryItem? category;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is CategoryItem) category = args;
    loadShops();
  }

  void toggleOpenNow() {
    openNow.toggle();
    loadShops();
  }

  Future<void> loadShops() async {
    final seq = ++_loadSeq;
    isLoading.value = true;
    error.value = '';

    loadMoreFailed.value = false;
    try {
      final zoneId = _zones.activeZone?.id;
      needsLocation.value = zoneId == null;
      if (zoneId == null) {
        shops.clear();
        return;
      }

      final page = await _fetchPage(zoneId, 1);
      final items = page.items;
      if (seq != _loadSeq) return;
      _page = 1;
      _total = page.total;
      // Closed stores stay browsable, after the open ones.
      shops.assignAll(openNow.value
          ? items.where((s) => s.canOrder).toList()
          : openFirst(items));
    } catch (e) {
      if (seq != _loadSeq) return;
      error.value = e.toString();
      shops.clear();
    } finally {
      if (seq == _loadSeq) isLoading.value = false;
    }
  }

  Future<({List<Seller> items, int total})> _fetchPage(int zoneId, int page) =>
      _shops.fetchShopsPage(
        zoneId: zoneId,
        category: category?.id,
        module: category == null ? 'shops' : null,
        openNow: openNow.value,
        perPage: _perPage,
        page: page,
      );

  /// Next page when the list nears its end (the server sorts open stores
  /// first, so pages keep that order).
  Future<void> loadMore() async {
    final zoneId = _zones.activeZone?.id;
    if (!hasMore || isLoading.value || isLoadingMore.value || zoneId == null) {
      return;
    }
    final seq = _loadSeq;
    isLoadingMore.value = true;
    loadMoreFailed.value = false;
    try {
      final page = await _fetchPage(zoneId, _page + 1);
      if (seq != _loadSeq) return;
      final seen = shops.map((s) => s.id).toSet();
      final fresh = page.items.where((s) => !seen.contains(s.id));
      shops.addAll(openNow.value ? fresh.where((s) => s.canOrder) : fresh);
      _page++;
      _total = page.items.isEmpty ? shops.length : page.total;
    } catch (_) {
      if (seq == _loadSeq) loadMoreFailed.value = true;
    } finally {
      if (seq == _loadSeq) isLoadingMore.value = false;
    }
  }
}
