import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../search/data/search_products.dart';
import '../../home/widgets/rapid_shimmer.dart';
import '../../sellers/data/sellers.dart';
import '../../sellers/widgets/seller_card.dart';
import '../data/favourites_controller.dart';
import '../data/favourites_repository.dart';
import '../widgets/favourite_button.dart';
import '../../home/widgets/module_back_bar.dart';

/// Profile → Favourites: saved items and saved stores, newest first
/// (docs/ENGAGEMENT.md §Favourites). Un-hearting removes the row; the hearts
/// share FavouritesController with the rest of the app.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  static const route = '/profile/favourites';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: RapidColors.surface,
        appBar: PageBar(
          title: l10n.engFavourites,
          bottom: TabBar(
            labelStyle: RapidTextStyles.bodyMedium,
            labelColor: RapidColors.ink,
            unselectedLabelColor: RapidColors.inkMuted,
            indicatorColor: RapidColors.primary,
            dividerColor: RapidColors.border,
            tabs: [
              Tab(text: l10n.engFavouritesItems),
              Tab(text: l10n.engFavouritesStores)
            ],
          ),
        ),
        body: const TabBarView(children: [
          _FavouriteList(products: true),
          _FavouriteList(products: false)
        ]),
      ),
    );
  }
}

class _FavouriteList extends StatefulWidget {
  const _FavouriteList({required this.products});

  final bool products;

  @override
  State<_FavouriteList> createState() => _FavouriteListState();
}

class _FavouriteListState extends State<_FavouriteList>
    with AutomaticKeepAliveClientMixin {
  final List<SearchProduct> _products = [];
  final List<Seller> _shops = [];
  bool _loading = true;
  bool _failed = false;
  int _page = 0;
  int _lastPage = 1;

  @override
  bool get wantKeepAlive => true;

  FavouritesRepository get _repo => Get.find<FavouritesRepository>();

  @override
  void initState() {
    super.initState();
    FavouritesController.maybe?.ensureLoaded();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _page = 0;
      _lastPage = 1;
    }
    if (_page >= _lastPage) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      if (widget.products) {
        final page = await _repo.fetchProducts(page: _page + 1);
        if (reset) _products.clear();
        _products.addAll(page.items);
        _lastPage = page.lastPage;
      } else {
        final page = await _repo.fetchShops(page: _page + 1);
        if (reset) _shops.clear();
        _shops.addAll(page.items);
        _lastPage = page.lastPage;
      }
      _page++;
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openProduct(SearchProduct p) {
    if (p.official || p.sellerModule == 'grocery') {
      return AppNav.toGroceryProduct('${p.id}');
    }
    if (p.sellerModule == 'food') {
      AppNav.toDishCustomize('${p.id}');
      return;
    }
    AppNav.toProduct('${p.id}');
  }

  void _openShop(Seller s) =>
      s.module == 'food' ? AppNav.toRestaurant(s.id) : AppNav.toSeller(s.id);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = FavouritesController.maybe;

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: controller == null ? _list(null) : Obx(() => _list(controller)),
    );
  }

  Widget _list(FavouritesController? controller) {
    final l10n = context.l10n;
    // Read the sets up front: `where` below never calls its test on an
    // empty list, and an Obx that reads nothing throws.
    controller?.productIds.length;
    controller?.shopSlugs.length;
    // Rows un-hearted here (or elsewhere) drop out straight away.
    final products = _products
        .where((p) => controller?.productIds.contains(p.id) ?? true)
        .toList();
    final shops = _shops
        .where((s) => controller?.shopSlugs.contains(s.id) ?? true)
        .toList();
    final count = widget.products ? products.length : shops.length;

    if (count == 0) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (_loading)
            _FavouritesShimmer(products: widget.products)
          else if (_failed) ...[
            const SizedBox(height: 48),
            LoadErrorPage(onRetry: () => _load(reset: true)),
          ] else
            _Empty(products: widget.products),
        ],
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 300 && !_loading) {
          _load();
        }
        return false;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: count + (_loading ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          if (i >= count) {
            return const Center(
                child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2)));
          }
          if (!widget.products) {
            final shop = shops[i];
            return Stack(
              children: [
                SellerCard(
                    seller: shop, wide: true, onTap: () => _openShop(shop)),
                PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: FavouriteButton.shop(shopSlug: shop.id, size: 36)),
              ],
            );
          }
          final product = products[i];
          return _ProductRow(
              product: product, onTap: () => _openProduct(product), l10n: l10n);
        },
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(
      {required this.product, required this.onTap, required this.l10n});

  final SearchProduct product;
  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: RapidRadius.brLg,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            border: Border.all(color: RapidColors.border),
            borderRadius: RapidRadius.brLg),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: RapidRadius.brMd,
              child: Container(
                width: 64,
                height: 64,
                color: RapidColors.surface2,
                child: product.imageUrl == null
                    ? PhosphorIcon(PhosphorIconsRegular.image,
                        color: RapidColors.border)
                    : Image.network(product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.bodyMedium),
                  if (product.seller.trim().isNotEmpty)
                    Text(product.seller,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption),
                  const SizedBox(height: 4),
                  Text(product.price, style: RapidTextStyles.price),
                  if (!product.inStock)
                    Text(l10n.productOutOfStock,
                        style: RapidTextStyles.caption
                            .copyWith(color: RapidColors.danger)),
                ],
              ),
            ),
            FavouriteButton.product(productId: product.id, filled: false),
          ],
        ),
      ),
    );
  }
}

/// First load: rows shaped like [_ProductRow] or the wide store card.
class _FavouritesShimmer extends StatelessWidget {
  const _FavouritesShimmer({required this.products});

  final bool products;

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              if (products)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      border: Border.all(color: RapidColors.border),
                      borderRadius: RapidRadius.brLg),
                  child: Row(
                    children: [
                      const ShimmerBlock(width: 64, height: 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(
                              widthFactor: i.isEven ? 0.8 : 0.65,
                              child: const ShimmerBlock(height: 13, radius: 6),
                            ),
                            const SizedBox(height: 7),
                            const FractionallySizedBox(
                              widthFactor: 0.45,
                              child: ShimmerBlock(height: 11, radius: 6),
                            ),
                            const SizedBox(height: 9),
                            const ShimmerBlock(
                                width: 56, height: 13, radius: 6),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const ShimmerBlock(width: 28, height: 28, radius: 999),
                    ],
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerBlock(height: 120, radius: 16),
                    const SizedBox(height: 10),
                    FractionallySizedBox(
                      widthFactor: i.isEven ? 0.5 : 0.4,
                      child: const ShimmerBlock(height: 14, radius: 6),
                    ),
                    const SizedBox(height: 7),
                    const FractionallySizedBox(
                      widthFactor: 0.7,
                      child: ShimmerBlock(height: 11, radius: 6),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.products});

  final bool products;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
      child: Column(
        children: [
          PhosphorIcon(PhosphorIconsRegular.heart,
              size: 48, color: RapidColors.inkMuted),
          const SizedBox(height: 16),
          Text(
            products
                ? l10n.engFavouritesEmptyItemsTitle
                : l10n.engFavouritesEmptyStoresTitle,
            style: RapidTextStyles.heading,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            products
                ? l10n.engFavouritesEmptyItemsBody
                : l10n.engFavouritesEmptyStoresBody,
            style: RapidTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
