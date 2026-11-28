import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show
        CategoryGridData,
        CategoryGridSection,
        CategoryItem,
        EqualGrid,
        ProductCardData,
        ResolvedSection,
        ScreenItemsPage,
        ScreenProductCard,
        SectionLogging,
        SectionTypes,
        StoreCard,
        StoreCardData,
        StoreListChip;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../host/customer_screen_host.dart';
import 'screen_states.dart';

/// Loads one page of a list; [chip] is null or comma-separated chip keys.
/// Null = the request failed.
typedef ScreenPageLoader = Future<ScreenItemsPage?> Function(
    int page, String? chip);

/// An infinitely scrolling list of store / product / category cards with
/// optional store chips — the body of the "See all" screen (§6.4) and the
/// collection screen (P2.3).
class ScreenPagedList extends StatefulWidget {
  const ScreenPagedList({
    super.key,
    required this.host,
    required this.load,
    required this.logging,
    this.chips = const [],
    this.leadingSlivers = const [],
    this.onPage,
  });

  final CustomerScreenHost host;
  final ScreenPageLoader load;

  /// What taps on the cards are reported against.
  final SectionLogging logging;

  /// Store chip filters offered above the list (multi-select).
  final List<StoreListChip> chips;

  /// Slivers above the cards (a collection's cover).
  final List<Widget> leadingSlivers;

  /// Every page that arrived.
  final ValueChanged<ScreenItemsPage>? onPage;

  @override
  State<ScreenPagedList> createState() => _ScreenPagedListState();
}

class _ScreenPagedListState extends State<ScreenPagedList> {
  final _scroll = ScrollController();

  final _stores = <StoreCardData>[];
  final _products = <ProductCardData>[];
  final _categories = <CategoryItem>[];
  final Set<String> _chips = {};

  String _kind = '';
  int _page = 0;
  int? _nextPage = 1;
  bool _loading = false;
  bool _failed = false;
  int _generation = 0;

  CustomerScreenHost get _host => widget.host;

  ResolvedSection get _section => ResolvedSection(
        id: widget.logging.section,
        type: switch (_kind) {
          'products' => SectionTypes.productRail,
          'categories' => SectionTypes.categoryGrid,
          _ => SectionTypes.storeList,
        },
        logging: widget.logging,
      );

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 600) _loadMore();
  }

  Future<void> _restart() async {
    _generation++;
    setState(() {
      _stores.clear();
      _products.clear();
      _categories.clear();
      _page = 0;
      _nextPage = 1;
      _failed = false;
      _loading = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    final next = _nextPage;
    if (_loading || next == null) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    final page =
        await widget.load(next, _chips.isEmpty ? null : _chips.join(','));
    if (!mounted || generation != _generation) return;
    setState(() {
      _loading = false;
      if (page == null) {
        _failed = true;
        return;
      }
      CustomerScreenHost.rememberPageStatuses(page);
      _kind = page.kind;
      _page = page.currentPage;
      _nextPage = page.nextPage;
      _stores.addAll(page.stores);
      _products.addAll(page.products);
      _categories.addAll(page.categories);
    });
    if (page != null) widget.onPage?.call(page);
    // A short first page may not fill the screen: keep going.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadMore();
    });
  }

  void _toggleChip(String key) {
    setState(() => _chips.contains(key) ? _chips.remove(key) : _chips.add(key));
    _restart();
  }

  bool get _isEmpty =>
      _stores.isEmpty && _products.isEmpty && _categories.isEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        if (widget.chips.isNotEmpty) _chipsRow(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _restart,
            color: RapidColors.primary,
            child: ListenableBuilder(
              listenable: _host,
              builder: (context, _) => CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  ...widget.leadingSlivers,
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  ..._contentSlivers(),
                  SliverToBoxAdapter(child: _footer(l10n)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _contentSlivers() {
    if (_page == 0 || _isEmpty) return const [];
    final section = _section;
    switch (_kind) {
      case 'products':
        final rows = (_products.length / 2).ceil();
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: rows,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, row) => EqualGrid(
                columns: 2,
                spacing: 12,
                runSpacing: 14,
                children: [
                  for (final p in _products.skip(row * 2).take(2))
                    ScreenProductCard(
                        product: p, host: _host, section: section),
                ],
              ),
            ),
          ),
        ];
      case 'categories':
        return [
          SliverToBoxAdapter(
            child: CategoryGridSection(
              host: _host,
              section: ResolvedSection(
                id: section.id,
                type: SectionTypes.categoryGrid,
                variant: 'grid',
                data: CategoryGridData(
                  columns: 4,
                  rows: (_categories.length / 4).ceil().clamp(1, 1000),
                  items: List.of(_categories),
                ),
                logging: section.logging,
              ),
            ),
          ),
        ];
      default:
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: _stores.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => StoreCard(
                store: _stores[i],
                host: _host,
                section: section,
                width: null,
              ),
            ),
          ),
        ];
    }
  }

  Widget _footer(AppLocalizations l10n) {
    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: _page == 0 ? 120 : 24),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: RapidColors.primary,
              semanticsLabel: l10n.commonLoading,
            ),
          ),
        ),
      );
    }
    if (_failed && _page == 0) return LoadErrorPage(onRetry: _loadMore);
    if (_failed) {
      return LoadErrorInline(
        title: l10n.loadErrorMore,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        onRetry: _loadMore,
      );
    }
    if (_page > 0 && _isEmpty) {
      return ScreenMessageCard(
        icon: PhosphorIconsRegular.storefront,
        title: l10n.screenEmptyTitle,
        body: _chips.isEmpty ? l10n.screenListEmpty : l10n.screenNoMatches,
      );
    }
    return const SizedBox(height: 32);
  }

  Widget _chipsRow() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        itemCount: widget.chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final chip = widget.chips[i];
          final selected = _chips.contains(chip.key);
          return Semantics(
            button: true,
            selected: selected,
            label: chip.label,
            child: GestureDetector(
              onTap: () => _toggleChip(chip.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: selected ? RapidColors.ink : RapidColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                      color: selected ? RapidColors.ink : RapidColors.border),
                ),
                child: Text(
                  chip.label,
                  style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 13,
                    color: selected ? RapidColors.surface : RapidColors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
