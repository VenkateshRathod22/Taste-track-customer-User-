import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/option_selection.dart';
import '../../../core/catalog/restaurant_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/add_to_cart.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../sellers/widgets/store_availability_banner.dart';

export '../../../core/catalog/option_selection.dart' show OptionGroupIssue;

/// Why a group can't be submitted yet (kept for the dish screen's wording).
typedef DishGroupIssue = OptionGroupIssue;

/// The option sheet: pick a dish's (or any product's) option groups, then
/// add it to its store's basket.
///
/// Each distinct configuration is its own cart line: with a Small pizza in
/// the cart, picking Large shows "Add item" (a new line); the stepper only
/// appears when the current picks match a line already in the cart.
class DishCustomizeController extends GetxController {
  /// [dishId] is captured at construction (sheet or deep-link route) —
  /// reading `Get.parameters` later would return whatever route is on top.
  DishCustomizeController({String? dishId})
      : id = dishId ?? Get.parameters['id'] ?? '';

  final String id;

  final product = Rxn<ProductDetail>();
  final isLoading = true.obs;
  final error = ''.obs;

  /// The dish couldn't be fetched (offline, server error), unlike a
  /// missing dish: the screen offers Retry.
  final loadFailed = false.obs;
  final qty = 1.obs;

  /// Chosen option ids per group id.
  final selections = <int, Set<int>>{}.obs;
  final notes = ''.obs;

  /// Set after a failed Add tap so unmet groups get highlighted.
  final showValidation = false.obs;

  /// "Only 2 left of Large" after the quantity hit a stock limit; cleared
  /// on the next change.
  final stockNotice = RxnString();

  /// Same ceiling as the cart.
  static const maxQty = CartController.maxLineQty;

  RestaurantRepository get _restaurants => Get.find<RestaurantRepository>();
  CartController get _cart => Get.find<CartController>();

  int? get productId => int.tryParse(id);

  /// The basket this product goes in — the shared rule ([basketFor]):
  /// `food:` for restaurants, `grocery:` for the official store, `shop:`
  /// otherwise.
  BasketRef? get basket {
    final detail = product.value;
    if (detail == null) return null;
    return basketFor(
      sellerSlug: detail.sellerSlug ?? detail.summary.sellerSlug,
      module: detail.summary.sellerModule,
      official: detail.summary.official,
    );
  }

  String? get shopId => basket?.shopId;

  List<ProductOptionGroup> _groups = const [];

  /// The option groups shown (API groups + plain legacy variants).
  List<ProductOptionGroup> get groups => _groups;

  OptionSelection get _selection => OptionSelection(_groups, selections);

  Set<int> selectedIn(ProductOptionGroup group) =>
      selections[group.id] ?? const <int>{};

  bool isSelected(ProductOptionGroup group, ProductOption option) =>
      selectedIn(group).contains(option.id);

  /// Null when [group] is satisfied.
  DishGroupIssue? issueFor(ProductOptionGroup group) =>
      _selection.issueFor(group);

  /// Sold out, or a group nobody can satisfy (every option switched off or
  /// sold out): the product can't be ordered.
  bool get hasUnfulfillableGroup =>
      product.value?.inStock == false ||
      product.value?.optionsAvailable == false ||
      _selection.hasUnfulfillableGroup;

  bool get canAdd =>
      product.value != null && !hasUnfulfillableGroup && _selection.isComplete;

  bool canPickMore(ProductOptionGroup group) => _selection.canPickMore(group);

  double get basePrice => product.value?.summary.priceValue ?? 0;

  double get unitPrice => _selection.unitPrice(basePrice);

  double get totalPrice => unitPrice * qty.value;

  /// Chosen option ids, for the server to reprice from.
  List<int> get selectedOptionIds => _selection.selectedOptionIds;

  String? get variantSummary => _selection.summary;

  /// Product-level tracked stock left after what's already in the basket;
  /// null when untracked.
  int? get _productLeft {
    final shop = shopId;
    final pid = productId;
    final stock = product.value?.summary.stockQty;
    if (shop == null || pid == null || stock == null) return null;
    return _cart.remainingStock(shop, pid, stock);
  }

  /// Most the new-line quantity may reach: [maxQty], a picked option's
  /// tracked stock, or what's left of the product's tracked stock.
  int get qtyLimit {
    var limit = maxQty;
    final option = _selection.limitingOption?.stockQty;
    if (option != null && option < limit) limit = option;
    final left = _productLeft;
    if (left != null && left < limit) limit = left;
    return limit < 1 ? 1 : limit;
  }

  String? _limitMessage() {
    final option = _selection.limitingOption;
    final left = _productLeft;
    final stock = product.value?.summary.stockQty;
    if (left != null && stock != null && (option?.stockQty ?? 1 << 30) > left) {
      return l10n.optStockOnlyLeft(stock, product.value!.summary.title);
    }
    if (option != null) {
      return l10n.optStockOnlyLeft(option.stockQty!, option.name);
    }
    return null;
  }

