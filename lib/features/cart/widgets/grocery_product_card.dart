import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/widgets/product_card_merch.dart';
import '../../../core/catalog/widgets/product_image.dart';
import '../../../core/i18n/l10n.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../search/data/search_products.dart';
import '../add_to_cart.dart';
import '../controllers/cart_controller.dart';

/// Grocery product card bound to [CartController] — + becomes − / qty / +
/// when the SKU is already in the basket (Talabat-style). Adds go through
/// [addToCart], so the basket id, stock, store hours and option groups are
/// handled the same way as everywhere else.
class GroceryProductCard extends StatelessWidget {
  const GroceryProductCard({
    super.key,
    required this.product,
    this.width = 128,
    this.squareImage = false,
    this.onTap,
  });

  final SearchProduct product;
  final double width;
  final bool squareImage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Obx(() {
      // Touch carts so Obx rebuilds when qty changes.
      cart.carts.length;
      final qty = cartQtyFor(product);
      final favourite = cardFavouriteState(product.id);

      return RapidProductCard(
        title: product.title,
        price: product.price,
        compareAtPrice: product.compare,
        discountLabel: product.discount,
        rating: product.rating,
        ratingCount: product.reviews,
        signal: productCardSignal(context, product),
        ribbonLabel: product.ribbon,
        imageUrls: product.coverImageUrls,
        imageWidget: productImageWidget(product.imageUrl),
        width: width,
        squareImage: squareImage,
        enableImagePager: squareImage,
        cartQty: qty,
        inStock: product.inStock,
        outOfStockLabel: context.l10n.productOutOfStock,
        onTap: onTap ?? () => openProductPage(product),
        onAddToCart: () => addToCart(product, silent: true),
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
