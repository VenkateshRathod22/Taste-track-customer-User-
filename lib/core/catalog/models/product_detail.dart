import '../../../features/search/data/search_products.dart';
import '../../network/api_media.dart';

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    required this.value,
    this.priceDelta = 0,
    this.stockQty,
    this.isAvailable = true,
    this.optionGroupId,
  });

  final int id;
  final String name;
  final String value;
  final double priceDelta;

  /// The option group this row belongs to; null for a plain (legacy)
  /// variant outside any group.
  final int? optionGroupId;

  /// Units left when the seller tracks this variant's stock; null when it
  /// isn't tracked (never runs out).
  final int? stockQty;

  /// False when the seller switched this variant off or it is sold out. The
  /// server rejects orders that include it, so the UI disables it rather
  /// than hiding it.
  final bool isAvailable;

  /// Tracked and at zero — shown disabled as "Out of stock".
  bool get isOutOfStock => stockQty != null && stockQty! <= 0;

  bool get isPurchasable => isAvailable && !isOutOfStock;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: _asInt(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      value: json['value'] as String? ?? '',
      priceDelta: _asDouble(json['price_delta']),
      stockQty: _asInt(json['stock_qty']),
      isAvailable: _asBool(json['is_available'], fallback: true),
      optionGroupId: _asInt(json['option_group_id']),
    );
  }
}

/// One choice inside a [ProductOptionGroup] (e.g. "Large", "Extra cheese").
class ProductOption {
  const ProductOption({
    required this.id,
    required this.name,
    this.priceDelta = 0,
    this.isAvailable = true,
    this.stockQty,
  });

  final int id;
  final String name;
  final double priceDelta;

  /// False when switched off or sold out (the server folds stock in).
  final bool isAvailable;

  /// Units left when tracked; null = not tracked (unlimited).
  final int? stockQty;

  /// Tracked and at zero — shown disabled as "Out of stock".
  bool get isOutOfStock => stockQty != null && stockQty! <= 0;

  bool get isPurchasable => isAvailable && !isOutOfStock;

  factory ProductOption.fromJson(Map<String, dynamic> json) {
    return ProductOption(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] ?? json['value'] ?? '').toString(),
      priceDelta: _asDouble(json['price_delta']),
      isAvailable: _asBool(json['is_available'], fallback: true),
      stockQty: _asInt(json['stock_qty']),
    );
  }
}

/// A set of add-ons or choices for a dish, with the same selection rules
/// `OrderPricingService::assertRequiredGroupsSatisfied` enforces server-side:
/// a required group needs at least one pick, [maxSelect] caps the picks, and
/// [minSelect] applies once anything in the group is picked.
class ProductOptionGroup {
  const ProductOptionGroup({
    required this.id,
    required this.name,
    this.isRequired = false,
    this.minSelect = 0,
    this.maxSelect,
    this.options = const [],
  });

  final int id;
  final String name;
  final bool isRequired;
  final int minSelect;

  /// Null means "no upper limit".
  final int? maxSelect;
  final List<ProductOption> options;

  /// A single-choice group renders as radio buttons.
  bool get isSingleChoice => maxSelect == 1;

  /// The fewest picks that satisfy this group when it is in use.
  int get effectiveMin {
    final min = minSelect < 0 ? 0 : minSelect;
    if (isRequired && min < 1) return 1;
    return min;
  }

  List<ProductOption> get availableOptions =>
      options.where((o) => o.isPurchasable).toList(growable: false);

  factory ProductOptionGroup.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final max = _asInt(json['max_select']);
    return ProductOptionGroup(
      id: _asInt(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      isRequired: _asBool(json['is_required']),
      minSelect: _asInt(json['min_select']) ?? 0,
      maxSelect: (max == null || max <= 0) ? null : max,
      options: rawOptions is List
          ? rawOptions
              .whereType<Map>()
              .map((o) => ProductOption.fromJson(Map<String, dynamic>.from(o)))
              .where((o) => o.id > 0)
              .toList(growable: false)
          : const [],
    );
  }
}

/// A store offer on the product page: what it is, its label, and the
/// voucher code to copy when there is one.
class ProductOffer {
  const ProductOffer({required this.kind, required this.label, this.code});

  /// `free_delivery` / `promotion`.
  final String kind;
  final String label;
  final String? code;
}

/// "#3 in Pizza" (`rank`): opens the category's best sellers.
class ProductRank {
  const ProductRank({
    required this.position,
    required this.label,
    required this.categorySlug,
    required this.categoryName,
  });

  final int position;
  final String label;
  final String categorySlug;
  final String categoryName;

  static ProductRank? fromJson(Object? json) {
    if (json is! Map) return null;
    final category = json['category'];
    final position = _asInt(json['position']);
    final label = json['label']?.toString() ?? '';
    if (category is! Map || position == null || label.isEmpty) return null;
    return ProductRank(
      position: position,
      label: label,
      categorySlug: category['slug']?.toString() ?? '',
      categoryName: category['name']?.toString() ?? '',
    );
  }
}

/// One specification (`specs`): highlighted ones head the key-specs strip.
class ProductSpec {
  const ProductSpec({
    required this.key,
    required this.name,
    required this.value,
    this.unit,
    this.icon,
    this.highlight = false,
  });

  final String key;
  final String name;
  final String value;
  final String? unit;

