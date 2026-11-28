import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../controllers/search_controller.dart';
import '../data/search_facets.dart';

/// Search filters. Every control maps to a parameter the products API
/// supports (sort, min/max price, in stock) and re-runs the query as soon
/// as it changes, so the button always shows the server's real count.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key, required this.controller});

  final SearchController controller;

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  SearchController get controller => widget.controller;

  /// Selected rail entry, and the "search across filters" text.
  int _pane = 0;
  String _find = '';

  @override
  void initState() {
    super.initState();
    controller.loadFacets();
  }

  /// The rail: always Sort, Price, Rating, Deals & delivery; Category and
  /// Store once the results span more than one.
  List<_Pane> _panes(AppLocalizations l10n, SearchFacets facets) => [
        _Pane(l10n.searchSortBy, controller.sort.value != SearchSort.relevance,
            _sortPane),
        _Pane(
            l10n.searchPrice,
            controller.minPrice.value != null ||
                controller.maxPrice.value != null,
            _pricePane),
        if (facets.ratings.isNotEmpty || controller.minRating.value != null)
          _Pane(l10n.searchRating, controller.minRating.value != null,
              _ratingPane),
        _Pane(
            l10n.searchDealsDelivery,
            controller.onSaleOnly.value ||
                controller.priceDropOnly.value ||
                controller.freeDeliveryOnly.value ||
                !controller.inStockOnly.value,
            _dealsPane),
        if (facets.categories.length > 1 ||
            controller.categoryFilters.isNotEmpty)
          _Pane(l10n.searchCategory, controller.categoryFilters.isNotEmpty,
              _categoryPane),
        if (facets.sellers.length > 1 || controller.sellerFilters.isNotEmpty)
          _Pane(l10n.searchStore, controller.sellerFilters.isNotEmpty,
              _storePane),
      ];

  Widget _sortPane(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final sort in SearchSort.values)
          _CheckRow(
            label: searchSortSheetLabel(l10n, sort),
            selected: controller.sort.value == sort,
            radio: true,
            onTap: () => controller.setSort(sort),
          ),
      ],
    );
  }

  Widget _pricePane(BuildContext context) {
    final l10n = context.l10n;
    final facets = controller.facets.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _PriceField(
                controller: _min,
                hint: l10n.searchPriceMin,
                onChanged: (v) => controller.minPrice.value = _parse(v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('–',
                  style: RapidTextStyles.body
                      .copyWith(color: RapidColors.inkMuted)),
            ),
            Expanded(
              child: _PriceField(
                controller: _max,
                hint: l10n.searchPriceMax,
                onChanged: (v) => controller.maxPrice.value = _parse(v),
              ),
            ),
          ],
        ),
        if (facets.minPrice != null && facets.maxPrice != null) ...[
          const SizedBox(height: 10),
          Text(
            l10n.searchPriceRange(
                Money.format(facets.minPrice!), Money.format(facets.maxPrice!)),
            style: RapidTextStyles.caption,
          ),
        ],
      ],
    );
  }

  Widget _ratingPane(BuildContext context) {
    final l10n = context.l10n;
    final facets = controller.facets.value;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final floor in const [4.5, 4.0, 3.5])
          _Tile(
            icon: PhosphorIconsFill.star,
            label: l10n.searchRatingAtLeast(floor.toStringAsFixed(1)),
            count: facets.ratings[floor],
            selected: controller.minRating.value == floor,
            onTap: () => controller.minRating.value =
                controller.minRating.value == floor ? null : floor,
          ),
      ],
    );
  }

  Widget _dealsPane(BuildContext context) {
    final l10n = context.l10n;
    final facets = controller.facets.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CheckRow(
          label: l10n.searchOnSale,
          count: facets.onSale,
          selected: controller.onSaleOnly.value,
          onTap: () => controller.onSaleOnly.toggle(),
        ),
        _CheckRow(
          label: l10n.searchPriceDrop,
          count: facets.priceDrop,
          selected: controller.priceDropOnly.value,
          onTap: () => controller.priceDropOnly.toggle(),
        ),
        _CheckRow(
          label: l10n.foodFreeDelivery,
          count: facets.freeDelivery,
          selected: controller.freeDeliveryOnly.value,
          onTap: () => controller.freeDeliveryOnly.toggle(),
        ),
        _CheckRow(
          label: l10n.searchInStockOnly,
          count: facets.inStock,
          selected: controller.inStockOnly.value,
          onTap: () => controller.inStockOnly.toggle(),
        ),
      ],
    );
  }

  Widget _categoryPane(BuildContext context) => _optionList(
        controller.facets.value.categories,
        controller.categoryFilters,
        controller.toggleCategoryFilter,
      );

  Widget _storePane(BuildContext context) => _optionList(
        controller.facets.value.sellers,
        controller.sellerFilters,
        controller.toggleSellerFilter,
      );

  Widget _optionList(List<FacetOption> options, Set<String> selected,
      ValueChanged<String> toggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in options)
          _CheckRow(
            label: option.name,
            count: option.count,
            selected: selected.contains(option.slug),
            onTap: () => toggle(option.slug),
          ),
      ],
    );
  }

  /// "Search across filters": matching categories and stores in one list.
  Widget _matches(BuildContext context, SearchFacets facets) {
    bool hit(FacetOption o) => o.name.toLowerCase().contains(_find);
    final categories = facets.categories.where(hit).toList();
    final stores = facets.sellers.where(hit).toList();
    if (categories.isEmpty && stores.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text(context.l10n.searchFilterNoMatch,
            textAlign: TextAlign.center, style: RapidTextStyles.caption),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in categories)
          _CheckRow(
            label: option.name,
            count: option.count,
            selected: controller.categoryFilters.contains(option.slug),
            onTap: () => controller.toggleCategoryFilter(option.slug),
          ),
        for (final option in stores)
          _CheckRow(
            label: option.name,
            count: option.count,
            icon: PhosphorIconsRegular.storefront,
            selected: controller.sellerFilters.contains(option.slug),
            onTap: () => controller.toggleSellerFilter(option.slug),
          ),
      ],
    );
  }

  late final TextEditingController _min =
      TextEditingController(text: _formatInput(controller.minPrice.value));
  late final TextEditingController _max =
      TextEditingController(text: _formatInput(controller.maxPrice.value));

  static String _formatInput(double? value) {
    if (value == null) return '';
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  static double? _parse(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    return (value == null || value < 0) ? null : value;
  }

  void _close() => controller.showFilterSheet.value = false;

  void _reset() {
    _min.clear();
    _max.clear();
    controller.resetFilters();
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Stack(
      children: [
        GestureDetector(
          onTap: _close,
          child: Container(color: Colors.black.withValues(alpha: 0.45)),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.86),
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom),
            decoration: BoxDecoration(
              color: RapidColors.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: RapidColors.shadowColor,
                  blurRadius: 40,
                  offset: const Offset(0, -12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: RapidColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.searchFilters,
                          style: RapidTextStyles.heading.copyWith(fontSize: 19),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.commonClose,
                        child: GestureDetector(
                          onTap: _close,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: RapidColors.surface2,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: PhosphorIcon(PhosphorIconsRegular.x,
                                  size: 16, color: RapidColors.ink),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: RapidSearchBar(
                    hint: l10n.searchFilterSearchHint,
                    onChanged: (v) =>
                        setState(() => _find = v.trim().toLowerCase()),
                  ),
                ),
                Divider(height: 1, color: RapidColors.border),
                Flexible(
                  child: Obx(() {
                    final facets = controller.facets.value;
                    final panes = _panes(l10n, facets);
                    final pane = _pane.clamp(0, panes.length - 1);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 128,
                          child: ColoredBox(
                            color: RapidColors.surface2,
                            child: ListView(
                              padding: EdgeInsets.zero,
                              children: [
                                for (var i = 0; i < panes.length; i++)
                                  _RailItem(
                                    label: panes[i].label,
                                    selected: _find.isEmpty && i == pane,
                                    active: panes[i].active,
                                    onTap: () => setState(() {
                                      _pane = i;
                                      _find = '';
                                    }),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                            child: _find.isEmpty
                                ? panes[pane].build(context)
                                : _matches(context, facets),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: RapidColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: _reset,
                          style: TextButton.styleFrom(
                            foregroundColor: RapidColors.ink,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: Text(
                            l10n.searchReset,
                            style: RapidTextStyles.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationThickness: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(
                            () => RapidButton(
                              label: l10n.searchShowResults(
                                  controller.totalResults.value),
                              variant: RapidButtonVariant.primary,
                              loading: controller.isLoadingProducts.value,
                              onPressed: _close,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Localized label for a [SearchSort] (quick chips).
String searchSortLabel(AppLocalizations l10n, SearchSort sort) =>
    switch (sort) {
      SearchSort.relevance => l10n.searchSortRelevance,
      SearchSort.popular => l10n.searchSortPopular,
      SearchSort.price => l10n.searchSortPrice,
      SearchSort.priceDesc => l10n.searchSortPriceHigh,
      SearchSort.rating => l10n.searchSortRating,
      SearchSort.newest => l10n.searchSortNewest,
    };

/// The filter sheet's longer sort wording ("Price: low to high").
String searchSortSheetLabel(AppLocalizations l10n, SearchSort sort) =>
    switch (sort) {
      SearchSort.price => l10n.searchSortPriceLow,
      _ => searchSortLabel(l10n, sort),
    };

/// One rail entry of the filter sheet.
class _Pane {
  const _Pane(this.label, this.active, this.build);

  final String label;

  /// A filter in this pane is set (dot on the rail).
  final bool active;
  final Widget Function(BuildContext context) build;
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.selected,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
          decoration: BoxDecoration(
            color: selected ? RapidColors.surface : null,
            border: BorderDirectional(
              end: BorderSide(
                color: selected ? RapidColors.primary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (active)
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                      color: RapidColors.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A selectable row: label, optional count, check / radio mark.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.radio = false,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final bool radio;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final mark = radio
        ? (selected
            ? PhosphorIconsFill.radioButton
            : PhosphorIconsRegular.circle)
        : (selected
            ? PhosphorIconsFill.checkSquare
            : PhosphorIconsRegular.square);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: RapidRadius.brSm,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              if (icon != null) ...[
                PhosphorIcon(icon!, size: 16, color: RapidColors.inkMuted),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.callout.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Text(compactCount(count!), style: RapidTextStyles.caption),
              ],
              const SizedBox(width: 8),
              PhosphorIcon(mark,
                  size: 20,
                  color: selected ? RapidColors.primary : RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon tile (rating floors): icon, label and count, outlined when picked.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: RapidRadius.brMd,
        child: Container(
          width: 96,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? RapidColors.accentSoft : RapidColors.surface,
            borderRadius: RapidRadius.brMd,
            border: Border.all(
              color: selected ? RapidColors.primary : RapidColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              PhosphorIcon(icon, size: 20, color: RapidMerchColors.star),
              const SizedBox(height: 6),
              Text(label,
                  style: RapidTextStyles.captionBold.copyWith(fontSize: 13.5)),
              if (count != null)
                Text(compactCount(count!), style: RapidTextStyles.caption),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          LengthLimitingTextInputFormatter(9),
        ],
        style: RapidTextStyles.body.copyWith(color: RapidColors.ink),
        decoration: RapidInputDecoration.borderless(
          hintText: hint,
          hintStyle: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
        ).copyWith(
          suffixText: Money.symbol,
          suffixStyle:
              RapidTextStyles.caption.copyWith(color: RapidColors.inkMuted),
        ),
      ),
    );
  }
}
