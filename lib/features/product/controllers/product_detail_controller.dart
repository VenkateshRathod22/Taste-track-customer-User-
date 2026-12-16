import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/option_selection.dart';
import '../../../core/catalog/product_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../cart/add_to_cart.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/store_status.dart';

/// Why the product page couldn't show a product.
enum ProductLoadError { none, invalid, notFound, failed }

/// The recommendation rail a product page shows under the product.
enum ProductRail { similar, frequentlyBought }

class ProductDetailController extends GetxController {
  /// [productIdParam] is captured when the route is pushed — reading
  /// `Get.parameters` later would return whatever page is on top now.
  ProductDetailController({
    required String productIdParam,
    this.rail = ProductRail.similar,
  }) : id = productIdParam;

  /// Cart quantity ceiling, shared with the stepper and the cart.
  static const maxQty = CartController.maxLineQty;

  final String id;

  /// Only this rail is fetched (the generic page shows similar items, the
  /// grocery page frequently-bought-together).
  final ProductRail rail;

  final qty = 1.obs;
  final image = 0.obs;
  final product = Rxn<ProductDetail>();
  final similarProducts = <SearchProduct>[].obs;
  final frequentlyBoughtTogether = <SearchProduct>[].obs;
  final isLoading = true.obs;
  final error = ProductLoadError.none.obs;
  String imageDemo =
      "data:image/jpeg;base64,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";
  final otherImageUrls = [
    "imageDemo",
    "imageDemo",
    "imageDemo",
    "imageDemo",
    "imageDemo",
  ].obs;

  /// Chosen option ids per option group id (see [OptionSelection]).
  final selections = <int, Set<int>>{}.obs;

  /// Set after a tap on Add with a required group still empty, so the
  /// group is highlighted.
  final showValidation = false.obs;

  ProductRepository get _products => Get.find<ProductRepository>();
  CartController get _cart => Get.find<CartController>();

  int? get productId => int.tryParse(id);

  String? get heroImageUrl {
    final detail = product.value;
    if (detail == null) return null;
    if (detail.imageUrls.isNotEmpty) {
      final index = image.value.clamp(0, detail.imageUrls.length - 1);
      return detail.imageUrls[index];
    }
    return detail.summary.imageUrl;
  }

  List<String> get imageUrls => product.value?.imageUrls ?? const [];

  String? get sellerSlug {
    final detail = product.value;
    final slug = detail?.sellerSlug ?? detail?.summary.sellerSlug;
    return (slug == null || slug.isEmpty) ? null : slug;
  }

  /// The basket this product goes in (shared rule, [basketFor]).
  BasketRef? get basket {
    final detail = product.value;
    if (detail == null) return null;
    return basketFor(
      sellerSlug: sellerSlug,
      module: detail.summary.sellerModule,
      official: detail.summary.official,
    );
  }

  /// The store's last known status (from this product's seller block).
  StoreStatus? get storeStatus => StoreStatusRegistry.of(sellerSlug);

  /// False while the store is closed or paused — Add is disabled up front.
  /// Open now, or closed but taking scheduled orders.
  bool get storeCanOrder => storeStatus?.canTakeOrders ?? true;

  List<ProductOptionGroup> _groups = const [];

  /// Option groups (sizes, packs, add-ons) with their rules.
  List<ProductOptionGroup> get groups => _groups;

  bool get hasOptions => _groups.isNotEmpty;

  /// Kept for the screens: any choosable options at all.
  bool get hasVariants => hasOptions;

  OptionSelection get _selection => OptionSelection(_groups, selections);

  Set<int> selectedIn(ProductOptionGroup group) =>
      selections[group.id] ?? const <int>{};

  OptionGroupIssue? issueFor(ProductOptionGroup group) =>
      _selection.issueFor(group);

  bool canPickMore(ProductOptionGroup group) => _selection.canPickMore(group);

  List<int> get selectedOptionIds => _selection.selectedOptionIds;

  String? get variantLabel => _selection.summary;

  double get basePrice => product.value?.summary.priceValue ?? 0;

  double get unitPrice => _selection.unitPrice(basePrice);

  /// A choice changed the price from the listed one.
  bool get priceAdjusted => (unitPrice - basePrice).abs() > 0.004;

  bool get selectionComplete => _selection.isComplete;

  bool get canAddToCart {
    final detail = product.value;
    if (detail == null || detail.inStock != true) return false;
    if (detail.summary.priceValue == null) return false;
    if (!storeCanOrder) return false;
    return !_selection.hasUnfulfillableGroup;
  }

  /// Product-level tracked stock left after what's in the basket; null when
  /// untracked.
  int? get _productLeft {
    final shop = basket?.shopId;
    final pid = productId;
    final stock = product.value?.summary.stockQty;
    if (shop == null || pid == null || stock == null) return null;
    return _cart.remainingStock(shop, pid, stock);
  }

  /// Most the stepper may reach: [maxQty], a picked option's tracked stock,
  /// or what's left of the product's tracked stock.
  int get qtyLimit {
    var limit = maxQty;
    final option = _selection.limitingOption?.stockQty;
    if (option != null && option < limit) limit = option;
    final left = _productLeft;
    if (left != null && left < limit) limit = left;
    return limit < 1 ? 1 : limit;
  }

