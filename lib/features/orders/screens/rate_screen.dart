import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/orders/models/order_models.dart';
import '../controllers/rate_controller.dart';
import '../widgets/star_rating_input.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

class RateScreen extends GetView<RateController> {
  const RateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(
        title: context.l10n.rateTitle,
        backIcon: PhosphorIconsRegular.x,
      ),
      body: Obx(() {
        if (controller.order.value == null) {
          if (controller.isLoading.value) {
            return const DetailShimmer(sections: 2);
          }
          // A missing order says so; anything else is a failed load.
          final notFound =
              controller.loadError.value == context.l10n.trackingNotFound;
          return LoadErrorPage(
            title: notFound ? context.l10n.trackingNotFound : null,
            onRetry: controller.retry,
          );
        }
        return _form(context);
      }),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: RapidColors.surface.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: RapidColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Obx(() => RapidButton(
                  label: context.l10n.rateSubmit,
                  loading: controller.submitting.value,
                  onPressed: controller.sellerRating.value == 0 ||
                          controller.order.value == null
                      ? null
                      : controller.submit,
                )),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Obx(
          () => _RatingCard(
            title: context.l10n.rateStore,
            name: controller.order.value?.storeName ??
                context.l10n.rateStoreFallback,
            rating: controller.sellerRating.value,
            subtitle: context.l10n.rateStoreSubtitle,
            icon: PhosphorIconsRegular.storefront,
            onRating: controller.setSellerRating,
          ),
        ),
        // Pickup orders and orders the store delivered itself have no rider.
        Obx(() {
          final rider = controller.order.value?.rider;
          if (rider == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: _RatingCard(
              title: context.l10n.rateDelivery,
              name: rider.name.isEmpty
                  ? context.l10n.rateRiderFallback
                  : rider.name,
              rating: controller.deliveryRating.value,
              subtitle: context.l10n.rateDeliverySubtitle,
              icon: PhosphorIconsRegular.moped,
              onRating: controller.setDeliveryRating,
            ),
          );
        }),
        // Optional per-product stars (each becomes that product's review).
        Obx(() {
          final items = controller.reviewableItems;
          if (items.isEmpty) return const SizedBox.shrink();
          final ratings = Map<int, int>.of(controller.itemRatings);
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: _ItemRatingsCard(
              items: items,
              ratings: ratings,
              onRating: controller.setItemRating,
            ),
          );
        }),
        const SizedBox(height: 16),
        TextField(
          controller: controller.comment,
          maxLines: 4,
          maxLength: RateController.maxCommentLength,
          style: RapidTextStyles.body,
          decoration: InputDecoration(
            hintText: context.l10n.rateCommentHint,
            filled: true,
            fillColor: RapidColors.surface,
            border: OutlineInputBorder(
              borderRadius: RapidRadius.brMd,
              borderSide: BorderSide(color: RapidColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: RapidRadius.brMd,
              borderSide: BorderSide(color: RapidColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: RapidRadius.brMd,
              borderSide: BorderSide(color: RapidColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _RatingCard extends StatelessWidget {
  const _RatingCard({
    required this.title,
    required this.name,
    required this.rating,
    required this.subtitle,
    required this.onRating,
    required this.icon,
  });

  final String title;
  final String name;
  final int rating;
  final String subtitle;
  final IconData icon;
  final void Function(int) onRating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: RapidColors.accentSoft, shape: BoxShape.circle),
            child: PhosphorIcon(icon, color: RapidColors.ink, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title,
              style: RapidTextStyles.sectionTitle
                  .copyWith(fontSize: 15, color: RapidColors.ink)),
          Text(name, style: RapidTextStyles.caption),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => onRating(index + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: PhosphorIcon(
                    index < rating
                        ? PhosphorIconsFill.star
                        : PhosphorIconsRegular.star,
                    size: 30,
                    color: index < rating
                        ? RapidColors.warning
                        : RapidColors.border,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: RapidTextStyles.caption),
        ],
      ),
    );
  }
}

class _ItemRatingsCard extends StatelessWidget {
  const _ItemRatingsCard({
    required this.items,
    required this.ratings,
    required this.onRating,
  });

  final List<CustomerOrderItem> items;
  final Map<int, int> ratings;
  final void Function(int productId, int rating) onRating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.rateItemsTitle,
              style: RapidTextStyles.sectionTitle
                  .copyWith(fontSize: 15, color: RapidColors.ink)),
          const SizedBox(height: 2),
          Text(context.l10n.rateItemsSubtitle, style: RapidTextStyles.caption),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: RapidRadius.brMd,
                    child: Container(
                      width: 40,
                      height: 40,
                      color: RapidColors.surface2,
                      child: item.imageUrl == null
                          ? null
                          : Image.network(
                              item.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 6),
                  StarRatingInput(
                    rating: ratings[item.productId] ?? 0,
                    size: 20,
                    spacing: 1,
                    onChanged: (v) => onRating(item.productId!, v),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
