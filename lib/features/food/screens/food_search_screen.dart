import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/add_to_cart.dart';
import '../../home/widgets/set_location_prompt.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/sellers.dart';
import '../../sellers/widgets/store_status_widgets.dart';
import '../controllers/food_search_controller.dart';
import '../widgets/food_colors.dart';
import '../../home/widgets/page_shimmers.dart';

/// Food-only search — restaurants matched by name or menu items.
class FoodSearchScreen extends GetView<FoodSearchController> {
  const FoodSearchScreen({super.key, this.controllerTag});

  /// Per-page controller tag (see FoodSearchBinding).
  final String? controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoodColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTopBar(context),
            Expanded(
              child: Obx(() {
                if (controller.needsLocation.value) {
                  return const SingleChildScrollView(
                      child: SetLocationPrompt());
                }

                if (controller.isLoading.value &&
                    controller.restaurants.isEmpty &&
                    controller.dishes.isEmpty) {
                  return const ListShimmer(
                      leadingSize: 64, lines: 3, cards: false);
                }

                if (controller.showEmptyState) {
                  return _buildIdleHint(context);
                }

                if (controller.loadFailed.value) {
                  return LoadErrorPage(onRetry: controller.retry);
                }

                if (controller.restaurants.isEmpty &&
                    controller.dishes.isEmpty) {
                  return _buildNoResults(context);
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                  children: [
                    if (controller.restaurants.isNotEmpty) ...[
                      _sectionTitle(context.l10n.foodRestaurants),
                      ...controller.restaurants
                          .map((s) => _restaurantRow(context, s)),
                    ],
                    if (controller.dishes.isNotEmpty) ...[
                      _sectionTitle(context.l10n.foodSearchDishes),
                      ...controller.dishes.map((d) => _dishRow(context, d)),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: AppNav.back,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: FoodColors.field,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(
                  context.backArrow,
                  size: 18,
                  color: FoodColors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: _FoodSearchField(controller: controller)),
        ],
      ),
    );
  }

  Widget _buildIdleHint(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.forkKnife,
            size: 40,
            color: FoodColors.muted.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 14),
          Text(
            context.l10n.foodSearchIdleTitle,
            style: RapidTextStyles.bodyMedium.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FoodColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.foodSearchIdleBody,
            textAlign: TextAlign.center,
            style: RapidTextStyles.body.copyWith(
              fontSize: 13.5,
              color: FoodColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.magnifyingGlass,
            size: 36,
            color: FoodColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.foodSearchNoResults(controller.query.value.trim()),
            textAlign: TextAlign.center,
            style: RapidTextStyles.body.copyWith(color: FoodColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: Text(
        title,
        style: RapidTextStyles.sectionTitle.copyWith(
          fontSize: 16,
          color: FoodColors.ink,
        ),
      ),
    );
  }

  /// A matching dish: tap opens its option sheet (or adds a plain dish).
  Widget _dishRow(BuildContext context, SearchProduct dish) {
    return ListTile(
      onTap: () => addToCart(dish),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 52,
          height: 52,
          child: ColoredBox(
            color: FoodColors.field,
            child: dish.imageUrl != null
                ? Image.network(dish.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink())
                : null,
          ),
        ),
      ),
      title: Text(
        dish.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RapidTextStyles.bodyMedium
            .copyWith(fontWeight: FontWeight.w700, color: FoodColors.ink),
      ),
      subtitle: Text(
        [dish.price, if (dish.seller.isNotEmpty) dish.seller].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RapidTextStyles.caption.copyWith(color: FoodColors.muted),
      ),
      trailing: dish.inStock
          ? PhosphorIcon(PhosphorIconsBold.plusCircle,
              size: 22, color: FoodColors.primary)
          : Text(context.l10n.foodSoldOut,
              style: RapidTextStyles.caption.copyWith(color: FoodColors.muted)),
    );
  }

  Widget _restaurantRow(BuildContext context, Seller seller) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: () => AppNav.toRestaurant(seller.id),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: StoreAvailabilityDim(
            seller: seller,
            child: SizedBox(
              width: 52,
              height: 52,
              child: ColoredBox(
                color: seller.soft,
                child: seller.coverUrl != null
                    ? Image.network(
                        seller.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: PhosphorIcon(
                            PhosphorIconsFill.forkKnife,
                            size: 22,
                            color: seller.color,
                          ),
                        ),
                      )
                    : Center(
                        child: PhosphorIcon(
                          PhosphorIconsFill.forkKnife,
                          size: 22,
                          color: seller.color,
                        ),
                      ),
              ),
            ),
          ),
        ),
        title: Text(
          seller.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RapidTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: FoodColors.ink,
          ),
        ),
        subtitle: Text(
          [
            if (seller.category.isNotEmpty) seller.category,
            if (seller.eta.isNotEmpty) seller.eta,
            if (seller.rating > 0) seller.rating.toStringAsFixed(1),
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RapidTextStyles.caption.copyWith(color: FoodColors.muted),
        ),
        trailing: seller.canOrder
            ? PhosphorIcon(
                context.forwardCaret,
                size: 16,
                color: FoodColors.muted,
              )
            : StoreStatusTag(seller: seller, compact: true),
      ),
    );
  }
}

class _FoodSearchField extends StatefulWidget {
  const _FoodSearchField({required this.controller});

  final FoodSearchController controller;

  @override
  State<_FoodSearchField> createState() => _FoodSearchFieldState();
}

class _FoodSearchFieldState extends State<_FoodSearchField> {
  FoodSearchController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.searchFocusNode.addListener(_onFocusChange);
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

    return Obx(() {
      final queryEmpty = controller.query.value.isEmpty;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: focused ? FoodColors.surface : FoodColors.field,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: focused ? FoodColors.ink : FoodColors.border,
            width: focused ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.magnifyingGlass,
              size: 18,
              color: focused ? FoodColors.ink : FoodColors.muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller.searchTextController,
                focusNode: controller.searchFocusNode,
                textInputAction: TextInputAction.search,
                onSubmitted: controller.search,
                cursorColor: FoodColors.primary,
                style: RapidTextStyles.body.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: FoodColors.ink,
                ),
                decoration: RapidInputDecoration.borderless(
                  hintText: context.l10n.foodSearchFieldHint,
                  hintStyle: RapidTextStyles.body.copyWith(
                    fontSize: 14.5,
                    color: FoodColors.muted,
                    fontWeight: FontWeight.w400,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (!queryEmpty)
              GestureDetector(
                onTap: controller.clearQuery,
                child: PhosphorIcon(
                  PhosphorIconsRegular.xCircle,
                  size: 18,
                  color: FoodColors.muted,
                ),
              ),
          ],
        ),
      );
    });
  }
}
