import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/widgets/catalog_product_card.dart';
import '../controllers/seller_storefront_controller.dart';
import '../data/sellers.dart';
import '../widgets/store_availability_banner.dart';
import '../widgets/store_status_widgets.dart';
import '../widgets/seller_avatar.dart';
import '../widgets/seller_storefront_shimmer.dart';
import '../../engagement/data/app_links.dart';
import '../../engagement/data/review_models.dart';
import '../../engagement/screens/reviews_screen.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../search/widgets/search_results_shimmer.dart';
import 'seller_credit_application_screen.dart';

extension on StorefrontTab {
  String label(AppLocalizations l10n) => switch (this) {
        StorefrontTab.all => l10n.storeTabAll,
        StorefrontTab.topRated => l10n.storeTabTopRated,
        StorefrontTab.newest => l10n.storeTabNewest,
        StorefrontTab.lowestPrice => l10n.storeTabLowestPrice,
      };
}

class SellerStorefrontScreen extends GetView<SellerStorefrontController> {
  const SellerStorefrontScreen({
    super.key,
    this.controllerTag,
    this.onSubmitCreditApplication,
  });

  /// Per-page controller tag (see SellerStorefrontBinding).
  final String? controllerTag;

  /// Connect this to the app's credit-application route from the caller.
  final CreditApplicationSubmit? onSubmitCreditApplication;

  @override
  String? get tag => controllerTag;

