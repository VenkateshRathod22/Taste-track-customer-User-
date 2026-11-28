import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/widgets/grocery_product_card.dart';
import '../controllers/grocery_category_controller.dart';
import '../widgets/module_back_bar.dart';
import '../widgets/set_location_prompt.dart';
import '../../search/widgets/search_results_shimmer.dart';

/// Single-store aisle browse for the Grocery module — product grid only,
/// no multi-seller rails or marketplace category home chrome.
class GroceryCategoryScreen extends GetView<GroceryCategoryController> {
  const GroceryCategoryScreen({super.key, this.controllerTag});

  /// Per-page controller tag (see the route's binding).
  final String? controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Obx(() {
          final loading =
              controller.isLoading.value && controller.products.isEmpty;

          return NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 600) controller.loadMore();
              return false;
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ModuleBackBar(
                    title: controller.title,
                    subtitle: loading
                        ? l10n.commonLoading
                        : l10n.groceryItemCount(controller.products.length),
                    trailingIcon: PhosphorIconsRegular.magnifyingGlass,
                    onTrailingTap: () => AppNav.openSearch(
                      official: true,
                      category: controller.categorySlug,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _buildSearchBar(context)),
                if (loading)
                  const SliverToBoxAdapter(
                    child: SearchResultsShimmer(shrinkWrap: true),
                  )
                else if (controller.needsLocation.value)
                  const SliverToBoxAdapter(child: SetLocationPrompt())
                else if (controller.products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: controller.loadFailed.value
                            ? LoadErrorPage(onRetry: controller.loadProducts)
                            : Text(
                                l10n.groceryAisleEmpty,
                                style: RapidTextStyles.body
                                    .copyWith(color: RapidColors.inkMuted),
                                textAlign: TextAlign.center,
                              ),
                      ),
                    ),
                  )
                else
                  Builder(
                    builder: (context) {
                      final screenWidth = MediaQuery.sizeOf(context).width;
                      // 16 padding each side + 12 gutter between two columns.
                      final cellWidth = (screenWidth - 32 - 12) / 2;
                      // Room for the fullest card (rating, signal, badge)
                      // at this text size.
                      final mainAxisExtent =
                          RapidProductGrid.cellExtent(context, cellWidth);

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: mainAxisExtent,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final product = controller.products[index];
                              return GroceryProductCard(
                                product: product,
                                width: double.infinity,
                                squareImage: true,
                              );
                            },
                            childCount: controller.products.length,
                          ),
                        ),
                      );
                    },
                  ),
                if (controller.isLoadingMore.value)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  )
                else if (controller.loadMoreFailed.value)
                  SliverToBoxAdapter(
                    child: TextButton(
                      onPressed: controller.loadMore,
                      child: Text(l10n.screenListLoadMoreFailed),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: GestureDetector(
        onTap: () => AppNav.openSearch(
          official: true,
          category: controller.categorySlug,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: BorderRadius.circular(14),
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
                child: Text(
                  context.l10n.grocerySearchIn(controller.title),
                  style: RapidTextStyles.body.copyWith(
                    fontSize: 14.5,
                    color: RapidColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