  /// Units of the current configuration already in the basket.
  int get cartQty {
    final shop = basket?.shopId;
    final pid = productId;
    if (shop == null || pid == null) return 0;
    return _cart.qtyFor(shop, pid, optionIds: selectedOptionIds);
  }

  @override
  void onInit() {
    super.onInit();
    loadProduct();
  }

  Future<void> loadProduct() async {
    final parsedId = productId;
    if (parsedId == null) {
      error.value = ProductLoadError.invalid;
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    error.value = ProductLoadError.none;

    try {
      final detail = await _products.fetchProduct(parsedId);
      product.value = detail;
      if (detail == null) {
        error.value = ProductLoadError.notFound;
      } else {
        _groups = OptionSelection.groupsFor(detail);
        selections.assignAll(OptionSelection.defaultsFor(_groups));
      }
    } catch (_) {
      error.value = ProductLoadError.failed;
    } finally {
      isLoading.value = false;
    }

    // The rail loads on its own: the product renders without waiting.
    if (product.value != null) _loadRail(parsedId);
  }

  Future<void> _loadRail(int parsedId) async {
    final zoneId = Get.isRegistered<ZoneRepository>()
        ? Get.find<ZoneRepository>().activeZone?.id
        : null;
    switch (rail) {
      case ProductRail.similar:
        similarProducts
            .assignAll(await _products.fetchSimilar(parsedId, zoneId: zoneId));
      case ProductRail.frequentlyBought:
        frequentlyBoughtTogether.assignAll(await _products
            .fetchFrequentlyBoughtTogether(parsedId, zoneId: zoneId));
    }
  }

  void toggleOption(ProductOptionGroup group, ProductOption option) {
    final next = _selection.toggle(group, option);
    if (next == null) return;
    selections.assignAll(next);
    // A smaller pool than the quantity already chosen: bring it down.
    if (qty.value > qtyLimit) {
      qty.value = qtyLimit;
      notifyStockLimit();
    }
  }

  void decrementQty() => qty.value = (qty.value - 1).clamp(1, maxQty);

  void incrementQty() {
    if (qty.value >= qtyLimit) {
      if (qtyLimit < maxQty) notifyStockLimit();
      return;
    }
    qty.value = qty.value + 1;
  }

  /// "Only 2 left of Large" — the server would refuse more at checkout.
  void notifyStockLimit() {
    if (Get.key.currentContext == null) return;
    final option = _selection.limitingOption;
    final left = _productLeft;
    final detail = product.value;
    final String body;
    if (left != null &&
        detail?.summary.stockQty != null &&
        (option?.stockQty == null || option!.stockQty! > left)) {
      body = l10n.optStockOnlyLeft(
          detail!.summary.stockQty!, detail.summary.title);
    } else if (option != null) {
      body = l10n.optStockOnlyLeft(option.stockQty!, option.name);
    } else {
      return;
    }
    RapidToast.warning(body, title: l10n.optStockLimitTitle);
  }

  void selectImage(int index) => image.value = index;

  /// Adds the loaded product at the selected [qty] and options to its
  /// store's basket. False (and highlights the groups) when a required
  /// choice is missing; false when the product can't be added at all.
  bool addToCart({String? shopName}) {
    final detail = product.value;
    final parsedId = productId;
    final target = basket;
    if (detail == null || parsedId == null || target == null) return false;
    if (!canAddToCart) return false;
    if (!_selection.isComplete) {
      showValidation.value = true;
      return false;
    }
    final left = _productLeft;
    if (left != null && left <= 0) {
      notifyStockLimit();
      return false;
    }

    final price = unitPrice;
    if (price < 0) return false;

    final seller = detail.summary.seller.trim();
    _cart.addItem(
      shopId: target.shopId,
      shopKind: target.kind,
      productId: parsedId,
      title: detail.summary.title,
      price: price,
      qty: qty.value.clamp(1, qtyLimit),
      unit: detail.summary.packSize ?? detail.summary.categoryLabel ?? '',
      imageUrl: heroImageUrl ?? detail.summary.imageUrl,
      shopName: shopName ?? seller,
      variantLabel: variantLabel,
      optionIds: selectedOptionIds,
      requiresPrescription: detail.summary.requiresPrescription,
      stockQty: detail.summary.stockQty,
    );
    showValidation.value = false;
    return true;
  }

  /// +1 / −1 on the line with the current configuration.
  void changeCartQty(int delta) {
    final shop = basket?.shopId;
    final pid = productId;
    if (shop == null || pid == null) return;
    if (delta > 0) {
      final optionLeft = _selection.limitingOption?.stockQty;
      final atOptionLimit = optionLeft != null && cartQty >= optionLeft;
      if (_productLeft == 0 || atOptionLimit || cartQty >= maxQty) {
        notifyStockLimit();
        return;
      }
    }
    _cart.changeQtyByProductId(shop, pid, delta, optionIds: selectedOptionIds);
  }
}
