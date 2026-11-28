import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/auth/auth_gate.dart';
import '../../../core/i18n/l10n.dart';
import '../data/favourites_controller.dart';

/// The heart on product pages and storefront / restaurant headers
/// (docs/ENGAGEMENT.md §Favourites). Reads and toggles the shared
/// FavouritesController, so every heart for the same item agrees.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton.product(
      {super.key,
      required int this.productId,
      this.filled = true,
      this.size = 40})
      : shopSlug = null;

  const FavouriteButton.shop(
      {super.key,
      required String this.shopSlug,
      this.filled = true,
      this.size = 40})
      : productId = null;

  final int? productId;
  final String? shopSlug;

  /// White disc behind the icon (on photos / coloured headers).
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final controller = FavouritesController.maybe;
    if (controller == null) return const SizedBox.shrink();
    if (!controller.loaded.value && controller.signedIn) {
      SchedulerBinding.instance
          .addPostFrameCallback((_) => controller.ensureLoaded());
    }

    return Obx(() {
      final active = productId != null
          ? controller.productIds.contains(productId)
          : controller.shopSlugs.contains(shopSlug);
      final label = active
          ? context.l10n.engFavouriteRemove
          : context.l10n.engFavouriteAdd;
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: Tooltip(
          message: label,
          child: RapidIconButton(
            size: size,
            filled: filled,
            icon: PhosphorIcon(
              active ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
              color: active ? RapidColors.danger : null,
            ),
            onTap: () => toggleFavourite(context,
                productId: productId, shopSlug: shopSlug),
          ),
        ),
      );
    });
  }
}

/// The heart state for a classic product card ([RapidProductCardClassic] /
/// [RapidProductCard] via CatalogProductCard / GroceryProductCard): null
/// hides the heart (no favourites service, or no real product id). Read it
/// inside an Obx so the card follows every heart for the product. Signed-out
/// customers see an empty heart; tapping it asks them to sign in, like the
/// product page heart.
bool? cardFavouriteState(int productId) {
  final controller = FavouritesController.maybe;
  if (controller == null || productId <= 0) return null;
  if (!controller.loaded.value && controller.signedIn) {
    SchedulerBinding.instance
        .addPostFrameCallback((_) => controller.ensureLoaded());
  }
  return controller.productIds.contains(productId);
}

/// Shared tap handler (buttons, cards, Screen Builder host): asks a
/// signed-out customer to sign in, otherwise toggles optimistically.
Future<void> toggleFavourite(BuildContext? context,
    {int? productId, String? shopSlug}) async {
  final controller = FavouritesController.maybe;
  if (controller == null) return;
  // Guest mode: sign in on top, then save it (the heart they tapped).
  if (!controller.signedIn) {
    if (!await AuthGate.require()) return;
    await controller.refresh();
    if (productId != null && controller.isProduct(productId)) return;
    if (shopSlug != null && controller.isShop(shopSlug)) return;
  }
  if (productId != null) {
    await controller.toggleProduct(productId);
  } else if (shopSlug != null && shopSlug.isNotEmpty) {
    await controller.toggleShop(shopSlug);
  }
}
