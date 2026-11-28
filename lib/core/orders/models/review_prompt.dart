import '../../network/api_media.dart';

/// `GET /api/orders/review-prompt`: the customer's last delivered order the
/// "How was your order?" sheet should ask about. The endpoint answers
/// `{"data": null}` when there is nothing to ask.
class ReviewPrompt {
  const ReviewPrompt({
    required this.orderId,
    required this.number,
    this.module,
    this.storeName,
    this.storeLogoUrl,
    this.riderName,
    this.hasRider = false,
    this.deliveredAt,
    this.items = const [],
  });

  final int orderId;
  final String number;
  final String? module;
  final String? storeName;
  final String? storeLogoUrl;
  final String? riderName;
  final bool hasRider;
  final DateTime? deliveredAt;

  /// Real products only — a lab booking or prescription order can have none,
  /// in which case only the store is rated.
  final List<ReviewPromptItem> items;

  /// Null for `data: null`, a missing/invalid order id, or a non-map payload.
  static ReviewPrompt? tryParse(Object? data) {
    if (data is! Map) return null;
    final json = Map<String, dynamic>.from(data);
    final orderId = _toInt(json['order_id']);
    if (orderId == null || orderId <= 0) return null;

    final store = json['store'];
    final rider = json['rider'];
    final items = json['items'];

    return ReviewPrompt(
      orderId: orderId,
      number: json['number']?.toString() ?? '',
      module: json['module']?.toString(),
      storeName: store is Map ? store['name']?.toString() : null,
      storeLogoUrl:
          store is Map ? resolveMediaUrl(store['logo_url']?.toString()) : null,
      hasRider: rider is Map,
      riderName: rider is Map ? rider['name']?.toString() : null,
      deliveredAt: DateTime.tryParse(json['delivered_at']?.toString() ?? ''),
      items: items is List
          ? items
              .whereType<Map>()
              .map((i) =>
                  ReviewPromptItem.tryParse(Map<String, dynamic>.from(i)))
              .whereType<ReviewPromptItem>()
              .toList(growable: false)
          : const [],
    );
  }
}

class ReviewPromptItem {
  const ReviewPromptItem({
    required this.productId,
    required this.title,
    this.imageUrl,
  });

  final int productId;
  final String title;
  final String? imageUrl;

  static ReviewPromptItem? tryParse(Map<String, dynamic> json) {
    final id = _toInt(json['product_id']);
    if (id == null) return null;
    return ReviewPromptItem(
      productId: id,
      title: json['title']?.toString() ?? '',
      imageUrl: resolveMediaUrl(json['image_url']?.toString()),
    );
  }
}

/// One product's stars in `POST /api/orders/{id}/rating` (`items`).
class ItemRatingInput {
  const ItemRatingInput({required this.productId, required this.rating});

  final int productId;
  final int rating;

  Map<String, dynamic> toJson() => {'product_id': productId, 'rating': rating};
}

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}
