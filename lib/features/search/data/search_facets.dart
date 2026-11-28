/// One pickable value of a search facet, with how many results it has.
class FacetOption {
  const FacetOption({required this.slug, required this.name, this.count = 0});

  factory FacetOption.fromJson(Map<dynamic, dynamic> json) => FacetOption(
        slug: json['slug'] as String? ?? '',
        name: json['name'] as String? ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
      );

  final String slug;
  final String name;
  final int count;
}

/// Counts for the filter sheet (GET /api/products/facets). Each facet is
/// counted with every other filter applied, so its options stay pickable.
class SearchFacets {
  const SearchFacets({
    this.total = 0,
    this.categories = const [],
    this.sellers = const [],
    this.minPrice,
    this.maxPrice,
    this.ratings = const {},
    this.onSale = 0,
    this.freeDelivery = 0,
    this.inStock = 0,
    this.priceDrop = 0,
  });

  static const empty = SearchFacets();

  factory SearchFacets.fromJson(Map<String, dynamic> json) {
    List<FacetOption> options(Object? raw) => [
          for (final o in raw is List ? raw : const [])
            if (o is Map && (o['slug'] as String? ?? '').isNotEmpty)
              FacetOption.fromJson(o),
        ];
    final price = json['price'] is Map ? json['price'] as Map : const {};
    final flags = json['flags'] is Map ? json['flags'] as Map : const {};
    return SearchFacets(
      total: (json['total'] as num?)?.toInt() ?? 0,
      categories: options(json['categories']),
      sellers: options(json['sellers']),
      minPrice: (price['min'] as num?)?.toDouble(),
      maxPrice: (price['max'] as num?)?.toDouble(),
      ratings: {
        for (final r
            in json['ratings'] is List ? json['ratings'] as List : const [])
          if (r is Map && r['value'] is num)
            (r['value'] as num).toDouble(): (r['count'] as num?)?.toInt() ?? 0,
      },
      onSale: (flags['on_sale'] as num?)?.toInt() ?? 0,
      freeDelivery: (flags['free_delivery'] as num?)?.toInt() ?? 0,
      inStock: (flags['in_stock'] as num?)?.toInt() ?? 0,
      priceDrop: (flags['price_drop'] as num?)?.toInt() ?? 0,
    );
  }

  final int total;
  final List<FacetOption> categories;
  final List<FacetOption> sellers;
  final double? minPrice;
  final double? maxPrice;

  /// Rating floor (4.5, 4.0, 3.5) → results at or above it.
  final Map<double, int> ratings;
  final int onSale;
  final int freeDelivery;
  final int inStock;

  /// "Lowest price in 30 days".
  final int priceDrop;
}
