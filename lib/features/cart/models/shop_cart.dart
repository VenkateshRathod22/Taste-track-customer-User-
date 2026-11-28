import 'package:get/get.dart';

import 'cart_item.dart';

enum ShopKind { grocery, food, shop }

/// One shop's basket. [CartController] holds a list of these — one per
/// shop the customer currently has items from — instead of a single
/// active cart, so adding to Restaurant B no longer wipes Restaurant A.
class ShopCart {
  ShopCart({
    required this.shopId,
    required this.kind,
    required this.shopName,
    this.shopEta = '',
    this.shopImage,
    List<CartItem>? items,
    double tipAmount = 0,
    String? appliedPromoCode,
  })  : items = (items ?? <CartItem>[]).obs,
        tipAmount = tipAmount.obs,
        appliedPromoCode = RxnString(appliedPromoCode);

  /// Namespaced identity, e.g. `grocery:rapidmart-grocery`, `food:42`,
  /// `shop:17` — namespaced so a restaurant and a shop sharing the same
  /// underlying `Seller.id` can never collide.
  final String shopId;
  final ShopKind kind;

  /// `Seller.id` is shared between the Food and Shops modules — namespace
  /// by kind so a restaurant and a shop can never collide.
  static String idFor(ShopKind kind, String sellerId) =>
      '${kind.name}:$sellerId';

  /// [shopId] with the `kind:` namespace prefix stripped — the raw
  /// slug/id `AppNav.toRestaurant`/`AppNav.toSeller` expect.
  String get rawId => shopId.substring(kind.name.length + 1);

  String shopName;
  String shopEta;
  String? shopImage;

  final RxList<CartItem> items;
  final Rx<double> tipAmount;
  final RxnString appliedPromoCode;

  int get itemCount => items.fold(0, (sum, item) => sum + item.qty);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);

  // Delivery, service fee, promo discount and the total are deliberately not
  // computed here: they depend on the seller, the drop-off address and the
  // platform's settings, so only POST /api/orders/quote can say what they are.
  // Checkout shows the server's numbers; the cart shows the subtotal only.

  Map<String, dynamic> toJson() => {
        'shopId': shopId,
        'kind': kind.name,
        'shopName': shopName,
        'shopEta': shopEta,
        'shopImage': shopImage,
        'tipAmount': tipAmount.value,
        'appliedPromoCode': appliedPromoCode.value,
        'items': items.map((item) => item.toJson()).toList(),
      };

  factory ShopCart.fromJson(Map<String, dynamic> json) => ShopCart(
        shopId: json['shopId'] as String,
        kind: ShopKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => ShopKind.grocery,
        ),
        shopName: json['shopName'] as String? ?? '',
        shopEta: json['shopEta'] as String? ?? '',
        shopImage: json['shopImage'] as String?,
        tipAmount: (json['tipAmount'] as num?)?.toDouble() ?? 0,
        appliedPromoCode: json['appliedPromoCode'] as String?,
        items: (json['items'] as List<dynamic>? ?? const [])
            .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
