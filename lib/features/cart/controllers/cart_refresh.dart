import '../../../core/catalog/models/product_detail.dart';
import '../models/cart_item.dart';

enum CartLineIssueKind {
  /// The product was removed or hidden.
  unavailable,

  /// Sold out (or every choice of a required option group is).
  outOfStock,

  /// A picked option was switched off or sold out.
  optionUnavailable,

  /// Less stock is left than the basket asks for ([CartLineIssue.left]).
  limitedStock,

  /// Still orderable, but the price changed since it was added.
  priceChanged,
}

class CartLineIssue {
  const CartLineIssue(this.kind, {this.left, this.previousPrice});

  final CartLineIssueKind kind;

  /// Units left, for [CartLineIssueKind.limitedStock].
  final int? left;

  /// The price the line had before, for [CartLineIssueKind.priceChanged].
  final double? previousPrice;

  /// The server would refuse the basket as it stands.
  bool get blocksCheckout => kind != CartLineIssueKind.priceChanged;

  @override
  bool operator ==(Object other) =>
      other is CartLineIssue &&
      other.kind == kind &&
      other.left == left &&
      other.previousPrice == previousPrice;

  @override
  int get hashCode => Object.hash(kind, left, previousPrice);
}

class CartRefreshResult {
  const CartRefreshResult(this.item, this.issue);

  final CartItem item;
  final CartLineIssue? issue;
}

/// Re-prices one cart line from fresh product data — the same numbers the
/// checkout quote will use (base price + the picked options' deltas) — and
/// says what, if anything, stops it from being ordered.
abstract final class CartRefresh {
  static CartRefreshResult line(
    CartItem item,
    ProductDetail? detail, {
    required int productQtyInBasket,
  }) {
    if (detail == null) {
      return CartRefreshResult(
          item, const CartLineIssue(CartLineIssueKind.unavailable));
    }

    final summary = detail.summary;
    final byId = <int, ProductVariant>{
      for (final v in detail.variants) v.id: v,
    };
    final groupOptions = <int, ProductOption>{
      for (final group in detail.optionGroups)
        for (final option in group.options) option.id: option,
    };

    var price = summary.priceValue ?? item.price;
    CartLineIssue? issue;
    int? optionLeft;
    for (final id in item.pricedOptionIds) {
      final variant = byId[id];
      final option = groupOptions[id];
      if (variant == null && option == null) {
        issue ??= const CartLineIssue(CartLineIssueKind.optionUnavailable);
        continue;
      }
      final purchasable = variant?.isPurchasable ?? option!.isPurchasable;
      if (!purchasable) {
        issue ??= const CartLineIssue(CartLineIssueKind.optionUnavailable);
      }
      price += variant?.priceDelta ?? option!.priceDelta;
      final left = variant?.stockQty ?? option?.stockQty;
      if (left != null && (optionLeft == null || left < optionLeft)) {
        optionLeft = left;
      }
    }

    final updated = item.copyWith(
      price: double.parse(price.toStringAsFixed(2)),
      title: summary.title.isNotEmpty ? summary.title : null,
      imageUrl: summary.imageUrl,
      requiresPrescription: summary.requiresPrescription,
      stockQty: summary.stockQty,
      clearStock: summary.stockQty == null,
    );

    if (!summary.inStock || !detail.inStock || !detail.optionsAvailable) {
      return CartRefreshResult(
          updated, const CartLineIssue(CartLineIssueKind.outOfStock));
    }
    if (issue != null) return CartRefreshResult(updated, issue);

    final tracked = summary.stockQty;
    if (tracked != null && productQtyInBasket > tracked) {
      return CartRefreshResult(updated,
          CartLineIssue(CartLineIssueKind.limitedStock, left: tracked));
    }
    if (optionLeft != null && item.qty > optionLeft) {
      return CartRefreshResult(updated,
          CartLineIssue(CartLineIssueKind.limitedStock, left: optionLeft));
    }

    if ((updated.price - item.price).abs() > 0.004) {
      return CartRefreshResult(
        updated,
        CartLineIssue(CartLineIssueKind.priceChanged,
            previousPrice: item.price),
      );
    }
    return CartRefreshResult(updated, null);
  }
}
