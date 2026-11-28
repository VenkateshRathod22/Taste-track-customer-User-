import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/orders/models/review_prompt.dart';
import '../../../core/orders/order_repository.dart';

class RateController extends GetxController {
  /// Server-side limit on the rating comment.
  static const maxCommentLength = 1000;

  final sellerRating = 0.obs;
  final deliveryRating = 0.obs;
  final comment = TextEditingController();
  final order = Rxn<CustomerOrder>();
  final submitting = false.obs;

  /// The order loads before anything can be rated: without it the rider
  /// section (and so the rider rating) silently disappears.
  final isLoading = true.obs;
  final loadError = ''.obs;

  /// Optional per-product stars, keyed by product id (0 = not rated).
  final itemRatings = <int, int>{}.obs;

  /// Read once in [onInit] — `Get.parameters` follows the top route.
  late final String orderId;

  OrderRepository get _orders => Get.find<OrderRepository>();

  @override
  void onInit() {
    super.onInit();
    orderId = Get.parameters['id'] ?? '';
    // An inline star tap (orders list, delivered order) arrives pre-chosen.
    final args = Get.arguments;
    final stars = args is Map ? args['stars'] : null;
    if (stars is int && stars >= 1 && stars <= 5) sellerRating.value = stars;
    _load();
  }

  Future<void> _load() async {
    final id = int.tryParse(orderId);
    if (id == null) {
      loadError.value = l10n.trackingNotFound;
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    loadError.value = '';
    try {
      order.value = await _orders.loadOrder(id);
    } on ApiException catch (e) {
      loadError.value = e.statusCode == 404
          ? l10n.trackingNotFound
          : '${l10n.trackingLoadFailed} ${e.message}';
    } catch (_) {
      loadError.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retry() => _load();

  void setSellerRating(int rating) => sellerRating.value = rating;

  void setDeliveryRating(int rating) => deliveryRating.value = rating;

  void setItemRating(int productId, int rating) =>
      itemRatings[productId] = rating;

  /// One entry per product still in the catalogue — a deleted product (null
  /// id) or a lab test can't be reviewed.
  List<CustomerOrderItem> get reviewableItems {
    final seen = <int>{};
    return (order.value?.items ?? const <CustomerOrderItem>[])
        .where((i) => i.productId != null && seen.add(i.productId!))
        .toList(growable: false);
  }

  Future<void> submit() async {
    final id = int.tryParse(orderId);
    if (id == null || submitting.value || order.value == null) return;
    if (sellerRating.value == 0) {
      _toast(l10n.ratePickStars);
      return;
    }
    submitting.value = true;
    try {
      await _orders.rate(
        id,
        sellerRating: sellerRating.value,
        riderRating: order.value?.rider != null ? deliveryRating.value : null,
        comment: comment.text,
        items: [
          for (final entry in itemRatings.entries)
            if (entry.value > 0)
              ItemRatingInput(productId: entry.key, rating: entry.value),
        ],
      );
      // Back to whoever opened rating (tracking or My orders) with `true`,
      // so it refreshes and stops offering "Rate order" — instead of
      // stacking a fresh Home on top of them.
      // An earlier toast would otherwise swallow this Get.back().
      RapidToast.dismiss();
      Get.back(result: true);
      _toast(l10n.rateThanks);
    } on ApiException catch (error) {
      if (error.statusCode == 409) {
        // Already rated (double tap, or rated from the review sheet).
        RapidToast.dismiss();
        Get.back(result: true);
        return;
      }
      _toast(error.message);
    } catch (_) {
      _toast(l10n.rateFailed);
    } finally {
      submitting.value = false;
    }
  }

  void _toast(String message) {
    RapidToast.error(message);
  }

  @override
  void onClose() {
    comment.dispose();
    super.onClose();
  }
}
