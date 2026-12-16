import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show CouponData, CouponStore;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/widgets/product_card_merch.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/widgets/catalog_product_card.dart';
import '../../engagement/data/review_models.dart';
import '../../engagement/screens/reviews_screen.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../engagement/widgets/review_widgets.dart';
import '../../screens/data/screen_services.dart';
import '../../sellers/widgets/store_availability_banner.dart';
import '../controllers/product_detail_controller.dart';
import '../widgets/product_detail_states.dart';
import '../widgets/product_specs.dart';
import '../widgets/product_variant_groups.dart';
import '../widgets/grocery_product_detail_shimmer.dart';

class ProductDetailScreen extends GetView<ProductDetailController> {
  const ProductDetailScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see ProductDetailBinding).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.product.value == null) {
        return Scaffold(
          backgroundColor: RapidColors.surface,
          body: Stack(
            children: [
              const GroceryProductDetailShimmer(),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: RapidIconButton(
                    subtle: true,
                    icon: PhosphorIcon(context.backArrow),
                    onTap: AppNav.back,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      if (controller.product.value == null) {
        return ProductLoadErrorScaffold(controller: controller);
      }

      final detail = controller.product.value!;
      const gap = SliverToBoxAdapter(child: SizedBox(height: 12));
      // Card stack on the grey canvas (UI_UX_IMPROVEMENTS §4.5).
      return Scaffold(
        backgroundColor: RapidColors.surface2,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHero(context)),
            SliverToBoxAdapter(
                child: ColoredBox(
                    color: RapidColors.surface, child: _buildThumbs())),
            SliverToBoxAdapter(child: _buildStoreBanner()),
            gap,
            SliverToBoxAdapter(child: _buildInfo(context)),
            if (detail.specs.isNotEmpty) ...[
              gap,
              SliverToBoxAdapter(child: _buildSpecs(context, detail)),
            ],
            if (detail.offers.isNotEmpty) ...[
              gap,
              SliverToBoxAdapter(child: _buildOffers(context, detail)),
            ],
            if (_deliveryRows(context, detail).isNotEmpty) ...[
              gap,
              SliverToBoxAdapter(child: _buildDelivery(context, detail)),
            ],
            if (controller.hasVariants) ...[
              gap,
              SliverToBoxAdapter(child: _buildVariants()),
            ],
            if (detail.description != null &&
                detail.description!.isNotEmpty) ...[
              gap,
              SliverToBoxAdapter(child: _buildDescription(context, detail)),
            ],
            gap,
            SliverToBoxAdapter(child: _buildSellerStrip(context)),
            gap,
            SliverToBoxAdapter(
              child: ColoredBox(
                color: RapidColors.surface,
                child: ReviewsPreviewSection(
                  subject: ReviewSubject.product(
                    detail.summary.id,
                    title: detail.summary.title,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: Obx(() => _buildSimilarItems(context))),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
        bottomNavigationBar: _buildStickyBar(context),
      );
    });
  }

  static const _heroHeight = 400.0;

  Widget _buildHero(BuildContext context) {
    return SizedBox(
      height: _heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildHeroImage(context),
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

  Widget _buildHeroImage(BuildContext context) {
    // Real product photos fill the full hero; placeholders respect top safe area.
    final url = controller.heroImageUrl;
    if (url != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ColoredBox(
            color: RapidColors.surface2,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              height: _heroHeight,
              errorBuilder: (_, __, ___) => _heroPlaceholder(context),
            ),
          ),
        ],
      );
    }
    return _heroPlaceholder(context);
  }

  Widget _heroPlaceholder(BuildContext context) {
    return ColoredBox(
      color: RapidColors.surface2,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: Center(
          child: PhosphorIcon(PhosphorIconsRegular.image,
              size: 80, color: RapidColors.border),
        ),
      ),
    );
  }

  Widget _buildThumbs() {
    final images = controller.imageUrls;
    // if (images.length <= 1) return const SizedBox.shrink();

    return Container(
      color: RapidColors.surface,
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) => Obx(() {
          final selected = controller.image.value == index;
          return GestureDetector(
            onTap: () => controller.selectImage(index),
            child: Container(
              width: 56,
              height: 56,
              foregroundDecoration: BoxDecoration(
                borderRadius: RapidRadius.brMd,
                border: Border.all(
                  color: selected ? RapidColors.primary : RapidColors.border,
                  width: selected ? 1.5 : 1,
                ),
              ),
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                borderRadius: RapidRadius.brMd,
                border: Border.all(
                  color: selected ? RapidColors.primary : RapidColors.border,
                  width: selected ? 1.5 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final l10n = context.l10n;
    final detail = controller.product.value!;
    final product = detail.summary;

    return RapidSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (product.ribbon != null) RapidRibbon(label: product.ribbon!),
              if (product.ai)
                RapidBadge(
                  label: l10n.productAiListing,
                  variant: RapidBadgeVariant.ai,
                  icon: const PhosphorIcon(PhosphorIconsFill.sparkle, size: 13),
                ),
              RapidBadge(
                label: detail.inStock
                    ? l10n.productInStock
                    : l10n.productOutOfStock,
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
              if (product.requiresPrescription)
                RapidBadge(
                  label: l10n.productRequiresPrescription,
                  variant: RapidBadgeVariant.warning,
                  icon: const PhosphorIcon(PhosphorIconsFill.prescription,
                      size: 13),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _ExpandableTitle(
            title: product.title,
            moreLabel: l10n.productShowMore,
          ),
          if (product.reviews > 0) ...[
            const SizedBox(height: 8),
            RapidRatingPill(
              rating: product.rating,
              countLabel: l10n.foodRatingsCount(compactCount(product.reviews)),
              size: 13,
              onTap: () => AppNav.toNamed(ReviewsScreen.route,
                  arguments:
                      ReviewSubject.product(product.id, title: product.title)),
            ),
          ],
          const SizedBox(height: 12),
          Obx(() {
            // One formatter for every price on the page (the order's market:
            // checkout only allows stores that deliver to the customer's
            // zone, so the seller's market is the app's). Option deltas
            // change the price, so show the computed one; the sale
            // compare / discount only describe the listed price, so they
            // hide once a choice moves it.
            final adjusted = controller.priceAdjusted;
            final price = product.priceValue != null
                ? Money.format(controller.unitPrice)
                : product.price;
            return RapidPriceText(
              price: price,
              compareAt: adjusted ? null : product.compare,
              discount: adjusted ? null : product.discount,
              size: RapidPriceSize.xl,
              maxLines: 2,
            );
          }),
          // The rank has its own row below; a price drop always shows.
          if (productCardSignal(context, product) case final signal?
              when product.signalKind != 'rank') ...[
            const SizedBox(height: 8),
            RapidSignalLine(
              label: signal.label,
              icon: signal.icon,
              tone: signal.tone,
            ),
          ],
          if (detail.priceDrop && product.signalKind != 'price_drop') ...[
            const SizedBox(height: 8),
            RapidSignalLine(
              label: l10n.productLowestIn30Days,
              icon: PhosphorIconsFill.trendDown,
              tone: RapidMerchTone.priceDrop,
            ),
          ],
          if (detail.rank case final rank?) ...[
            const SizedBox(height: 12),
            _RankRow(rank: rank),
          ],
        ],
      ),
    );
  }

  /// Key specs as icon tiles, then every spec as a table.
  Widget _buildSpecs(BuildContext context, ProductDetail detail) {
    final keys = detail.highlightSpecs;
    return RapidSectionCard(
      title: context.l10n.productSpecsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (keys.isNotEmpty) ...[
            ProductKeySpecs(specs: keys),
            const SizedBox(height: 12),
          ],
          ClipRRect(
            borderRadius: RapidRadius.brMd,
            child: ProductSpecTable(specs: detail.specs),
          ),
        ],
      ),
    );
  }

  /// Store offers as dashed coupon chips; a code is copied and remembered
  /// for checkout, like the home coupon cards.
  Widget _buildOffers(BuildContext context, ProductDetail detail) {
    return RapidSectionCard(
      title: context.l10n.productOffersTitle,
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
      headerPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (var i = 0; i < detail.offers.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              _OfferChip(
                offer: detail.offers[i],
                codeLabel: context.l10n.productOfferCode,
                onTap: detail.offers[i].code == null
                    ? null
                    : () => _copyCode(context, detail, detail.offers[i].code!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _copyCode(BuildContext context, ProductDetail detail, String code) {
    final l10n = context.l10n;
    Clipboard.setData(ClipboardData(text: code));
    final slug = controller.sellerSlug;
    // Checkout pre-fills it in this store's basket (CouponMemory).
    ScreenServices.maybe?.coupons?.remember(CouponData(
      promotionId: 0,
      code: code.toUpperCase(),
      title: code,
      store: slug == null
          ? null
          : CouponStore(slug: slug, name: detail.summary.seller),
    ));
    RapidToast.success(
      detail.summary.seller.isEmpty
          ? l10n.screenCouponCopied(code)
          : l10n.screenCouponCopiedStore(code, detail.summary.seller),
    );
  }

  /// The delivery promise: when it arrives and, near closing time, how long
  /// is left to order.
  List<Widget> _deliveryRows(BuildContext context, ProductDetail detail) {
    final l10n = context.l10n;
    final store = detail.summary.seller;
    final status = controller.storeStatus;
    final rows = <Widget>[];
    if (detail.sellerEta != null && (status?.canOrder ?? true)) {
      rows.add(_DeliveryRow(
        icon: PhosphorIconsFill.moped,
        text: store.isEmpty
            ? l10n.productArrivesIn(detail.sellerEta!)
            : l10n.productArrivesInFrom(detail.sellerEta!, store),
      ));
    }
    final closesAt = status?.closesAt;
    if (closesAt != null && (status?.canOrder ?? false)) {
      final left = closesAt.difference(DateTime.now()).inMinutes;
      if (left > 0 && left <= 90) {
        rows.add(_DeliveryRow(
          icon: PhosphorIconsFill.clock,
          text: l10n.productOrderWithin(left),
          tone: RapidMerchTone.offer,
        ));
      }
    }
    return rows;
  }

  Widget _buildDelivery(BuildContext context, ProductDetail detail) {
    final rows = _deliveryRows(context, detail);
    return RapidSectionCard(
      title: context.l10n.productDeliveryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context, ProductDetail detail) {
    return RapidSectionCard(
      title: context.l10n.productDescription,
      child: Text(
        detail.description!,
        style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
      ),
    );
  }

  Widget _buildVariants() {
    return RapidSectionCard(
      child: ProductVariantGroups(controller: controller),
    );
  }

  Widget _buildSellerStrip(BuildContext context) {
    final detail = controller.product.value!;
    final sellerName = detail.summary.seller.trim();
    if (sellerName.isEmpty) return const SizedBox.shrink();
    final slug = controller.sellerSlug;
    final replyTime = detail.sellerReplyTime?.trim() ?? '';

    return RapidSectionCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        onTap: slug != null ? () => AppNav.toSeller(slug) : null,
        borderRadius: RapidRadius.brMd,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                borderRadius: RapidRadius.brMd,
              ),
              child: PhosphorIcon(PhosphorIconsRegular.storefront,
                  color: RapidColors.ink, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sellerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.bodyMedium),
                  Text(
                    replyTime.isNotEmpty
                        ? replyTime
                        : context.l10n.productVisitStore,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.caption,
                  ),
                ],
              ),
            ),
            if (detail.sellerVerified) ...[
              const SizedBox(width: 8),
              RapidBadge(
                label: context.l10n.productVerified,
                variant: RapidBadgeVariant.success,
                icon: const PhosphorIcon(PhosphorIconsFill.sealCheck, size: 13),
              ),
            ],
            if (slug != null) ...[
              const SizedBox(width: 6),
              PhosphorIcon(context.forwardCaret,
                  size: 16, color: RapidColors.inkMuted),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSimilarItems(BuildContext context) {
    final similar = controller.similarProducts;
    if (similar.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      color: RapidColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(context.l10n.productSimilarItems,
                style: RapidTextStyles.sectionTitle),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < similar.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  CatalogProductCard(product: similar[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Closed right now · opens 09:00" / "Paused" above the product, from
  /// its store's status — Add is disabled up front instead of failing on
  /// tap.
  Widget _buildStoreBanner() {
    final status = controller.storeStatus;
    if (status == null || status.canOrder) return const SizedBox.shrink();
    return StoreAvailabilityBanner.forStatus(
      status: status,
      storeName: controller.product.value!.summary.seller,
    );
  }

  void _addToCart(BuildContext context) {
    final l10n = context.l10n;
    if (StoreAvailabilityBanner.blockIfKnownUnavailable(
        controller.sellerSlug)) {
      return;
    }
    if (!controller.selectionComplete) {
      // Highlights the group that still needs a pick.
      controller.addToCart();
      return;
    }
    final added = controller.addToCart();
    if (added) {
      RapidToast.success(
        controller.product.value!.summary.title,
        title: l10n.cartAddedTitle,
        actionLabel: l10n.cartViewCart,
        onAction: AppNav.toCart,
      );
    } else {
      RapidToast.error(l10n.productCouldNotAddBody,
          title: l10n.productCouldNotAddTitle);
    }
  }

  Widget _buildStickyBar(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: RapidColors.surface.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: RapidColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Obx(() {
            final inStock = controller.product.value?.inStock == true;
            final qty = controller.qty.value;
            // Touch the picks so price / Add follow every choice.
            controller.selections.length;
            return Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      Money.format(controller.unitPrice * qty),
                      style: RapidTextStyles.priceLg.copyWith(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (inStock) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(color: RapidColors.border),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ProductQtyButton(
                          icon: PhosphorIconsBold.minus,
                          onTap: qty > 1 ? controller.decrementQty : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child:
                              Text('$qty', style: RapidTextStyles.captionBold),
                        ),
                        ProductQtyButton(
                          icon: PhosphorIconsBold.plus,
                          onTap: qty < controller.qtyLimit
                              ? controller.incrementQty
                              : (controller.qtyLimit <
                                      ProductDetailController.maxQty
                                  ? controller.notifyStockLimit
                                  : null),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: RapidButton(
                    label: inStock
                        ? l10n.productAddToCart
                        : l10n.productOutOfStock,
                    icon: inStock
                        ? const PhosphorIcon(
                            PhosphorIconsRegular.shoppingCartSimple)
                        : null,
                    expand: true,
                    onPressed: controller.canAddToCart
                        ? () => _addToCart(context)
                        : null,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// "★ #3 in Pizza ›": opens the category's best sellers.
class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank});

  final ProductRank rank;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RapidMerchColors.rank.withValues(alpha: 0.08),
      borderRadius: RapidRadius.brMd,
      child: InkWell(
        borderRadius: RapidRadius.brMd,
        onTap: rank.categorySlug.isEmpty
            ? null
            : () => AppNav.toCategoryBestSellers(rank.categorySlug),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              PhosphorIcon(PhosphorIconsFill.trophy,
                  size: 16, color: RapidMerchColors.rank),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${context.l10n.productBestSeller} · ${rank.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.captionBold
                      .copyWith(color: RapidMerchColors.rank),
                ),
              ),
              PhosphorIcon(context.forwardCaret,
                  size: 14, color: RapidMerchColors.rank),
            ],
          ),
        ),
      ),
    );
  }
}

/// Product name capped at two lines with a "more" toggle.
class _ExpandableTitle extends StatefulWidget {
  const _ExpandableTitle({required this.title, required this.moreLabel});

  final String title;
  final String moreLabel;

  @override
  State<_ExpandableTitle> createState() => _ExpandableTitleState();
}

class _ExpandableTitleState extends State<_ExpandableTitle> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = RapidTextStyles.displayLg.copyWith(fontSize: 20, height: 1.3);
    return LayoutBuilder(builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: widget.title, style: style),
        maxLines: 2,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final long = painter.didExceedMaxLines;
      return GestureDetector(
        onTap: long ? () => setState(() => _open = !_open) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: _open ? null : 2,
              overflow: _open ? null : TextOverflow.ellipsis,
              style: style,
            ),
            if (long && !_open)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  widget.moreLabel,
                  style: RapidTextStyles.captionBold.copyWith(
                      fontSize: 13.5, color: RapidColors.accentStrong),
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// Dashed coupon chip: % icon, the offer, and "Code: X" with a copy mark.
class _OfferChip extends StatelessWidget {
  const _OfferChip({required this.offer, required this.codeLabel, this.onTap});

  final ProductOffer offer;
  final String Function(String code) codeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final free = offer.kind == 'free_delivery';
    return Semantics(
      button: onTap != null,
      label: [offer.label, if (offer.code != null) codeLabel(offer.code!)]
          .join(', '),
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: RapidRadius.brMd,
          child: CustomPaint(
            painter: _DashedBorder(
                color: RapidMerchColors.savings.withValues(alpha: 0.6)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 260),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: RapidMerchColors.savingsSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        free
                            ? PhosphorIconsFill.moped
                            : PhosphorIconsFill.sealPercent,
                        size: 17,
                        color: RapidMerchColors.savings,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(offer.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.captionBold
                                .copyWith(fontSize: 13.5)),
                        if (offer.code != null)
                          Text(codeLabel(offer.code!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  if (offer.code != null) ...[
                    const SizedBox(width: 8),
                    PhosphorIcon(PhosphorIconsRegular.copy,
                        size: 16, color: RapidColors.inkMuted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(RapidRadius.md)));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// One line of the delivery card: an icon and a sentence.
class _DeliveryRow extends StatelessWidget {
  const _DeliveryRow({
    required this.icon,
    required this.text,
    this.tone = RapidMerchTone.neutral,
  });

  final IconData icon;
  final String text;
  final RapidMerchTone tone;

  @override
  Widget build(BuildContext context) {
    final emphasis = tone == RapidMerchTone.offer;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: emphasis ? 10 : 0, vertical: emphasis ? 8 : 0),
      decoration: emphasis
          ? BoxDecoration(
              color: RapidMerchColors.offerSoft, borderRadius: RapidRadius.brSm)
          : null,
      child: Row(
        children: [
          PhosphorIcon(icon,
              size: 18,
              color: emphasis ? RapidMerchColors.offer : RapidColors.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontSize: 14,
                color: emphasis ? RapidMerchColors.offer : RapidColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
