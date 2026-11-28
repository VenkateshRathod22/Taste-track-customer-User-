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
import '../../cart/screens/cart_screen.dart';
import '../../sellers/widgets/store_availability_banner.dart';
import '../../sellers/widgets/store_status_widgets.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/sellers.dart';
import '../controllers/restaurant_controller.dart';
import '../widgets/food_colors.dart';
import '../widgets/food_menu_item_tile.dart';
import '../widgets/food_primary_cta.dart';
import '../widgets/restaurant_shimmer.dart';
import '../../engagement/data/app_links.dart';
import '../../engagement/data/review_models.dart';
import '../../engagement/screens/reviews_screen.dart';
import '../../engagement/widgets/favourite_button.dart';
import '../../home/widgets/page_shimmers.dart';

/// Restaurant detail — hero, overlapping info card, then one continuous
/// menu: Bestsellers first, the store's sections below, with a tab bar that
/// follows the scroll and sticks under a collapsed toolbar.
///
/// Each restaurant page owns a controller registered under its own [tag]
/// (see `RestaurantBinding`), so restaurant A → B → back keeps A intact.
class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, this.tag});

  final String? tag;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  RestaurantController get controller =>
      Get.find<RestaurantController>(tag: widget.tag);

  static const _heroHeight = 230.0;
  static const _toolbarHeight = 56.0;
  static const _tabsHeight = 48.0;
  static const _bestsellersSlug = '__bestsellers__';

  final _scroll = ScrollController();
  final _tabsAnchor = GlobalKey();
  final _sectionKeys = <String, GlobalKey>{};

  /// Index into [_tabSlugs] of the section under the sticky tabs.
  final _active = ValueNotifier<int>(0);

  /// Collapsed toolbar shown once the hero has scrolled away.
  final _toolbarShown = ValueNotifier<bool>(false);

  /// The tab bar copy under the toolbar, once the in-list tabs reach it.
  final _tabsStuck = ValueNotifier<bool>(false);

  /// Set while a tab tap animates the list, so scroll-spy doesn't fight it.
  bool _jumping = false;

  List<String> _tabSlugs = const [];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _active.dispose();
    _toolbarShown.dispose();
    _tabsStuck.dispose();
    super.dispose();
  }

  double get _topInset => MediaQuery.paddingOf(context).top;

  /// Bottom edge of the sticky toolbar + tabs, in global coordinates.
  double get _stickyBottom => _topInset + _toolbarHeight + _tabsHeight;

  GlobalKey _keyFor(String slug) =>
      _sectionKeys.putIfAbsent(slug, () => GlobalKey(debugLabel: slug));

  double? _globalTop(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  void _onScroll() {
    final offset = _scroll.offset;
    _toolbarShown.value = offset > _heroHeight - _topInset - _toolbarHeight;
    final anchor = _globalTop(_tabsAnchor);
    _tabsStuck.value = anchor != null && anchor <= _topInset + _toolbarHeight;
    if (_jumping || _tabSlugs.isEmpty) return;

    // The active section is the one whose heading last passed under the
    // sticky bar. Headings far off screen aren't laid out (null), so it's
    // read from the first heading still below the bar — the section before
    // it — rather than assuming the first section.
    int? lastAbove;
    int? firstBelow;
    for (var i = 0; i < _tabSlugs.length; i++) {
      final top = _globalTop(_keyFor(_tabSlugs[i]));
      if (top == null) continue;
      if (top <= _stickyBottom + 8) {
        lastAbove = i;
      } else {
        firstBelow = i;
        break;
      }
    }
    // At the very end the last sections can't reach the bar: the last one
    // with a heading on screen is the one being read.
    final atEnd = _scroll.position.extentAfter < 1;
    final active = atEnd && firstBelow != null
        ? _lastOnScreen(firstBelow)
        : firstBelow != null
            ? (firstBelow - 1).clamp(0, _tabSlugs.length - 1)
            : lastAbove;
    if (active != null && _active.value != active) _active.value = active;
  }

  /// The last section, from [from] on, whose heading is laid out on screen.
  int _lastOnScreen(int from) {
    var last = from;
    for (var i = from; i < _tabSlugs.length; i++) {
      if (_globalTop(_keyFor(_tabSlugs[i])) != null) last = i;
    }
    return last;
  }

  /// Scrolls so section [index]'s heading sits just under the sticky tabs.
  /// Far sections are laid out with estimated sizes, so it lands, lets the
  /// list measure what is now on screen, and corrects once.
  Future<void> _scrollToSection(int index) async {
    if (index < 0 || index >= _tabSlugs.length) return;
    _active.value = index;
    _jumping = true;
    try {
      for (var pass = 0; pass < 2; pass++) {
        final top = _globalTop(_keyFor(_tabSlugs[index]));
        if (top == null || !_scroll.hasClients) break;
        final position = _scroll.position;
        final target = (position.pixels + top - _stickyBottom)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
        if ((target - position.pixels).abs() < 2) break;
        if (pass == 0) {
          await _scroll.animateTo(target,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic);
        } else {
          _scroll.jumpTo(target);
        }
        await WidgetsBinding.instance.endOfFrame;
      }
    } finally {
      _jumping = false;
    }
  }

  Future<void> _openMenuIndex(List<MenuSection> sections) async {
    final l10n = context.l10n;
    final names = [
      if (controller.bestsellers.isNotEmpty) l10n.foodBestsellers,
      for (final s in sections) s.name,
    ];
    final counts = [
      if (controller.bestsellers.isNotEmpty) controller.bestsellers.length,
      for (final s in sections) s.items.length,
    ];
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: FoodColors.surface,
      isScrollControlled: true,
      builder: (sheet) => _MenuIndexSheet(
        title: l10n.foodMenuIndexTitle,
        names: names,
        counts: counts,
        active: _active.value,
        countLabel: l10n.ordersItemCount,
      ),
    );
    if (picked != null) await _scrollToSection(picked);
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    controller.fallbackSectionName = context.l10n.foodMenuIndexTitle;
    return Obx(() {
      if (controller.isLoading.value && controller.seller.value == null) {
        return Scaffold(
          backgroundColor: FoodColors.surface,
          body: Stack(
            children: [
              const Positioned.fill(child: RestaurantShimmer()),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: RestaurantCloseButton(
                  icon: context.backArrow,
                  onTap: AppNav.back,
                ),
              ),
            ],
          ),
        );
      }

      final seller = controller.seller.value;
      if (seller == null) {
        // A failed request offers Retry; an unknown store says so plainly.
        final failed = controller.loadFailed.value;
        return Scaffold(
          backgroundColor: FoodColors.surface,
          appBar: AppBar(
            backgroundColor: FoodColors.surface,
            leading: IconButton(
              icon: PhosphorIcon(context.backArrow),
              onPressed: AppNav.back,
            ),
          ),
          body: failed
              ? LoadErrorPage(onRetry: controller.loadRestaurant)
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(
                          PhosphorIconsRegular.storefront,
                          size: 40,
                          color: FoodColors.muted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.foodRestaurantNotFound,
                          textAlign: TextAlign.center,
                          style: RapidTextStyles.body
                              .copyWith(color: FoodColors.ink),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      }

      final searching = controller.isSearching;
      final sections = controller.menuSections.toList();
      final bestsellers = controller.bestsellers.toList();
      final menuMode = !searching && sections.isNotEmpty;
      _tabSlugs = menuMode
          ? [
              if (bestsellers.isNotEmpty) _bestsellersSlug,
              for (final s in sections) s.slug,
            ]
          : const [];
      final tabLabels = menuMode
          ? [
              if (bestsellers.isNotEmpty) context.l10n.foodBestsellers,
              for (final s in sections) s.name,
            ]
          : const <String>[];

      return Scaffold(
        backgroundColor: FoodColors.surface,
        body: Stack(
          children: [
            NotificationListener<ScrollNotification>(
              // Next page when the list nears its end (search results, or a
              // menu longer than the background-load cap).
              onNotification: (n) {
                if (n.metrics.extentAfter < 600) controller.loadMore();
                return false;
              },
              child: CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverToBoxAdapter(child: _buildHeroAndInfo(context, seller)),
                  SliverToBoxAdapter(child: _buildMenuSearch(context)),
                  if (menuMode)
                    SliverToBoxAdapter(
                      child: KeyedSubtree(
                        key: _tabsAnchor,
                        child: _tabs(context, tabLabels, sections),
                      ),
                    ),
                  if (menuMode) ...[
                    if (bestsellers.isNotEmpty) ...[
                      _sectionHeading(context, _bestsellersSlug,
                          context.l10n.foodBestsellers),
                      SliverToBoxAdapter(child: _bestsellerGrid(bestsellers)),
                    ],
                    for (final section in sections) ...[
                      _sectionHeading(context, section.slug, section.name),
                      _menuItems(section.items),
                    ],
                  ] else
                    _buildMenuList(context, controller.products.toList()),
                  SliverToBoxAdapter(child: _buildMenuFooter(context)),
                  const SliverToBoxAdapter(child: SizedBox(height: 110)),
                ],
              ),
            ),
            _stickyHeader(context, seller, tabLabels, sections),
          ],
        ),
        bottomNavigationBar: _buildViewCartBar(context),
      );
    });
  }

  /// Collapsed toolbar (back · name · share) plus the stuck tab bar, laid
  /// over the list once the hero has scrolled away.
  Widget _stickyHeader(BuildContext context, Seller seller,
      List<String> tabLabels, List<MenuSection> sections) {
    return PositionedDirectional(
      top: 0,
      start: 0,
      end: 0,
      child: ValueListenableBuilder<bool>(
        valueListenable: _toolbarShown,
        builder: (context, shown, _) => IgnorePointer(
          ignoring: !shown,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: Material(
              color: FoodColors.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: _topInset),
                  SizedBox(
                    height: _toolbarHeight,
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        IconButton(
                          icon: PhosphorIcon(context.backArrow,
                              color: FoodColors.ink),
                          tooltip: context.l10n.commonBack,
                          onPressed: AppNav.back,
                        ),
                        Expanded(
                          child: Text(
                            seller.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.subhead,
                          ),
                        ),
                        IconButton(
                          icon: PhosphorIcon(PhosphorIconsRegular.shareNetwork,
                              color: FoodColors.ink),
                          tooltip: context.l10n.commonShare,
                          onPressed: () => _share(seller),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                  if (tabLabels.isNotEmpty)
                    ValueListenableBuilder<bool>(
                      valueListenable: _tabsStuck,
                      builder: (context, stuck, child) =>
                          stuck ? child! : const SizedBox.shrink(),
                      child: _tabs(context, tabLabels, sections),
                    )
                  else
                    Divider(height: 1, color: FoodColors.border),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs(
      BuildContext context, List<String> labels, List<MenuSection> sections) {
    return _MenuTabBar(
      labels: labels,
      active: _active,
      height: _tabsHeight,
      onSelected: _scrollToSection,
      onOpenIndex: () => _openMenuIndex(sections),
      indexLabel: context.l10n.foodMenuIndexOpen,
    );
  }

  Widget _sectionHeading(BuildContext context, String slug, String name) {
    return SliverToBoxAdapter(
      child: Padding(
        key: _keyFor(slug),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 6),
        child: Semantics(
          header: true,
          child: Text(name, style: RapidTextStyles.cardTitle),
        ),
      ),
    );
  }

  /// Two-column image grid of the store's most-ordered dishes.
  Widget _bestsellerGrid(List<SearchProduct> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final width = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: 18,
            children: [
              for (final product in items)
                Obx(
                  () => RapidProductCard(
                    title: product.title,
                    price: product.price,
                    compareAtPrice: product.compare,
                    discountLabel: product.discount,
                    imageUrls: [
                      if (product.imageUrl != null) product.imageUrl!,
                    ],
                    width: width,
                    squareImage: true,
                    cartQty: controller.qtyFor(product.id),
                    inStock: product.inStock,
                    outOfStockLabel: context.l10n.productOutOfStock,
                    onTap: () => controller.add(product),
                    onAddToCart: () => controller.add(product),
                    onIncrement: () => controller.increment(product),
                    onDecrement: () => controller.decrement(product),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _menuItems(List<SearchProduct> items) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, i) {
          final product = items[i];
          return Obx(
            () => FoodMenuItemTile(
              product: product,
              qty: controller.qtyFor(product.id),
              onAdd: () => controller.add(product),
              onIncrement: () => controller.increment(product),
              onDecrement: () => controller.decrement(product),
            ),
          );
        },
        childCount: items.length,
      ),
    );
  }

  Widget _buildHeroAndInfo(BuildContext context, Seller seller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHero(context, seller),
        Transform.translate(
          offset: const Offset(0, -26),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            child: _buildInfoCard(context, seller),
          ),
        ),
        if (!seller.canOrder)
          Transform.translate(
            offset: const Offset(0, -14),
            child: StoreAvailabilityBanner(
              seller: seller,
              margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            ),
          ),
      ],
    );
  }

  void _share(Seller seller) {
    final app = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().branding.siteTitle
        : '';
    final text =
        app.isEmpty ? seller.name : l10n.storeShareText(seller.name, app);
    // The link opens the restaurant in the app (or its web page).
    final links = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().bootstrap?.links
        : null;
    final url = ShareLinks.store(links?.baseUrl, seller.id,
        scheme: links?.scheme ?? 'rapidmart');
    SharePlus.instance.share(ShareParams(text: '$text\n$url'));
  }

  Widget _buildHero(BuildContext context, Seller seller) {
    final placeholder = Center(
      child: PhosphorIcon(
        PhosphorIconsFill.forkKnife,
        size: 56,
        color: seller.color,
      ),
    );

    return SizedBox(
      height: _heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: seller.soft,
            child: seller.coverUrl != null
                ? Image.network(
                    seller.coverUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => placeholder,
                  )
                : placeholder,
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
                    _CircleBtn(
                      icon: context.backArrow,
                      onTap: AppNav.back,
                      semanticLabel: context.l10n.commonBack,
                    ),
                    const Spacer(),
                    FavouriteButton.shop(shopSlug: seller.id),
                    const SizedBox(width: 8),
                    _CircleBtn(
                      icon: PhosphorIconsRegular.shareNetwork,
                      onTap: () => _share(seller),
                      semanticLabel: context.l10n.commonShare,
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

  Widget _buildInfoCard(BuildContext context, Seller seller) {
    final l10n = context.l10n;
    final freeDelivery = seller.deliveryFee == 0;
    final minOrder = seller.minOrder;
    final served = seller.cuisines.isNotEmpty
        ? seller.cuisines.join(', ')
        : seller.category;

    final stats = <Widget>[
      if (minOrder != null)
        _StatColumn(
          primary: Money.format(minOrder),
          secondary: l10n.foodMinOrder,
        ),
      if (seller.eta.isNotEmpty)
        _StatColumn(
          primary: seller.eta,
          secondary: l10n.foodDeliveryTime,
        ),
      _StatColumn(
        primary:
            freeDelivery ? l10n.commonFree : Money.format(seller.deliveryFee),
        secondary: l10n.foodDeliveryFee,
        primaryColor: freeDelivery ? RapidMerchColors.savings : FoodColors.ink,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: FoodColors.surface,
        borderRadius: RapidRadius.brCard,
        boxShadow: RapidElevation.float,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        seller.name,
                        style: RapidTextStyles.displayLg.copyWith(
                          fontSize: 23,
                          letterSpacing: -0.02,
                          color: FoodColors.ink,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (seller.verified) ...[
                      const SizedBox(width: 8),
                      PhosphorIcon(
                        PhosphorIconsFill.sealCheck,
                        size: 19,
                        color: FoodColors.primary,
                        semanticLabel: l10n.foodVerifiedStore,
                      ),
                    ],
                  ],
                ),
              ),
              if (seller.rating > 0) ...[
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: RapidRatingPill(
                    rating: seller.rating,
                    count: seller.reviews,
                    filled: false,
                    size: 14,
                    semanticLabel:
                        l10n.foodRatingsCount(compactCount(seller.reviews)),
                    onTap: () => AppNav.toNamed(ReviewsScreen.route,
                        arguments:
                            ReviewSubject.shop(seller.id, title: seller.name)),
                  ),
                ),
              ],
            ],
          ),
          if (served.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (seller.priceLevel != null)
                  r'$' * seller.priceLevel!.clamp(1, 4),
                served,
              ].join(' · '),
              style: RapidTextStyles.caption.copyWith(
                fontSize: 13.5,
                color: FoodColors.muted,
              ),
            ),
          ],
          if (seller.hoursLabel.isNotEmpty || !seller.canOrder) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StoreOpenPill(seller: seller),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0)
                  Container(width: 1, height: 36, color: FoodColors.border),
                Expanded(child: stats[i]),
              ],
            ],
          ),
          if (seller.hours.isSet) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: FoodColors.border),
            StoreHoursSection(
              seller: seller,
              padding: const EdgeInsets.only(top: 12),
            ),
          ],
        ],
      ),
    );
  }

  /// In-menu search ("Search this menu").
  Widget _buildMenuSearch(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      child: TextField(
        onChanged: controller.setQuery,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.l10n.foodMenuSearchHint,
          prefixIcon: PhosphorIcon(PhosphorIconsRegular.magnifyingGlass,
              size: 18, color: FoodColors.muted),
          filled: true,
          fillColor: FoodColors.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuList(BuildContext context, List<SearchProduct> products) {
    final l10n = context.l10n;
    if (controller.isLoadingMenu.value && products.isEmpty) {
      return const SliverToBoxAdapter(
        child: ListShimmer(
          leadingSize: 88,
          lines: 3,
          cards: false,
          shrinkWrap: true,
          itemCount: 4,
        ),
      );
    }

    if (controller.menuFailed.value) {
      return SliverToBoxAdapter(
        child: LoadErrorInline(
          title: l10n.foodMenuLoadFailed,
          margin: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          onRetry: controller.loadMenu,
        ),
      );
    }

    if (products.isEmpty) {
      final query = controller.query.value.trim();
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Center(
            child: Text(
              query.isNotEmpty
                  ? l10n.foodMenuNoResults(query)
                  : l10n.foodNoItemsInCategory,
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(color: FoodColors.muted),
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, i) {
          final product = products[i];
          return Obx(
            () => FoodMenuItemTile(
              product: product,
              qty: controller.qtyFor(product.id),
              onAdd: () => controller.add(product),
              onIncrement: () => controller.increment(product),
              onDecrement: () => controller.decrement(product),
            ),
          );
        },
        childCount: products.length,
      ),
    );
  }

  /// Spinner while the next page loads; "tap to retry" when it failed.
  Widget _buildMenuFooter(BuildContext context) {
    if (controller.isLoadingMore.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (controller.loadMoreFailed.value) {
      return TextButton(
        onPressed: controller.loadMore,
        child: Text(context.l10n.screenListLoadMoreFailed),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildViewCartBar(BuildContext context) {
    return Obx(() {
      final cart = controller.cart;
      final count = cart?.itemCount ?? 0;
      if (count == 0) return const SizedBox.shrink();
      final subtotal = cart?.subtotal ?? 0;
      final minOrder = controller.seller.value?.minOrder;
      final short = minOrder == null ? 0.0 : minOrder - subtotal;

      return Container(
        decoration: BoxDecoration(
          color: FoodColors.surface,
          boxShadow: RapidElevation.floatUp,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Below the store's minimum: how much is missing (D5).
                if (short > 0) ...[
                  Text(
                    context.l10n.foodAddMoreToOrder(Money.format(short)),
                    style: RapidTextStyles.captionBold.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (subtotal / minOrder!).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: FoodColors.field,
                      color: FoodColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                FoodPrimaryCta(
                  label: short > 0
                      ? context.l10n.cartViewBasket
                      : context.l10n.cartViewCart,
                  count: count,
                  amount: Money.format(subtotal),
                  // Short of the minimum: the basket (to add or edit), not
                  // a checkout the server would refuse.
                  onPressed: short > 0
                      ? () => Get.to(
                          () => ShopCartDetailScreen(shopId: controller.shopId))
                      : () => AppNav.toCheckout(controller.shopId),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, this.onTap, this.semanticLabel});

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: FoodColors.surface.withValues(alpha: 0.95),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: PhosphorIcon(icon, size: 20, color: FoodColors.ink),
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.primary,
    required this.secondary,
    this.primaryColor,
  });

  final String primary;
  final String secondary;
  final Color? primaryColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                primary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RapidTextStyles.bodyMedium.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: primaryColor ?? FoodColors.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          secondary,
          style: RapidTextStyles.caption.copyWith(
            fontSize: 11.5,
            color: FoodColors.muted,
          ),
        ),
      ],
    );
  }
}

/// The menu's section tabs: a ☰ that opens the section index, then the
/// sections with an underline under the one on screen. Two copies exist —
/// in the list and stuck under the toolbar — both following [active].
class _MenuTabBar extends StatefulWidget {
  const _MenuTabBar({
    required this.labels,
    required this.active,
    required this.height,
    required this.onSelected,
    required this.onOpenIndex,
    required this.indexLabel,
  });

  final List<String> labels;
  final ValueNotifier<int> active;
  final double height;
  final ValueChanged<int> onSelected;
  final VoidCallback onOpenIndex;
  final String indexLabel;

  @override
  State<_MenuTabBar> createState() => _MenuTabBarState();
}

class _MenuTabBarState extends State<_MenuTabBar> {
  final _tabKeys = <int, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    widget.active.addListener(_reveal);
  }

  @override
  void didUpdateWidget(covariant _MenuTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      oldWidget.active.removeListener(_reveal);
      widget.active.addListener(_reveal);
    }
  }

  @override
  void dispose() {
    widget.active.removeListener(_reveal);
    super.dispose();
  }

  /// Keeps the active tab in view as the menu scrolls — in the tab strip
  /// only. Scrollable.ensureVisible would also scroll every scrollable
  /// around it, and the in-list copy of this bar sits inside the menu list:
  /// the whole menu jumped back up to the tabs whenever the section changed.
  void _reveal() {
    final ctx = _tabKeys[widget.active.value]?.currentContext;
    final target = ctx?.findRenderObject();
    if (ctx == null || target == null || !target.attached) return;
    final strip = Scrollable.maybeOf(ctx);
    if (strip == null || strip.position.axis != Axis.horizontal) return;
    strip.position.ensureVisible(
      target,
      alignment: 0.5,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: FoodColors.surface,
        border: Border(bottom: BorderSide(color: FoodColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: widget.indexLabel,
            onPressed: widget.onOpenIndex,
            icon: PhosphorIcon(PhosphorIconsRegular.list,
                size: 22, color: FoodColors.ink),
          ),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: widget.active,
              builder: (context, active, _) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Row(
                  children: [
                    for (var i = 0; i < widget.labels.length; i++)
                      _MenuTab(
                        key: _tabKeys.putIfAbsent(i, GlobalKey.new),
                        label: widget.labels[i],
                        selected: i == active,
                        onTap: () => widget.onSelected(i),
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
}

class _MenuTab extends StatelessWidget {
  const _MenuTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? FoodColors.ink : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: RapidTextStyles.bodyMedium.copyWith(
              fontSize: 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? FoodColors.ink : FoodColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// ☰ sheet: every menu section with its dish count; tap to jump there.
class _MenuIndexSheet extends StatelessWidget {
  const _MenuIndexSheet({
    required this.title,
    required this.names,
    required this.counts,
    required this.active,
    required this.countLabel,
  });

  final String title;
  final List<String> names;
  final List<int> counts;
  final int active;
  final String Function(int count) countLabel;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(title, style: RapidTextStyles.cardTitle),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.only(
                  bottom: 12 + MediaQuery.paddingOf(context).bottom),
              itemCount: names.length,
              itemBuilder: (context, i) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                selected: i == active,
                selectedColor: FoodColors.ink,
                selectedTileColor: FoodColors.field,
                title: Text(
                  names[i],
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontWeight: i == active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                trailing:
                    Text(countLabel(counts[i]), style: RapidTextStyles.caption),
                onTap: () => Navigator.of(context).pop(i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
