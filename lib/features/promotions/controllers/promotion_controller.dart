import 'dart:async';

import 'package:get/get.dart';

import '../../../core/catalog/product_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/network/api_exception.dart';
import '../../search/data/search_products.dart';
import '../data/promotion_repository.dart';
import '../models/promotion_detail.dart';

enum PromotionLoadError { none, notFound, failed }

class PromotionController extends GetxController {
  PromotionController({PromotionRepository? repository})
      : _repository = repository ?? Get.find<PromotionRepository>();

  final PromotionRepository _repository;
  final products = <SearchProduct>[].obs;

  final isLoading = true.obs;
  final error = PromotionLoadError.none.obs;
  final promotion = Rxn<PromotionDetail>();

  /// No delivery zone yet — the page asks for a location.
  final needsLocation = false.obs;

  /// Ticks every second while the offer has an end time, for the countdown.
  final now = DateTime.now().obs;
  Timer? _ticker;

  ProductRepository get _products => Get.find<ProductRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();

  /// Read once: `Get.parameters` follows whichever route is on top.
  late final int id;

  @override
  void onInit() {
    super.onInit();
    id = int.tryParse(Get.parameters['id'] ?? '') ?? 0;
    loadPromotion();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }

  void _startTicker() {
    _ticker?.cancel();
    final detail = promotion.value;
    if (detail?.endsAt == null && detail?.startsAt == null) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      now.value = DateTime.now();
      if (detail!.hasEnded(now.value)) _ticker?.cancel();
    });
  }

  Future<void> loadPromotion() async {
    if (id < 1) {
      error.value = PromotionLoadError.notFound;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    error.value = PromotionLoadError.none;

    try {
      final detail = await _repository.fetchPromotion(id);
      promotion.value = detail;
      now.value = DateTime.now();
      _startTicker();
      products.assignAll(await _loadProducts(detail));
    } on ApiException catch (e) {
      error.value = e.statusCode == 404
          ? PromotionLoadError.notFound
          : PromotionLoadError.failed;
      products.clear();
    } catch (_) {
      error.value = PromotionLoadError.failed;
      products.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Only items the promotion actually covers: its products, else its
  /// categories — never unrelated "featured" filler.
  Future<List<SearchProduct>> _loadProducts(PromotionDetail detail) async {
    final zoneId = _zones.activeZone?.id;
    needsLocation.value = zoneId == null;
    if (zoneId == null) return const [];

    if (detail.productIds.isNotEmpty) {
      // Up to 100 targeted products in one request (the API's limit).
      return _products.fetchByIds(detail.productIds, zoneId: zoneId);
    }

    if (detail.categorySlugs.isNotEmpty) {
      final slugs = detail.categorySlugs.take(4).toList();
      final perCategory = (100 / slugs.length).floor().clamp(20, 100);
      final pages = await Future.wait(
        slugs.map(
          (slug) => _products.fetchProducts(
              category: slug, zoneId: zoneId, perPage: perCategory),
        ),
      );
      final seen = <int>{};
      return [
        for (final page in pages)
          for (final product in page)
            if (seen.add(product.id)) product,
      ];
    }

    return const [];
  }
}
