import 'dart:typed_data';

import '../data/search_products.dart';

class DetectedAttribute {
  const DetectedAttribute({required this.label, required this.value});

  final String label;
  final String value;

  factory DetectedAttribute.fromJson(Map<String, dynamic> json) {
    return DetectedAttribute(
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }
}

class VisualSearchResult {
  const VisualSearchResult({
    required this.attributes,
    required this.products,
    required this.confidence,
    required this.fallback,
    this.latencyMs,
    this.searchText,
    this.thumbnailBytes,
  });

  final List<DetectedAttribute> attributes;
  final List<SearchProduct> products;
  final double confidence;
  final bool fallback;
  final int? latencyMs;
  final String? searchText;

  /// The shopper's own photo (as sent to the API), shown on the results
  /// card. Kept on the result so the photo travels with it into search.
  final List<int>? thumbnailBytes;

  /// [thumbnailBytes] as a [Uint8List] for `Image.memory`, without copying
  /// when it already is one (the repository always passes a Uint8List).
  Uint8List? get imageBytes {
    final bytes = thumbnailBytes;
    if (bytes == null || bytes.isEmpty) return null;
    return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  }

  factory VisualSearchResult.fromJson(
    Map<String, dynamic> json, {
    List<int>? thumbnailBytes,
  }) {
    final attrs = <DetectedAttribute>[];
    final rawAttrs = json['attributes'];
    if (rawAttrs is List) {
      for (final item in rawAttrs) {
        if (item is Map) {
          attrs
              .add(DetectedAttribute.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final products = <SearchProduct>[];
    final rawProducts = json['products'];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        // fromJson keeps every field (seller slug, pharmacy flags, stock,
        // similarity) so cards and add-to-cart behave like text search.
        products.add(SearchProduct.fromJson(map));
      }
    }

    return VisualSearchResult(
      attributes: attrs,
      products: products,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      fallback: json['fallback'] == true,
      latencyMs: (json['latency_ms'] as num?)?.toInt(),
      searchText: json['search_text'] as String?,
      thumbnailBytes: thumbnailBytes,
    );
  }
}
