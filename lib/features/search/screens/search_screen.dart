import 'package:flutter/material.dart' hide SearchController;
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/widgets/catalog_product_card.dart';
import '../../home/widgets/set_location_prompt.dart';
import '../../cart/widgets/grocery_product_card.dart';
import '../controllers/search_controller.dart';
import '../data/search_products.dart';
import '../widgets/search_filter_sheet.dart';
import '../widgets/search_results_shimmer.dart';
import '../widgets/snap_detected_card.dart';
import '../widgets/snap_refine_sheet.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class SearchScreen extends GetView<SearchController> {
  const SearchScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see SearchBinding).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canPop = controller.showEntry &&
          !controller.showFilterSheet.value &&
          !controller.showRefineSheet.value;

      return PopScope(
        canPop: canPop,
        // System back does what the on-screen back does: close a sheet or
        // clear the query first, else leave (category / official
        // store results can't pop on their own).
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _onBack();
        },
        child: Scaffold(
          backgroundColor: RapidColors.surface,
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.visualSnapResults.value) ...[
                      _buildSnapHeader(context),
                      SnapDetectedCard(
                          controller: controller,
                          onRefine: () =>
                              controller.showRefineSheet.value = true),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: Row(
                          children: [
                            Text(
                              context.l10n
                                  .searchMatchCount(controller.products.length),
                              style: RapidTextStyles.subhead
                                  .copyWith(fontSize: 15),
                            ),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                context.l10n.searchRankedBySimilarity,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: RapidTextStyles.caption
                                    .copyWith(color: RapidColors.inkMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildRefineChips(context),
                      Expanded(child: _buildProductGrid(context)),
                    ] else if (controller.showEntry) ...[
                      _buildSearchTopBar(context, entry: true),
                      Expanded(child: _buildEntryContent(context)),
                    ] else if (controller.isOfficialGrocery) ...[
                      // Delivery (single-store) search: no marketplace facets,
                      // no rating/review chrome — just items and a sort. Opens
                      // with the keyboard up over the full catalog, so typing
                      // narrows what's already on screen.
                      _buildSearchTopBar(
                        context,
                        entry: false,
                        autofocus: controller.query.value.trim().isEmpty,
                      ),
                      _buildResultsCountRow(context, items: true),
                      Expanded(child: _buildProductGrid(context)),
                    ] else ...[
                      _buildSearchTopBar(context, entry: false),
                      if (controller.isPharmacyCategory)
                        _buildPharmacyFilterChips(context),
                      _buildResultsFilterChips(context),
                      _buildResultsCountRow(context),
                      Expanded(child: _buildProductGrid(context)),
                    ],
                  ],
                ),
              ),
              if (controller.showFilterSheet.value)
                SearchFilterSheet(controller: controller),
              if (controller.showRefineSheet.value)
                SnapRefineSheet(
                    controller: controller,
                    onClose: () => controller.showRefineSheet.value = false),
            ],
          ),
        ),
      );
    });
  }

  void _onBack() {
    if (!controller.handleBack()) return;
    if (Get.key.currentState?.canPop() ?? false) {
      AppNav.back();
    } else {
      AppNav.toHome();
    }
  }

  Widget _backButton(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.commonBack,
      child: GestureDetector(
        onTap: _onBack,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: PhosphorIcon(context.backArrow,
                size: 18, color: RapidColors.ink),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchTopBar(BuildContext context,
      {required bool entry, bool autofocus = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          _backButton(context),
          const SizedBox(width: 10),
          Expanded(
              child: _SearchField(
                  controller: controller,
                  entry: entry,
                  autofocus: autofocus || entry)),
        ],
      ),
    );
  }

  Widget _buildEntryContent(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Obx(
          () => _buildSectionLabel(
            title: l10n.searchRecent,
            action: controller.recentSearches.isEmpty ? null : l10n.commonClear,
            onAction: controller.clearRecent,
          ),
        ),
        if (controller.recentSearches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              l10n.searchNoRecent,
              style: RapidTextStyles.caption.copyWith(fontSize: 14),
            ),
          )
        else
          Obx(
            () => Column(
              children: controller.recentSearches
                  .map((term) => _buildRecentRow(context, term))
                  .toList(),
            ),
          ),
        _buildSectionLabel(title: l10n.searchTrending),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Obx(() {
            if (controller.isLoadingMeta.value &&
                controller.trendingSearches.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.commonLoading,
                  style: RapidTextStyles.caption.copyWith(fontSize: 14),
                ),
              );
            }
            if (controller.trendingSearches.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.searchNoTrending,
                  style: RapidTextStyles.caption.copyWith(fontSize: 14),
                ),
              );
            }
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.trendingSearches
                  .map((item) => _buildTrendChip(item.query, item.rising))
                  .toList(),
            );
          }),
        ),
        if (Get.isRegistered<AppConfigController>())
          Obx(() => Get.find<AppConfigController>().snapToShop
              ? _buildSnapCard(context)
              : const SizedBox.shrink()),
      ],
    );
  }

  Widget _buildSectionLabel({
    required String title,
    String? action,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: RapidTextStyles.subhead.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.15,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action,
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 13,
                  color: RapidColors.inkMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentRow(BuildContext context, String term) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => controller.applySearch(term),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            PhosphorIcon(PhosphorIconsRegular.clockCounterClockwise,
                size: 17, color: RapidColors.inkMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(term,
                  style: RapidTextStyles.body.copyWith(fontSize: 14)),
            ),
            Semantics(
              button: true,
              label: context.l10n.commonRemove,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => controller.removeRecent(term),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: PhosphorIcon(PhosphorIconsRegular.x,
                      size: 13, color: RapidColors.inkMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChip(String label, bool trending) {
    return GestureDetector(
      onTap: () => controller.applySearch(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trending) ...[
              PhosphorIcon(PhosphorIconsRegular.trendUp,
                  size: 13, color: RapidColors.inkMuted),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSnapCard(BuildContext context) {
    return GestureDetector(
      onTap: AppNav.toSnap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RapidColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsRegular.camera,
                  size: 18,
                  color: RapidColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.snapTitle,
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    context.l10n.searchSnapCardBody,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            PhosphorIcon(context.forwardArrow,
                size: 15, color: RapidColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildPharmacyFilterChips(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (PharmacyFilter.all, l10n.searchPharmacyAll),
      (PharmacyFilter.prescription, l10n.searchPharmacyPrescription),
      (PharmacyFilter.otc, l10n.searchPharmacyOtc),
      (PharmacyFilter.brand, l10n.searchPharmacyBrand),
    ];

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(
          children: [
            for (final option in options) ...[
              _PharmacyFilterChip(
                label: option.$2,
                isSelected: controller.pharmacyFilter.value == option.$1,
                onTap: () => controller.pharmacyFilter.value = option.$1,
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsFilterChips(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final filters = controller.activeFilterCount;
      final categoryLabel = controller.categoryLabel;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(
          children: [
            _ResultFilterChip(
              label: filters > 0
                  ? l10n.searchFiltersCount(filters)
                  : l10n.searchFilters,
              icon: PhosphorIconsRegular.slidersHorizontal,
              active: filters > 0,
              onTap: () => controller.showFilterSheet.value = true,
            ),
            if (categoryLabel != null) ...[
              const SizedBox(width: 8),
              _ResultFilterChip(
                label: categoryLabel,
                icon: PhosphorIconsRegular.x,
                active: true,
                onTap: controller.clearCategory,
              ),
            ],
            const SizedBox(width: 8),
            _ResultFilterChip(
              label: l10n.productInStock,
              active: controller.inStockOnly.value,
              onTap: () =>
                  controller.inStockOnly.value = !controller.inStockOnly.value,
            ),
            const SizedBox(width: 8),
            _ResultFilterChip(
              label: l10n.searchSortPopular,
              active: controller.sort.value == SearchSort.popular,
              onTap: () => controller.toggleSort(SearchSort.popular),
            ),
            const SizedBox(width: 8),
            _ResultFilterChip(
              label: l10n.searchSortRating,
              active: controller.sort.value == SearchSort.rating,
              onTap: () => controller.toggleSort(SearchSort.rating),
            ),
            const SizedBox(width: 8),
            _ResultFilterChip(
              label: l10n.searchSortPrice,
              active: controller.sort.value == SearchSort.price,
              onTap: () => controller.toggleSort(SearchSort.price),
            ),
            const SizedBox(width: 8),
            _ResultFilterChip(
              label: l10n.searchSortNewest,
              active: controller.sort.value == SearchSort.newest,
              onTap: () => controller.toggleSort(SearchSort.newest),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildResultsCountRow(BuildContext context, {bool items = false}) {
    final l10n = context.l10n;
    return Obx(() {
      final total = controller.totalResults.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                controller.isLoadingProducts.value
                    ? l10n.commonLoading
                    : items
                        ? l10n.searchItemCount(total)
                        : l10n.searchResultCount(total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RapidTextStyles.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RapidColors.ink,
                ),
              ),
            ),
            PopupMenuButton<SearchSort>(
              initialValue: controller.sort.value,
              onSelected: controller.setSort,
              color: RapidColors.surface,
              tooltip: l10n.searchSortBy,
              itemBuilder: (_) => [
                for (final sort in SearchSort.values)
                  PopupMenuItem(
                    value: sort,
                    child: Text(searchSortLabel(l10n, sort),
                        style: RapidTextStyles.body
                            .copyWith(color: RapidColors.ink)),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(PhosphorIconsRegular.arrowsDownUp,
                      size: 15, color: RapidColors.ink),
                  const SizedBox(width: 5),
                  Text(
                    searchSortLabel(l10n, controller.sort.value),
                    style: RapidTextStyles.captionBold.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Loads the next page when the user nears the end of the list.
  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < 600) {
      controller.loadMore();
    }
    return false;
  }

  Widget _buildLoadMoreFooter(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      if (controller.loadMoreFailed.value) {
        return LoadErrorInline(
          title: context.l10n.loadErrorMore,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          onRetry: controller.loadMore,
        );
      }
      return const SizedBox(height: 8);
    });
  }

  Widget _buildProductGrid(BuildContext context) {
    final grocery =
        controller.isOfficialGrocery && !controller.visualSnapResults.value;

    // Every query — typed, submitted, sorted or filtered — swaps the grid for
    // skeletons, so a re-query over existing results still reads as work.
    if (controller.isLoadingProducts.value) {
      return SearchResultsShimmer(classic: !grocery);
    }

    final products = controller.products;
    if (products.isEmpty &&
        controller.needsLocation.value &&
        !controller.visualSnapResults.value) {
      return const SingleChildScrollView(child: SetLocationPrompt());
    }
    if (products.isEmpty) return _buildEmptyState(context);

    if (grocery) {
      return _buildGroceryGrid(context, products);
    }

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              gridDelegate: RapidProductGrid.delegate(
                  context, MediaQuery.sizeOf(context).width - 32),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildClassicCell(context, products[index]),
                childCount: products.length,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildLoadMoreFooter(context)),
        ],
      ),
    );
  }

  Widget _buildClassicCell(BuildContext context, SearchProduct product) {
    // Official grocery items open the grocery page and use its basket;
    // CatalogProductCard / addToCart decide that per product.
    final card = CatalogProductCard(product: product, width: double.infinity);
    final showSimilarity =
        controller.visualSnapResults.value && product.similarity != null;
    final showPharmacyBadge = controller.isPharmacyCategory;

    if (!showSimilarity && !showPharmacyBadge) {
      return Align(alignment: Alignment.topCenter, child: card);
    }
    return Align(
      alignment: Alignment.topCenter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          card,
          if (showSimilarity)
            PositionedDirectional(
                top: 8,
                start: 8,
                child: _SimilarityBadge(percent: product.similarity!)),
          if (showPharmacyBadge)
            PositionedDirectional(
              top: 8,
              end: 8,
              child: _PharmacyRxBadge(
                  requiresPrescription: product.requiresPrescription),
            ),
        ],
      ),
    );
  }

  /// Empty results — distinguishes "the search returned nothing" from "the
  /// request failed", which previously both read as "No products found".
  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;
    if (controller.productsFailed.value) {
      return LoadErrorPage(onRetry: controller.retry);
    }
    final term = controller.query.value.trim();

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.magnifyingGlass,
              size: 34,
              color: RapidColors.inkMuted,
            ),
            const SizedBox(height: 14),
            Text(
              term.isEmpty
                  ? l10n.searchNoProducts
                  : l10n.searchNoResultsFor(term),
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }

  /// Delivery results grid — same card and metrics as the grocery aisle
  /// browse: square image, title, price, inline add/qty stepper.
  Widget _buildGroceryGrid(BuildContext context, List<SearchProduct> products) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 16 padding each side + 12 gutter between two columns.
        final cellWidth = (constraints.maxWidth - 32 - 12) / 2;
        // Room for the fullest card (rating, signal, badge) at this text size.
        final mainAxisExtent = RapidProductGrid.cellExtent(context, cellWidth);

        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            // Scrolling the results drops the keyboard the screen opened with.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: mainAxisExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => GroceryProductCard(
                      product: products[index],
                      width: double.infinity,
                      squareImage: true,
                    ),
                    childCount: products.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildLoadMoreFooter(context)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSnapHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(bottom: BorderSide(color: RapidColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          _backButton(context),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.searchVisualMatches,
              style: RapidTextStyles.subhead.copyWith(fontSize: 17),
            ),
          ),
          GestureDetector(
            onTap: AppNav.toSnap,
            child: Row(
              children: [
                PhosphorIcon(
                  PhosphorIconsRegular.cameraRotate,
                  size: 16,
                  color: RapidColors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  context.l10n.snapRetake,
                  style: RapidTextStyles.captionBold.copyWith(
                    color: RapidColors.primary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefineChips(BuildContext context) {
    final l10n = context.l10n;
    final tags = [
      (SnapRefine.all, l10n.searchPharmacyAll),
      (SnapRefine.inStock, l10n.productInStock),
      (SnapRefine.topRated, l10n.searchSortRating),
      (SnapRefine.lowestPrice, l10n.searchSortPrice),
    ];
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Row(
          children: tags.map((tag) {
            final on = tag.$1 == controller.activeRefineTag.value;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onTap: () => controller.activeRefineTag.value = tag.$1,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: on ? RapidColors.ink : RapidColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: on ? RapidColors.ink : RapidColors.border),
                  ),
                  child: Text(
                    tag.$2,
                    style: RapidTextStyles.captionBold.copyWith(
                      fontSize: 13,
                      color: on ? RapidColors.surface : RapidColors.ink,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField(
      {required this.controller, required this.entry, this.autofocus = false});

  final SearchController controller;

  /// Full-screen entry state (recents / trending) rather than results.
  final bool entry;

  /// Opens the keyboard as soon as the screen appears.
  final bool autofocus;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  SearchController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.searchFocusNode.addListener(_onFocusChange);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    controller.searchFocusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final focused = controller.searchFocusNode.hasFocus;
    final activeBorder = widget.entry || focused;

    return Obx(
      () {
        final queryEmpty = controller.query.value.isEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: activeBorder ? RapidColors.surface : RapidColors.surface2,
            borderRadius: BorderRadius.circular(14),
            border: activeBorder
                ? Border.all(color: RapidColors.ink, width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              PhosphorIcon(
                PhosphorIconsRegular.magnifyingGlass,
                size: 18,
                color: RapidColors.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller.searchTextController,
                  focusNode: controller.searchFocusNode,
                  style: RapidTextStyles.body.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: RapidColors.ink,
                  ),
                  cursorColor: RapidColors.primary,
                  decoration: RapidInputDecoration.borderless(
                    hintText: controller.isOfficialGrocery
                        ? context.l10n.searchHintGrocery
                        : context.l10n.searchHintProducts,
                    hintStyle: RapidTextStyles.body.copyWith(
                      fontSize: 14.5,
                      color: RapidColors.inkMuted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: controller.applySearch,
                ),
              ),
              if (!queryEmpty)
                Semantics(
                  button: true,
                  label: context.l10n.commonClear,
                  child: GestureDetector(
                    onTap: controller.clearQuery,
                    child: PhosphorIcon(PhosphorIconsRegular.x,
                        size: 15, color: RapidColors.inkMuted),
                  ),
                )
              else if (AppConfigController.snapToShopAvailable)
                GestureDetector(
                  onTap: AppNav.toSnap,
                  child: PhosphorIcon(
                    PhosphorIconsRegular.camera,
                    size: 18,
                    color: RapidColors.ink,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ResultFilterChip extends StatelessWidget {
  const _ResultFilterChip({
    required this.label,
    required this.onTap,
    this.icon,
    this.active = false,
  });

  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? RapidColors.ink : RapidColors.surface2,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              PhosphorIcon(
                icon!,
                size: 15,
                color: active ? RapidColors.surface : RapidColors.ink,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? RapidColors.surface : RapidColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PharmacyFilterChip extends StatelessWidget {
  const _PharmacyFilterChip(
      {required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? _pharmacyBlue : RapidColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: isSelected ? _pharmacyBlue : RapidColors.border),
        ),
        child: Text(
          label,
          style: RapidTextStyles.bodyMedium.copyWith(
            fontSize: 13,
            color: isSelected ? Colors.white : RapidColors.ink,
          ),
        ),
      ),
    );
  }
}

class _PharmacyRxBadge extends StatelessWidget {
  const _PharmacyRxBadge({required this.requiresPrescription});

  final bool requiresPrescription;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: requiresPrescription ? _pharmacyBlue : RapidColors.success,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        requiresPrescription
            ? context.l10n.searchRxBadge
            : context.l10n.searchOtcBadge,
        style: RapidTextStyles.micro.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _SimilarityBadge extends StatelessWidget {
  const _SimilarityBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final high = percent >= 85;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: high ? RapidColors.accent : RapidColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.sparkle,
            size: 10,
            color: high ? RapidColors.onAccent : RapidColors.onPrimary,
          ),
          const SizedBox(width: 3),
          Text(
            '$percent%',
            style: RapidTextStyles.micro.copyWith(
              color: high ? RapidColors.onAccent : RapidColors.onPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
              letterSpacing: 0,
              fontFamily: RapidTextStyles.price.fontFamily,
            ),
          ),
        ],
      ),
    );
  }
}
