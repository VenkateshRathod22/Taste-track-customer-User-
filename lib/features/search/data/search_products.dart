import '../../../core/network/api_media.dart';
import '../../../core/money/money.dart';
import '../../sellers/data/store_status.dart';

class SearchProduct {
  const SearchProduct({
    required this.id,
    required this.title,
    required this.seller,
    this.sellerSlug,
    this.sellerModule,
    required this.price,
    this.compare,
    this.discount,
    required this.rating,
    required this.reviews,
    this.stock,
    this.inStock = true,
    this.stockQty,
    this.hasOptions,
    this.official = false,
    this.ai = false,
    this.similarity,
    this.imageUrl,
    this.imageUrls = const [],
    this.priceValue,
    this.categorySlug,
    this.categoryLabel,
    this.requiresPrescription = false,
    this.packSize,
    this.manufacturer,
    this.isBrand = false,
    this.ribbon,
    this.signalKind,
    this.signalLabel,
    this.adId,
  });

  /// A sponsored result (marked "Ad"); taps are reported for its placement.
  final int? adId;
  bool get sponsored => adId != null;

  final int id;
  final String title;
  final String seller;

  /// Store slug from the API's `seller` block; groups cart lines per store.
  final String? sellerSlug;

  /// The store's module (`food`, `grocery`, …). Food dishes carry option
  /// groups, so they're added through the dish sheet, never directly.
  final String? sellerModule;
  final String price;
  final String? compare;
  final String? discount;
  final double rating;
  final int reviews;

  /// Server-provided stock label (display only — never compare it).
  final String? stock;

  /// From the API's `in_stock` flag; use this for logic.
  final bool inStock;

  /// Units left when the product's stock is tracked; null when it isn't
  /// (never runs out). Caps add-to-cart quantities.
  final int? stockQty;

  /// True when the product has option groups (sizes, add-ons) that must be
  /// picked first; null when the payload didn't say.
  final bool? hasOptions;

  /// From the platform's official grocery store — it has its own basket
  /// (`grocery:`) and product page.
  final bool official;
  final bool ai;
  final int? similarity;
  final String? imageUrl;

  /// Cover images in display order (hero first). Empty when unknown.
  final List<String> imageUrls;
  final double? priceValue;
  final String? categorySlug;
  final String? categoryLabel;

  /// Pharmacy-only attributes — populated only when this product belongs to
  /// a pharmacy seller (see ProductResource's `pharmacy` block).
  final bool requiresPrescription;
  final String? packSize;
  final String? manufacturer;
  final bool isBrand;

  /// "Best seller" flag (ProductMerch), or null.
  final String? ribbon;

  /// The card's reason-to-act line: `low_stock` / `rank` / `free_delivery`.
  final String? signalKind;
  final String? signalLabel;

  /// Prefer multi-cover list; fall back to single [imageUrl].
  List<String> get coverImageUrls {
    if (imageUrls.isNotEmpty) return imageUrls;
    if (imageUrl != null && imageUrl!.isNotEmpty) return [imageUrl!];
    return const [];
  }

  factory SearchProduct.fromJson(Map<String, dynamic> json) {
    final priceNum = (json['price'] as num?)?.toDouble();

    final urls = <String>[];
    final rawImages = json['images'];
    if (rawImages is List) {
      // Hero first, then remaining covers in API order.
      final mapped = rawImages.whereType<Map>().toList();
      mapped.sort((a, b) {
        final ah = a['is_hero'] == true ? 0 : 1;
        final bh = b['is_hero'] == true ? 0 : 1;
        return ah.compareTo(bh);
      });
      for (final item in mapped) {
        final url = resolveMediaUrl(item['url'] as String?);
        if (url != null && !urls.contains(url)) urls.add(url);
      }
    }

    final hero = resolveMediaUrl(json['hero_image_url'] as String?);
    if (hero != null && !urls.contains(hero)) {
      urls.insert(0, hero);
    }

    final pharmacy = json['pharmacy'] as Map?;

    // Only when the product's seller block carries store status (newer
    // ProductResource, which also sends opens_at / closes_at and the
    // free-delivery threshold). rememberPartial keeps earlier times when an
    // older payload omits them.
    final sellerBlock = json['seller'];
    if (sellerBlock is Map && sellerBlock['slug'] is String) {
      // The cart shows the store's logo on its basket.
      StoreStatusRegistry.rememberLogo(sellerBlock['slug'] as String,
          resolveMediaUrl(sellerBlock['logo_url'] as String?));
    }
    if (sellerBlock is Map &&
        sellerBlock['slug'] is String &&
        (sellerBlock.containsKey('is_open_now') ||
            sellerBlock.containsKey('can_order'))) {
      StoreStatusRegistry.rememberPartial(
        sellerBlock['slug'] as String,
        StoreStatus.fromJson(sellerBlock),
      );
    }

    // `tracks_stock: false` (or a null stock_qty) = untracked.
    final rawStock = json['stock_qty'];
    final tracked = json['tracks_stock'] is bool
        ? json['tracks_stock'] as bool
        : rawStock != null;
    final stockQty = tracked && rawStock is num ? rawStock.toInt() : null;
    final sellerOfficial =
        sellerBlock is Map && sellerBlock['is_official'] == true;

    return SearchProduct(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      seller: (json['seller'] is Map)
          ? ((json['seller'] as Map)['store_name'] as String? ??
              (json['seller'] as Map)['name'] as String? ??
              '')
          : '',
      sellerSlug: (json['seller'] is Map)
          ? (json['seller'] as Map)['slug'] as String?
          : null,
      sellerModule: (json['seller'] is Map)
          ? (json['seller'] as Map)['module'] as String?
          : null,
      price: json['price_label'] as String? ??
          (priceNum != null ? Money.format(priceNum) : Money.format(0.00)),
      compare: json['compare_label'] as String?,
      discount: json['discount_label'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      stock: json['stock_badge'] as String?,
      inStock: json['in_stock'] is bool
          ? json['in_stock'] as bool
          : (stockQty ?? 1) > 0,
      stockQty: stockQty,
      hasOptions: json['has_options'] is bool
          ? json['has_options'] as bool
          : (json['option_groups'] is List
              ? (json['option_groups'] as List).isNotEmpty
              : null),
      official: sellerOfficial || json['official'] == true,
      ai: json['ai'] == true,
      similarity: (json['similarity'] as num?)?.round(),
      imageUrl: urls.isNotEmpty ? urls.first : hero,
      imageUrls: urls,
      priceValue: priceNum,
      categorySlug: (json['category'] is Map)
          ? (json['category'] as Map)['slug'] as String?
          : null,
      categoryLabel: (json['category'] is Map)
          ? (json['category'] as Map)['name'] as String?
          : null,
      requiresPrescription: pharmacy?['requires_prescription'] == true,
      packSize: pharmacy?['pack_size'] as String?,
      manufacturer: pharmacy?['manufacturer'] as String?,
      isBrand: pharmacy?['is_brand'] == true,
      ribbon: json['ribbon'] as String?,
      signalKind: (json['signal'] as Map?)?['kind'] as String?,
      signalLabel: (json['signal'] as Map?)?['label'] as String?,
      adId: json['sponsored'] == true ? (json['ad_id'] as num?)?.toInt() : null,
    );
  }
}
