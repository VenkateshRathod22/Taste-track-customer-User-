import '../../core/catalog/models/product_detail.dart';
import '../../core/orders/models/order_models.dart';
import 'add_to_cart.dart';
import 'controllers/cart_controller.dart';

/// One cart line rebuilt from a past order line.
class ReorderLine {
  const ReorderLine({
    required this.basket,
    required this.item,
    required this.shopName,
  });

  final BasketRef basket;
  final CartItem item;
  final String shopName;
}

class ReorderPlan {
  const ReorderPlan({required this.lines, required this.skipped});

  final List<ReorderLine> lines;

  /// Order lines that can't be ordered again (deleted, hidden, sold out,
  /// or a picked option is gone).
  final int skipped;
}

/// "Order again": rebuilds each past order line as it is today — same
/// options and kitchen notes, current price (base + option deltas), the
/// prescription flag, the right basket (official grocery / restaurant /
/// shop) and a quantity within tracked stock.
///
/// [current] holds today's product payloads by id; when it is null (the
/// catalog couldn't be reached) lines are rebuilt from the order itself
/// and the cart refresh re-prices them later.
abstract final class ReorderLines {
  static ReorderPlan build(
    CustomerOrder order,
    Map<int, ProductDetail>? current,
  ) {
    final lines = <ReorderLine>[];
    var skipped = 0;

    for (final item in order.items) {
      final productId = item.productId;
      if (productId == null) {
        skipped++;
        continue;
      }

      if (current == null) {
        final basket = basketFor(
          sellerSlug: order.storeSlug,
          module: order.module,
          official: order.storeIsOfficial,
        );
        if (basket == null) {
          skipped++;
          continue;
        }
        final unit = item.unitPrice > 0
            ? item.unitPrice + item.optionsTotal
            : (item.qty > 0 ? item.lineTotal / item.qty : 0.0);
        lines.add(ReorderLine(
          basket: basket,
          shopName: order.storeName ?? '',
          item: CartItem(
            productId: productId,
            title: item.title,
            price: double.parse(unit.toStringAsFixed(2)),
            qty: item.qty.clamp(1, CartController.maxLineQty),
            imageUrl: item.imageUrl,
            variantLabel: item.optionsSummary,
            optionIds: item.optionIds,
            notes: item.notes,
          ),
        ));
        continue;
      }

      final detail = current[productId];
      if (detail == null || !detail.inStock || !detail.summary.inStock) {
        skipped++;
        continue;
      }
      final summary = detail.summary;
      final basket = basketFor(
        sellerSlug: detail.sellerSlug ?? summary.sellerSlug ?? order.storeSlug,
        module: summary.sellerModule ?? order.module,
        official: summary.official || order.storeIsOfficial,
      );
      final base = summary.priceValue;
      if (basket == null || base == null) {
        skipped++;
        continue;
      }

      final variants = {for (final v in detail.variants) v.id: v};
      final groupOptions = {
        for (final g in detail.optionGroups)
          for (final o in g.options) o.id: o,
      };
      var price = base;
      var ok = true;
      int? optionLeft;
      for (final id in item.optionIds) {
        final v = variants[id];
        final o = groupOptions[id];
        if (v == null && o == null) {
          ok = false;
          break;
        }
        if (!(v?.isPurchasable ?? o!.isPurchasable)) {
          ok = false;
          break;
        }
        price += v?.priceDelta ?? o!.priceDelta;
        final left = v?.stockQty ?? o?.stockQty;
        if (left != null && (optionLeft == null || left < optionLeft)) {
          optionLeft = left;
        }
      }
      if (!ok) {
        skipped++;
        continue;
      }

      var qty = item.qty.clamp(1, CartController.maxLineQty);
      final stock = summary.stockQty;
      if (stock != null && qty > stock) qty = stock;
      if (optionLeft != null && qty > optionLeft) qty = optionLeft;
      if (qty < 1) {
        skipped++;
        continue;
      }

      lines.add(ReorderLine(
        basket: basket,
        shopName: summary.seller.isNotEmpty
            ? summary.seller
            : (order.storeName ?? ''),
        item: CartItem(
          productId: productId,
          title: summary.title.isNotEmpty ? summary.title : item.title,
          price: double.parse(price.toStringAsFixed(2)),
          qty: qty,
          imageUrl: summary.imageUrl ?? item.imageUrl,
          unit: summary.packSize ?? '',
          variantLabel: item.optionsSummary,
          optionIds: item.optionIds,
          notes: item.notes,
          requiresPrescription: summary.requiresPrescription,
          stockQty: stock,
        ),
      ));
    }

    return ReorderPlan(lines: lines, skipped: skipped);
  }
}