  /// Phosphor icon name (`monitor`, `cpu`, …).
  final String? icon;
  final bool highlight;

  /// "13.3 in".
  String get display => unit == null || unit!.isEmpty ? value : '$value $unit';

  static ProductSpec? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key']?.toString() ?? '';
    final value = json['value']?.toString() ?? '';
    if (key.isEmpty || value.isEmpty) return null;
    final unit = json['unit']?.toString().trim();
    final icon = json['icon']?.toString().trim();
    return ProductSpec(
      key: key,
      name: json['name']?.toString() ?? key,
      value: value,
      unit: unit == null || unit.isEmpty ? null : unit,
      icon: icon == null || icon.isEmpty ? null : icon,
      highlight: _asBool(json['highlight']),
    );
  }
}

class ProductDetail {
  const ProductDetail({
    required this.summary,
    this.description,
    this.imageUrls = const [],
    this.variants = const [],
    this.optionGroups = const [],
    this.sellerSlug,
    this.sellerVerified = false,
    this.sellerReplyTime,
    this.inStock = true,
    this.optionsAvailable = true,
    this.shareUrl,
    this.offers = const [],
    this.sellerEta,
    this.rank,
    this.priceDrop = false,
    this.specs = const [],
  });

  final ProductRank? rank;

  /// "Lowest price in 30 days" (the price beats every earlier one).
  final bool priceDrop;
  final List<ProductSpec> specs;

  List<ProductSpec> get highlightSpecs =>
      specs.where((s) => s.highlight).toList(growable: false);

  final SearchProduct summary;

  /// The store's offers (product page coupon chips).
  final List<ProductOffer> offers;

  /// "20–35 min" — the delivery promise card.
  final String? sellerEta;

  /// Public share link (`share_url`, docs/ENGAGEMENT.md §Links); null from
  /// older backends — callers build one from the bootstrap.
  final String? shareUrl;
  final String? description;
  final List<String> imageUrls;
  final List<ProductVariant> variants;

  /// Dish add-on groups (sizes, toppings, sides). Empty for products that
  /// don't use them.
  final List<ProductOptionGroup> optionGroups;
  final String? sellerSlug;
  final bool sellerVerified;

  /// Human label like "1 hr"; null when the store has no reply-time data.
  final String? sellerReplyTime;
  final bool inStock;

  /// False when a required option group has nothing left to pick (every
  /// choice sold out) — the server then refuses the dish.
  final bool optionsAvailable;

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    final images = <String>[];
    final rawImages = json['images'];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is! Map) continue;
        final url = resolveMediaUrl(item['url'] as String?);
        if (url != null) images.add(url);
      }
    }

    final hero = resolveMediaUrl(json['hero_image_url'] as String?);
    if (hero != null && !images.contains(hero)) {
      images.insert(0, hero);
    }

    final seller = json['seller'];
    String? sellerSlug;
    var sellerVerified = false;
    String? sellerReplyTime;
    String? sellerEta;
    if (seller is Map) {
      final eta = seller['eta_label']?.toString().trim() ?? '';
      sellerEta = eta.isEmpty ? null : eta;
      sellerSlug = seller['slug'] as String?;
      sellerVerified = _asBool(seller['verified']);
      final reply = seller['reply_time']?.toString().trim() ?? '';
      sellerReplyTime = reply.isEmpty ? null : reply;
    }

    final rawGroups = json['option_groups'];

    return ProductDetail(
      summary: SearchProduct.fromJson(json),
      description: json['description'] as String?,
      imageUrls: images,
      variants: (json['variants'] is List)
          ? (json['variants'] as List)
              .whereType<Map>()
              .map((item) =>
                  ProductVariant.fromJson(Map<String, dynamic>.from(item)))
              .toList()
          : const [],
      optionGroups: rawGroups is List
          ? rawGroups
              .whereType<Map>()
              .map((g) =>
                  ProductOptionGroup.fromJson(Map<String, dynamic>.from(g)))
              .where((g) => g.options.isNotEmpty)
              .toList(growable: false)
          : const [],
      sellerSlug: sellerSlug,
      sellerVerified: sellerVerified,
      sellerReplyTime: sellerReplyTime,
      sellerEta: sellerEta,
      offers: [
        for (final o in json['offers'] as List? ?? const [])
          if (o is Map && (o['label'] as String? ?? '').isNotEmpty)
            ProductOffer(
              kind: o['kind'] as String? ?? 'promotion',
              label: o['label'] as String,
              code: (o['code'] as String?)?.trim().isEmpty ?? true
                  ? null
                  : (o['code'] as String).trim(),
            ),
      ],
      rank: ProductRank.fromJson(json['rank']),
      priceDrop: _asBool(json['price_drop']),
      specs: [
        for (final s in json['specs'] as List? ?? const [])
          if (ProductSpec.fromJson(s) case final spec?) spec,
      ],
      inStock: json['in_stock'] as bool? ?? true,
      optionsAvailable: _asBool(json['options_available'], fallback: true),
      shareUrl: (json['share_url'] as String?)?.trim().isEmpty ?? true
          ? null
          : (json['share_url'] as String).trim(),
    );
  }
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final v = value.toLowerCase();
    if (v == 'true' || v == '1') return true;
    if (v == 'false' || v == '0') return false;
  }
  return fallback;
}
