/// A line item inside a [ShopCart]. Superset of grocery's product+variant
/// shape and food's dish+option shape — a shop only ever populates the
/// fields relevant to its own kind.
class CartItem {
  CartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.qty,
    this.imageUrl,
    this.unit = '',
    this.variantKey = '',
    this.variantLabel,
    this.optionIds = const [],
    this.notes,
    this.requiresPrescription = false,
    this.stockQty,
  });

  final int productId;
  final String title;
  final double price;
  final int qty;
  final String? imageUrl;

  /// Grocery unit label (e.g. "500g pack"). Empty for food.
  final String unit;

  /// Stable key from selected grocery variant ids (sorted, joined with `-`).
  /// Empty = no variant.
  final String variantKey;
  final String? variantLabel;

  /// Food dish option ids (size/toppings) the server reprices from.
  /// Empty for grocery.
  final List<int> optionIds;

  /// Food kitchen notes. Null for grocery.
  final String? notes;

  /// Pharmacy items that need an approved Rx attached before checkout.
  final bool requiresPrescription;

  /// The product's tracked stock when last seen (null = untracked or
  /// unknown). Caps the quantity across every line of the product; the
  /// cart refresh keeps it current and checkout re-checks.
  final int? stockQty;

  double get total => price * qty;

  /// Stable identity of the purchasable line (product + variant + options),
  /// used to key per-line refresh issues.
  String get lineKey {
    final ids = [...optionIds]..sort();
    return '$productId|$variantKey|${ids.join(',')}';
  }

  /// Option ids the server prices this line from: [optionIds], or the
  /// legacy `variantKey` (ids joined with `-`) of older product-page lines.
  List<int> get pricedOptionIds => optionIds.isNotEmpty
      ? optionIds
      : variantKey
          .split('-')
          .map((part) => int.tryParse(part.trim()))
          .whereType<int>()
          .toList(growable: false);

  /// True when [other] represents the same purchasable line (so quantities
  /// should merge rather than create a second entry).
  bool matches(CartItem other) {
    if (productId != other.productId || variantKey != other.variantKey) {
      return false;
    }
    if (optionIds.length != other.optionIds.length) return false;
    final a = [...optionIds]..sort();
    final b = [...other.optionIds]..sort();
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// [clearStock] drops [stockQty] (the product stopped tracking stock).
  CartItem copyWith({
    int? qty,
    double? price,
    String? title,
    String? imageUrl,
    bool? requiresPrescription,
    int? stockQty,
    bool clearStock = false,
  }) {
    return CartItem(
      productId: productId,
      title: title ?? this.title,
      price: price ?? this.price,
      qty: qty ?? this.qty,
      imageUrl: imageUrl ?? this.imageUrl,
      unit: unit,
      variantKey: variantKey,
      variantLabel: variantLabel,
      optionIds: optionIds,
      notes: notes,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      stockQty: clearStock ? null : (stockQty ?? this.stockQty),
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'title': title,
        'price': price,
        'qty': qty,
        'imageUrl': imageUrl,
        'unit': unit,
        'variantKey': variantKey,
        'variantLabel': variantLabel,
        'optionIds': optionIds,
        'notes': notes,
        'requiresPrescription': requiresPrescription,
        'stockQty': stockQty,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as int,
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        qty: json['qty'] as int,
        imageUrl: json['imageUrl'] as String?,
        unit: json['unit'] as String? ?? '',
        variantKey: json['variantKey'] as String? ?? '',
        variantLabel: json['variantLabel'] as String?,
        optionIds: (json['optionIds'] as List<dynamic>? ?? const [])
            .map((e) => e as int)
            .toList(),
        notes: json['notes'] as String?,
        requiresPrescription: json['requiresPrescription'] as bool? ?? false,
        stockQty: (json['stockQty'] as num?)?.toInt(),
      );
}
