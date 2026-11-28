import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/widgets/grocery_product_card.dart';
import '../../engagement/data/review_models.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../engagement/widgets/review_widgets.dart';
import '../../search/data/search_products.dart';
import '../../sellers/widgets/store_availability_banner.dart';
import '../controllers/product_detail_controller.dart';
import '../widgets/grocery_product_detail_shimmer.dart';
import '../widgets/product_detail_states.dart';
import '../widgets/product_variant_groups.dart';
import '../../../core/money/money.dart';

/// Grocery PDP — Talabat-style: grey image well, title + description in the
/// body, price + add/qty control fixed at the bottom.
class GroceryProductDetailScreen extends GetView<ProductDetailController> {
  const GroceryProductDetailScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see ProductDetailBinding).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  static const _heroHeight = 300.0;

  /// Matches [RapidProductCard] price styling.
  static TextStyle get _cardPriceStyle => RapidTextStyles.price.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: RapidColors.ink,
      );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.product.value == null) {
        return _buildLoading(context);
      }

      if (controller.product.value == null) {
        return ProductLoadErrorScaffold(controller: controller);
      }

      return Scaffold(
        backgroundColor: RapidColors.surface,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHero(context)),
            SliverToBoxAdapter(child: _buildStoreBanner()),
            SliverToBoxAdapter(child: _buildInfo(context)),
            SliverToBoxAdapter(
              child: ReviewsPreviewSection(
                subject: ReviewSubject.product(
                  controller.product.value!.summary.id,
                  title: controller.product.value!.summary.title,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildFrequentlyBought(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(context),
      );
    });
  }

  /// Skeleton PDP — keeps the back button live so the screen is dismissable
  /// before the product resolves.
  Widget _buildLoading(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: Stack(
        children: [
          const Positioned.fill(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: GroceryProductDetailShimmer(heroHeight: _heroHeight),
            ),
          ),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RapidIconButton(
                    subtle: true,
                    icon: PhosphorIcon(context.backArrow),
                    filled: true,
                    onTap: AppNav.back,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: RapidColors.surface,
          border: Border(top: BorderSide(color: RapidColors.border)),
        ),
        child: const SafeArea(
          top: false,
          child: GroceryProductDetailBottomBarShimmer(),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final images = controller.imageUrls;

    return SizedBox(
      height: _heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: RapidColors.surface2,
            child: images.isNotEmpty
                ? PageView.builder(
                    itemCount: images.length,
                    onPageChanged: controller.selectImage,
                    itemBuilder: (_, index) => Padding(
                      padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                      child: Image.network(
                        images[index],
                        fit: BoxFit.fitHeight,
                        errorBuilder: (_, __, ___) => Center(
                          child: PhosphorIcon(
                            PhosphorIconsRegular.image,
                            size: 70,
                            color: RapidColors.border,
                          ),
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.paddingOf(context).top,
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIconsRegular.image,
                        size: 70,
                        color: RapidColors.border,
                      ),
                    ),
                  ),
          ),
          if (images.length > 1)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 16,
              child: Obx(() {
                final active =
                    controller.image.value.clamp(0, images.length - 1);
                return Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < images.length.clamp(0, 5); i++) ...[
                          if (i > 0) const SizedBox(width: 5),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == active
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    RapidIconButton(
                      subtle: true,
                      icon: PhosphorIcon(context.backArrow),
                      filled: true,
                      onTap: AppNav.back,
                    ),
                    const Spacer(),
                    FavouriteButton.product(
                        productId: controller.product.value!.summary.id),
                    const SizedBox(width: 8),
                    RapidIconButton(
                      icon:
                          const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
                      filled: true,
                      onTap: () =>
                          shareProduct(context, controller.product.value!),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final l10n = context.l10n;
    final detail = controller.product.value!;
    final product = detail.summary;

    return Container(
      width: double.infinity,
      color: RapidColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RapidBadge(
            label:
                detail.inStock ? l10n.productInStock : l10n.productOutOfStock,
            variant: detail.inStock
                ? RapidBadgeVariant.success
                : RapidBadgeVariant.danger,
            icon: PhosphorIcon(
              detail.inStock
                  ? PhosphorIconsFill.checkCircle
                  : PhosphorIconsFill.xCircle,
              size: 13,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.title,
            style: RapidTextStyles.displayLg.copyWith(fontSize: 22),
          ),
          if (product.reviews > 0) ...[
            const SizedBox(height: 10),
            ProductRatingRow(rating: product.rating, reviews: product.reviews),
          ],
          if (controller.hasVariants) ...[
            const SizedBox(height: 16),
            ProductVariantGroups(controller: controller),
          ],
          if (detail.description != null && detail.description!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              detail.description!,
              style: RapidTextStyles.body.copyWith(
                color: RapidColors.inkMuted,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFrequentlyBought(BuildContext context) {
    return Obx(() {
      final items = controller.frequentlyBoughtTogether;
      if (items.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                context.l10n.productFrequentlyBought,
                style: RapidTextStyles.sectionTitle,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    GroceryProductCard(product: items[i], width: 128),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBottomBar(BuildContext context) {
    final l10n = context.l10n;
    final cart = Get.find<CartController>();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(top: BorderSide(color: RapidColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Obx(() {
            final product = controller.product.value!.summary;
            final outOfStock = controller.product.value?.inStock == false;
            // Touch the picks and the carts so qty/price follow changes.
            controller.selections.length;
            cart.carts.length;
            final cartQty = controller.cartQty;
            final inCart = cartQty > 0;
            final storeOpen = controller.storeCanOrder;

            return Row(
              children: [
                Expanded(child: _buildBottomPrice(context, product)),
                const SizedBox(width: 12),
                if (outOfStock)
                  SizedBox(
                    width: 160,
                    child: RapidButton(
                      label: l10n.productOutOfStock,
                      expand: true,
                      onPressed: null,
                    ),
                  )
                else if (inCart)
                  SizedBox(
                    width: 148,
                    child: _CartQtyControl(
                      qty: cartQty,
                      onDecrement: () => controller.changeCartQty(-1),
                      onIncrement: cartQty >= ProductDetailController.maxQty
                          ? null
                          // Option / product stock is the ceiling.
                          : () => controller.changeCartQty(1),
                    ),
                  )
                else
                  SizedBox(
                    width: 160,
                    child: RapidButton(
                      label: l10n.productAddToCart,
                      expand: true,
                      onPressed: !controller.canAddToCart || !storeOpen
                          ? null
                          : () {
                              controller.qty.value = 1;
                              if (!controller.selectionComplete) {
                                // Highlights the group still needing a pick.
                                controller.addToCart();
                                return;
                              }
                              final seller = product.seller.trim();
                              final added = controller.addToCart(
                                shopName: seller.isNotEmpty
                                    ? seller
                                    : Get.find<AppConfigController>()
                                        .branding
                                        .siteTitle,
                              );
                              if (!added) {
                                RapidToast.error(
                                  l10n.productCouldNotAddBody,
                                  title: l10n.productCouldNotAddTitle,
                                );
                              }
                            },
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  /// Closed / paused store: say so up front (Add is disabled).
  Widget _buildStoreBanner() {
    final status = controller.storeStatus;
    if (status == null || status.canOrder) return const SizedBox.shrink();
    return StoreAvailabilityBanner.forStatus(
      status: status,
      storeName: controller.product.value!.summary.seller,
    );
  }

  Widget _buildBottomPrice(BuildContext context, SearchProduct product) {
    final priceLabel = Money.format(controller.unitPrice);
    final adjusted = controller.priceAdjusted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.discount != null && !adjusted) ...[
          RapidBadge(
            label: context.l10n
                .productSaveDiscount(product.discount!.replaceAll('-', '')),
            variant: RapidBadgeVariant.success,
          ),
          const SizedBox(height: 6),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(priceLabel, style: _cardPriceStyle),
            if (product.compare != null && !adjusted) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  product.compare!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.caption.copyWith(
                    fontSize: 12,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CartQtyControl extends StatelessWidget {
  const _CartQtyControl({
    required this.qty,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int qty;
  final VoidCallback onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: RapidColors.border, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            _CartQtyBtn(
              icon: PhosphorIconsBold.minus,
              onTap: onDecrement,
            ),
            Expanded(
              child: Text(
                '$qty',
                textAlign: TextAlign.center,
                style: RapidTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: RapidColors.ink,
                ),
              ),
            ),
            _CartQtyBtn(
              icon: PhosphorIconsBold.plus,
              onTap: onIncrement,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartQtyBtn extends StatelessWidget {
  const _CartQtyBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: PhosphorIcon(
            icon,
            size: 18,
            color: onTap == null ? RapidColors.border : RapidColors.ink,
          ),
        ),
      ),
    );
  }
}
