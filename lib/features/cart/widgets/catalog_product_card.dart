import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart' show ScreenEventType;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/widgets/product_card_merch.dart';
import '../../../core/catalog/widgets/product_image.dart';
import '../../../core/i18n/l10n.dart';
import '../../screens/data/ad_events.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../search/data/search_products.dart';
import '../add_to_cart.dart';
import '../controllers/cart_controller.dart';

/// [RapidProductCardClassic] wired to the cart for catalog lists (search,
/// store pages, promotions, similar items): the shared [addToCart] rules,
/// an out-of-stock state, and an in-card − / qty / + stepper once the item
/// is in its basket (no snackbar per tap).
class CatalogProductCard extends StatelessWidget {
  const CatalogProductCard({
    super.key,
    required this.product,
    this.width = 168,
    this.price,
    this.compareAtPrice,
    this.discountLabel,
    this.onTap,
    this.showFulfilment = true,
  });

  final SearchProduct product;
  final double width;

  /// Overrides for offer pricing (promotion grids); default to the
  /// product's own labels.
  final String? price;
  final String? compareAtPrice;
  final String? discountLabel;

  /// Defaults to the product's page ([openProductPage]).
  final VoidCallback? onTap;

  /// The Official mark on official-store products. Off on a store's own
  /// page, where every product is from that store.
  final bool showFulfilment;

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Obx(() {
      // Touch the carts so the stepper follows every change.
      cart.carts.length;
      final qty = cartQtyFor(product);
      final favourite = cardFavouriteState(product.id);
      return RapidProductCardClassic(
        title: product.title,
        price: price ?? product.price,
        compareAtPrice: compareAtPrice ?? product.compare,
        discountLabel: discountLabel ?? product.discount,
        rating: product.reviews > 0 ? product.rating : null,
        reviewCount: product.reviews > 0 ? product.reviews : null,
        signal: productCardSignal(context, product),
        fulfilment: showFulfilment && product.official
            ? RapidFulfilment.official
            : null,
        fulfilmentLabel: context.l10n.cardOfficialBadge,
        adLabel: product.sponsored ? context.l10n.adTag : null,
        imageWidget: productImageWidget(product.imageUrl),
        width: width,
        inStock: product.inStock,
        outOfStockLabel: context.l10n.productOutOfStock,
        cartQty: qty,
        onTap: onTap ??
            () {
              final adId = product.adId;
              if (adId != null) {
                AdEvents.instance.add(adId, ScreenEventType.tap);
              }
              openProductPage(product);
            },
        onAddToCart: () => addToCart(product),
        onIncrement: () => addToCart(product, silent: true),
        onDecrement: () => removeOneFromCart(product),
        isFavourite: favourite,
        onToggleFavourite: () =>
            toggleFavourite(context, productId: product.id),
        favouriteLabel: favourite == true
            ? context.l10n.engFavouriteRemove
            : context.l10n.engFavouriteAdd,
      );
    });
  }
}
