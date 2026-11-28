import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/widgets/set_location_prompt.dart';
import '../controllers/sellers_controller.dart';
import '../widgets/seller_card.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

class SellersScreen extends GetView<SellersController> {
  const SellersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(
        title: (controller.category?.label.isNotEmpty ?? false)
            ? controller.category!.label
            : context.l10n.storeFeaturedTitle,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Obx(() => _OpenNowChip(
                    selected: controller.openNow.value,
                    onTap: controller.toggleOpenNow,
                  )),
            ),
          ),
          Expanded(child: _buildList(context)),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.shops.isEmpty) {
        return const ListShimmer(leadingSize: 64, lines: 3);
      }

      final shops = controller.shops;
      if (controller.needsLocation.value) {
        return const SingleChildScrollView(child: SetLocationPrompt());
      }
      if (shops.isEmpty) {
        final failed = controller.error.value.isNotEmpty;
        // Pull-to-refresh works on the empty / error state too.
        return RefreshIndicator(
          onRefresh: controller.loadShops,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: failed
                        ? LoadErrorPage(onRetry: controller.loadShops)
                        : Text(
                            controller.openNow.value
                                ? context.l10n.hoursNoOpenStores
                                : context.l10n.storeNoShops,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.body
                                .copyWith(color: RapidColors.inkMuted),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadShops,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 500) controller.loadMore();
            return false;
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: shops.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              if (i == shops.length) {
                if (controller.isLoadingMore.value) {
                  return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2));
                }
                if (controller.loadMoreFailed.value) {
                  return TextButton(
                    onPressed: controller.loadMore,
                    child: Text(context.l10n.screenListLoadMoreFailed),
                  );
                }
                return const SizedBox.shrink();
              }
              final shop = shops[i];
              return SellerCard(
                seller: shop,
                onTap: () => AppNav.toSeller(shop.id),
              );
            },
          ),
        ),
      );
    });
  }
}

/// Toggle pill for the "Open now" filter.
class _OpenNowChip extends StatelessWidget {
  const _OpenNowChip({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? RapidColors.ink : RapidColors.surface2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? RapidColors.ink : RapidColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                PhosphorIconsFill.clock,
                size: 14,
                color: selected ? RapidColors.surface : RapidColors.success,
              ),
              const SizedBox(width: 6),
              Text(
                context.l10n.hoursOpenNow,
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? RapidColors.surface : RapidColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
