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