  /// The cart line with exactly the current configuration, or -1.
  int get cartIndex {
    final shop = shopId;
    final dishId = productId;
    if (shop == null || dishId == null) return -1;
    final probe = CartItem(
      productId: dishId,
      title: '',
      price: 0,
      qty: 0,
      optionIds: selectedOptionIds,
    );
    return (_cart.cartFor(shop)?.items ?? const [])
        .indexWhere((item) => item.matches(probe));
  }

  /// Quantity of the current configuration in the cart (0 = not added yet,
  /// so the sheet offers "Add item" for a new line).
  int get cartQty {
    final shop = shopId;
    final index = cartIndex;
    if (shop == null || index == -1) return 0;
    return _cart.cartFor(shop)!.items[index].qty;
  }

  @override
  void onInit() {
    super.onInit();
    loadProduct();
  }

  Future<void> loadProduct() async {
    final id = productId;
    if (id == null) {
      error.value = l10n.dishInvalid;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    error.value = '';
    loadFailed.value = false;

    try {
      final detail = await _restaurants.fetchMenuItem(id);
      product.value = detail;
      if (detail == null) {
        error.value = l10n.dishNotFound;
      } else {
        _groups = OptionSelection.groupsFor(detail);
        selections.assignAll(OptionSelection.defaultsFor(_groups));
      }
    } catch (_) {
      // Distinct from "not found": offline / server error, with Retry.
      product.value = null;
      error.value = l10n.dishLoadFailed;
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void toggleOption(ProductOptionGroup group, ProductOption option) {
    final next = _selection.toggle(group, option);
    if (next == null) return;
    selections.assignAll(next);
    _clampQtyToStock();
  }

  void _clampQtyToStock() {
    if (qty.value > qtyLimit) {
      qty.value = qtyLimit;
      stockNotice.value = _limitMessage();
    } else {
      stockNotice.value = null;
    }
  }

  void setNotes(String value) => notes.value = value;

  void decrementQty() {
    qty.value = (qty.value - 1).clamp(1, maxQty);
    stockNotice.value = null;
  }

  void incrementQty() {
    if (qty.value >= qtyLimit) {
      stockNotice.value = _limitMessage();
      return;
    }
    qty.value = (qty.value + 1).clamp(1, maxQty);
  }

  void incrementCartQty() {
    final shop = shopId;
    final index = cartIndex;
    if (shop == null || index == -1) return;
    final item = _cart.cartFor(shop)!.items[index];
    // The cart line's own options cap it, then the product's stock.
    final limit = _selection.limitAmong(item.optionIds);
    if (limit != null && item.qty >= limit.stockQty!) {
      stockNotice.value = l10n.optStockOnlyLeft(limit.stockQty!, limit.name);
      return;
    }
    final left = _productLeft;
    if (left != null && left <= 0) {
      stockNotice.value = _limitMessage();
      return;
    }
    _cart.changeQty(shop, item, 1);
  }

  void decrementCartQty() {
    final shop = shopId;
    final index = cartIndex;
    if (shop == null || index == -1) return;
    stockNotice.value = null;
    _cart.changeQty(shop, _cart.cartFor(shop)!.items[index], -1);
  }

  void addToOrder() {
    if (!canAdd) {
      showValidation.value = true;
      return;
    }
    final detail = product.value;
    final target = basket;
    if (detail == null || target == null) return;
    if (StoreAvailabilityBanner.blockIfKnownUnavailable(
        detail.sellerSlug ?? detail.summary.sellerSlug)) {
      return;
    }
    final left = _productLeft;
    if (left != null && left <= 0) {
      stockNotice.value = _limitMessage();
      return;
    }

    // Capture before closing — cart update must not rebuild this sheet's Obx
    // after Get.delete removes the controller from DI.
    final shopName = detail.summary.seller;
    final productId = detail.summary.id;
    final title = detail.summary.title;
    final price = unitPrice;
    final addQty = qty.value.clamp(1, qtyLimit);
    final imageUrl = detail.summary.imageUrl;
    final variantLabel = variantSummary;
    final optionIds = List<int>.from(selectedOptionIds);
    final note = notes.value.trim().isEmpty ? null : notes.value.trim();
    final requiresRx = detail.summary.requiresPrescription;
    final stockQty = detail.summary.stockQty;

    AppNav.back();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _cart.addItem(
        shopId: target.shopId,
        shopKind: target.kind,
        shopName: shopName,
        productId: productId,
        title: title,
        price: price,
        qty: addQty,
        imageUrl: imageUrl,
        variantLabel: variantLabel,
        optionIds: optionIds,
        notes: note,
        requiresPrescription: requiresRx,
        stockQty: stockQty,
      );
    });
  }
}