  /// Start fetching the next page this far (px) before the end of the list.
  static const _loadMoreThreshold = 600.0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.seller.value == null) {
        return const SellerStorefrontShimmer();
      }

      final seller = controller.seller.value;
      if (seller == null) {
        final failed = controller.hasError.value;
        return _StatusScaffold(
          icon: failed
              ? PhosphorIconsRegular.wifiSlash
              : PhosphorIconsRegular.storefront,
          title: failed
              ? context.l10n.commonSomethingWentWrong
              : context.l10n.storeNotFoundTitle,
          body: failed
              ? context.l10n.storeLoadFailedBody
              : context.l10n.storeNotFoundBody,
          onRetry: failed ? controller.loadStorefront : null,
        );
      }

      return _buildContent(context, seller);
    });
  }

  bool _onScroll(ScrollMetrics metrics, int depth) {
    if (depth == 0 &&
        metrics.axis == Axis.vertical &&
        metrics.extentAfter < _loadMoreThreshold) {
      controller.loadMore();
    }
    return false;
  }

  Widget _buildContent(BuildContext context, Seller seller) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        // Metrics notifications also fire when the grid grows without the
        // user scrolling, so a short page keeps filling itself.
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _onScroll(n.metrics, n.depth),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(n.metrics, n.depth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildProfileHeader(context, seller)),
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -30),
                    child: Column(children: [
                      StoreAvailabilityBanner(seller: seller),
                      _buildInfoRows(context, seller),
                    ]),
                  ),
                ),
                SliverToBoxAdapter(child: _buildStoreSearch(context)),
                SliverToBoxAdapter(child: _buildSections(context)),
                SliverToBoxAdapter(child: _buildTabs(context)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: Obx(() => _buildProducts(context)),
                ),
                SliverToBoxAdapter(child: Obx(() => _buildFooter(context))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProducts(BuildContext context) {
    final feed = controller.currentFeed;
    final products = feed.items.toList(growable: false);

    if (products.isEmpty) {
      final Widget child;
      if (feed.isLoading.value || !feed.loaded && !feed.failed.value) {
        child = const SearchResultsShimmer(itemCount: 4, shrinkWrap: true);
      } else if (feed.failed.value) {
        child = LoadErrorInline(
          title: context.l10n.storeProductsLoadFailed,
          // The products sliver already insets it (16 at the sides and top).
          margin: const EdgeInsets.only(bottom: 24),
          onRetry: controller.retryProducts,
        );
      } else {
        final query = controller.query.value.trim();
        child = Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              query.isNotEmpty
                  ? context.l10n.storeSearchNoResults(query)
                  : context.l10n.storeNoProducts,
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
            ),
          ),
        );
      }
      return SliverToBoxAdapter(child: child);
    }

    return SliverGrid(
      gridDelegate: RapidProductGrid.delegate(
          context, MediaQuery.sizeOf(context).width - 32),
      delegate: SliverChildBuilderDelegate(
        (_, i) {
          final product = products[i];
          return Align(
            alignment: AlignmentDirectional.topCenter,
            child: CatalogProductCard(
              product: product,
              width: double.infinity,
              showFulfilment: false,
            ),
          );
        },
        childCount: products.length,
      ),
    );
  }

  /// Under the grid: a small spinner while the next page loads, or Retry if
  /// it failed. Bottom breathing room otherwise.
  Widget _buildFooter(BuildContext context) {
    final feed = controller.currentFeed;
    if (feed.items.isEmpty) return const SizedBox(height: 24);

    if (feed.isLoadingMore.value) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (feed.loadMoreFailed.value) {
      return LoadErrorInline(
        title: context.l10n.loadErrorMore,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        onRetry: () => controller.loadMore(retry: true),
      );
    }
    return const SizedBox(height: 24);
  }

  /// "Search this store".
  Widget _buildStoreSearch(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: TextField(
        onChanged: controller.setQuery,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.l10n.storeSearchHint,
          prefixIcon: PhosphorIcon(PhosphorIconsRegular.magnifyingGlass,
              size: 18, color: RapidColors.inkMuted),
          filled: true,
          fillColor: RapidColors.surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  /// The store's own aisles as chips ("All" first); hidden when it has
  /// none or only one.
  Widget _buildSections(BuildContext context) {
    return Obx(() {
      final sections = controller.sections;
      if (sections.length < 2) return const SizedBox.shrink();
      final selected = controller.selectedSection.value;
      return SizedBox(
        height: 46,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          itemCount: sections.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final slug = i == 0 ? null : sections[i - 1].slug;
            final label =
                i == 0 ? context.l10n.catalogAll : sections[i - 1].name;
            return ChoiceChip(
              label: Text(label),
              selected: selected == slug,
              onSelected: (_) => controller.selectSection(slug),
            );
          },
        ),
      );
    });
  }

  void _share(Seller seller) {
    final app = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().branding.siteTitle
        : '';
    final text =
        app.isEmpty ? seller.name : l10n.storeShareText(seller.name, app);
    // The link opens the store in the app (or its web page).
    final links = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().bootstrap?.links
        : null;
    final url = ShareLinks.store(links?.baseUrl, seller.id,
        scheme: links?.scheme ?? 'rapidmart');
    SharePlus.instance.share(ShareParams(text: '$text\n$url'));
  }

  Widget _buildProfileHeader(BuildContext context, Seller seller) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    const coverHeight = 118.0;
    const overlap = 30.0;
    final coverUrl = seller.coverUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: topInset + coverHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: seller.soft,
                  child: coverUrl != null && coverUrl.isNotEmpty
                      ? Image.network(
                          coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: PhosphorIcon(
                              PhosphorIconsFill.storefront,
                              size: 44,
                              color: seller.color.withValues(alpha: 0.45),
                            ),
                          ),
                        )
                      : Center(
                          child: PhosphorIcon(
                            PhosphorIconsFill.storefront,
                            size: 44,
                            color: seller.color.withValues(alpha: 0.45),
                          ),
                        ),
                ),
              ),
              // Soft scrim so the nav buttons stay readable on light covers.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.18),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.12),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: topInset + 10,
                start: 14,
                end: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CoverButton(
                      icon: context.backArrow,
                      tooltip: context.l10n.commonBack,
                      onTap: AppNav.back,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FavouriteButton.shop(shopSlug: seller.id, size: 38),
                        const SizedBox(width: 8),
                        _CoverButton(
                          icon: PhosphorIconsRegular.shareNetwork,
                          tooltip: context.l10n.commonShare,
                          onTap: () => _share(seller),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -overlap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SellerAvatar(
                          name: seller.name,
                          imageUrl: seller.logoUrl,
                          size: 64,
                          borderWidth: 3,
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                seller.name,
                                style: TextStyle(
                                  fontFamily: RapidFonts.display,
                                  fontSize: 21,
                                  height: 1.2,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.02 * 21,
                                  color: RapidColors.ink,
                                ),
                              ),
                            ),
                            if (seller.verified) ...[
                              const SizedBox(width: 6),
                              const SellerVerifiedIcon(size: 18),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 7,
                          runSpacing: 4,
                          children: [
                            if (seller.category.isNotEmpty) ...[
                              Text(
                                seller.category,
                                style: RapidTextStyles.caption
                                    .copyWith(fontSize: 13),
                              ),
                              if (seller.eta.isNotEmpty) _dot(),
                            ],
                            if (seller.eta.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PhosphorIcon(
                                    PhosphorIconsRegular.timer,
                                    size: 13,
                                    color: RapidColors.inkMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    seller.eta,
                                    style: RapidTextStyles.caption
                                        .copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildStatsStrip(context, seller),
                      ],
                    ),
                    PositionedDirectional(
                      top: 38,
                      end: 0,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: StoreOpenPill(seller: seller),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsStrip(BuildContext context, Seller seller) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsFill.star,
              size: 13,
              color: RapidColors.warning,
            ),
            const SizedBox(width: 3),
            Text(
              seller.rating.toStringAsFixed(1),
              style: RapidTextStyles.captionBold.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Semantics(
          button: true,
          child: GestureDetector(
            onTap: () => AppNav.toNamed(ReviewsScreen.route,
                arguments: ReviewSubject.shop(seller.id, title: seller.name)),
            child: Text(
              context.l10n.storeReviewCount(seller.reviews),
              style: RapidTextStyles.caption.copyWith(
                fontSize: 13,
                decoration: TextDecoration.underline,
                decorationThickness: 1,
                decorationColor: RapidColors.inkMuted,
              ),
            ),
          ),
        ),
        _dot(),
        Text(
          context.l10n.storeOrdersCount(seller.orders),
          style: RapidTextStyles.caption.copyWith(fontSize: 13),
        ),
        if (seller.replyTime.isNotEmpty) ...[
          _dot(),
          Text(
            seller.replyTime,
            style: RapidTextStyles.caption.copyWith(fontSize: 13),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoRows(BuildContext context, Seller seller) {
    final fee = seller.deliveryFee == 0
        ? context.l10n.storeFreeDelivery
        : context.l10n.storeDeliveryFee(Money.format(seller.deliveryFee));
    final min = seller.freeDeliveryMin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          decoration: BoxDecoration(
            border: Border.all(color: RapidColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _InfoRow(
                icon: PhosphorIconsRegular.truck,
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: RapidTextStyles.caption
                              .copyWith(fontSize: 13, height: 1.4),
                          children: [
                            TextSpan(
                              text: fee,
                              style: RapidTextStyles.captionBold.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: RapidColors.ink,
                              ),
                            ),
                            if (min != null && seller.deliveryFee > 0)
                              TextSpan(
                                text: ' · ${context.l10n.storeFreeDeliveryOver(
                                  Money.format(min, decimals: 0),
                                )}',
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (seller.deliveryHint != null)
                      Text(
                        seller.deliveryHint!,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: RapidColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              if (seller.hours.isSet) ...[
                Divider(height: 1, color: RapidColors.border),
                StoreHoursSection(seller: seller),
              ],
              if (seller.returnsLabel.isNotEmpty) ...[
                Divider(height: 1, color: RapidColors.border),
                _InfoRow(
                  icon: PhosphorIconsRegular.arrowUUpLeft,
                  child: Text.rich(
                    TextSpan(
                      style: RapidTextStyles.caption.copyWith(fontSize: 13),
                      children: [
                        TextSpan(
                          text: seller.returnsLabel.split(' within').first,
                          style: RapidTextStyles.captionBold.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: RapidColors.ink,
                          ),
                        ),
                        if (seller.returnsLabel.contains(' within'))
                          TextSpan(
                            text:
                                ' within${seller.returnsLabel.split(' within').last}',
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildApplyForCreditCard(context, seller),
      ],
    );
  }

  /// Green credit CTA, styled with the semantic success colors from RapidColors.
  Widget _buildApplyForCreditCard(
    BuildContext context,
    Seller seller,
  ) {
    void _logSellerData(Seller seller) {
      debugPrint('''
------------------ SELLER DATA ------------------
id: ${seller.id}
name: ${seller.name}
category: ${seller.category}
rating: ${seller.rating}
orders: ${seller.orders}
reviews: ${seller.reviews}
eta: ${seller.eta}
badge: ${seller.badge}
color: ${seller.color}
soft: ${seller.soft}
hoursLabel: ${seller.hoursLabel}
deliveryFee: ${seller.deliveryFee}
freeDeliveryMin: ${seller.freeDeliveryMin}
minOrder: ${seller.minOrder}
acceptsScheduled: ${seller.acceptsScheduled}
priceLevel: ${seller.priceLevel}
cuisines: ${seller.cuisines}
deliveryHint: ${seller.deliveryHint}
returnsLabel: ${seller.returnsLabel}
replyTime: ${seller.replyTime}
logoUrl: ${seller.logoUrl}
coverUrl: ${seller.coverUrl}
verified: ${seller.verified}
isAcceptingOrders: ${seller.isAcceptingOrders}
isOpenNow: ${seller.isOpenNow}
canOrder: ${seller.canOrder}
opensAt: ${seller.opensAt}
closesAt: ${seller.closesAt}
module: ${seller.module}
isOfficial: ${seller.isOfficial}
hours.isSet: ${seller.hours.isSet}
categories: ${seller.categories.map((c) => '${c.slug} (${c.name})').toList()}
-------------------------------------------------''');
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: RapidColors.successSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: RapidColors.success.withValues(alpha: 0.35),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            log("------------------Vendor id ${seller.id}");

            _logSellerData(seller);

            if (seller.id == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    context.l10n.creditVendorIdMissing,
                  ),
                ),
              );
              return;
            }

            // Get.to(
            //   () => SellerCreditApplicationScreen(
            //     profileHeader: _buildProfileHeader(context, seller),
            //     vendorId: int.tryParse(vendorId) ?? 0,
            //   ),
            // );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: RapidColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsRegular.wallet,
                      size: 23,
                      color: RapidColors.success,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.storeApplyForCreditTitle,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: RapidColors.success,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.storeApplyForCreditDescription,
                        style: RapidTextStyles.caption.copyWith(
                          fontSize: 12,
                          color: RapidColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: RapidColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: RapidColors.success,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.storeApplyForCreditButton,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 12,
                          color: RapidColors.success,
                        ),
                      ),
                      const SizedBox(width: 4),
                      PhosphorIcon(
                        PhosphorIconsRegular.arrowRight,
                        size: 14,
                        color: RapidColors.success,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Row(
              children: SellerStorefrontController.tabs.map((tab) {
                final selected = controller.selectedTab.value == tab;
                // Only "All" has a real server total; other tabs are sorts of
                // the same catalog, so a count there would just repeat it.
                final count =
                    tab == StorefrontTab.all ? controller.allCount : null;
                return GestureDetector(
                  onTap: () => controller.selectTab(tab),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 22),
                    child: IntrinsicWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tab.label(context.l10n),
                                style: RapidTextStyles.callout.copyWith(
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected
                                      ? RapidColors.ink
                                      : RapidColors.inkMuted,
                                ),
                              ),
                              if (count != null && count > 0) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '$count',
                                  style: RapidTextStyles.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: RapidColors.inkMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 11),
                          Container(
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: selected
                                  ? RapidColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Divider(height: 1, color: RapidColors.border),
        ],
      ),
    );
  }

  Widget _dot() {
    return Container(
      width: 3,
      height: 3,
      decoration:
          BoxDecoration(color: RapidColors.border, shape: BoxShape.circle),
    );
  }
}

class _CoverButton extends StatelessWidget {
  const _CoverButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: RapidColors.surface,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A1A1512),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: PhosphorIcon(icon, size: 18, color: RapidColors.ink),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 16, color: RapidColors.ink),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Full-page state for a store that failed to load (with [onRetry]) or
/// doesn't exist.
class _StatusScaffold extends StatelessWidget {
  const _StatusScaffold({
    required this.icon,
    required this.title,
    required this.body,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: PhosphorIcon(context.backArrow, color: RapidColors.ink),
          tooltip: context.l10n.commonBack,
          onPressed: AppNav.back,
        ),
      ),
      body: onRetry != null
          ? LoadErrorPage(onRetry: onRetry!)
          : Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(icon, size: 44, color: RapidColors.inkMuted),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.body
                          .copyWith(color: RapidColors.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
