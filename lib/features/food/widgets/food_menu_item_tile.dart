import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

import '../../search/data/search_products.dart';
import 'food_colors.dart';

/// Menu row: text left, 118×110 image right with floating Add / stepper.
class FoodMenuItemTile extends StatelessWidget {
  const FoodMenuItemTile({
    super.key,
    required this.product,
    required this.qty,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    this.description,
    this.veg,
  });

  final SearchProduct product;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String? description;
  final bool? veg;

  @override
  Widget build(BuildContext context) {
    final desc = description ?? product.title;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: FoodColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (veg != null) ...[
                  Container(
                    width: 15,
                    height: 15,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: veg! ? FoodColors.success : FoodColors.danger,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: veg! ? FoodColors.success : FoodColors.danger,
                        ),
                      ),
                    ),
                  ),
                ],
                Text(
                  product.title,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: FoodColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      product.price,
                      style: RapidTextStyles.bodyMedium.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: FoodColors.ink,
                      ),
                    ),
                    // Offer: the struck-through price and the discount.
                    if (product.compare != null)
                      Text(
                        product.compare!,
                        style: RapidTextStyles.caption.copyWith(
                          fontSize: 12.5,
                          color: FoodColors.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    if (product.discount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: FoodColors.danger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.discount!,
                          style: RapidTextStyles.micro.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FoodColors.danger,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.caption.copyWith(
                    fontSize: 12.5,
                    height: 1.4,
                    color: FoodColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 118,
            height: 122,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 118,
                      height: 110,
                      child: product.imageUrl != null
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            )
                          : _placeholder(),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -2,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: !product.inStock
                        ? _soldOut(context)
                        : qty > 0
                            ? _stepper()
                            : _addButton(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return ColoredBox(
      color: FoodColors.field,
      child: Center(
        child: PhosphorIcon(
          PhosphorIconsRegular.image,
          size: 22,
          color: FoodColors.muted,
        ),
      ),
    );
  }

  /// A sold-out dish can't be added (the server would refuse it).
  Widget _soldOut(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: FoodColors.field,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: FoodColors.border),
      ),
      child: Text(
        context.l10n.foodSoldOut,
        style: RapidTextStyles.captionBold.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: FoodColors.muted,
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    return GestureDetector(
      onTap: onAdd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: FoodColors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: FoodColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          context.l10n.commonAdd,
          style: RapidTextStyles.captionBold.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: FoodColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _stepper() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: FoodColors.primary,
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            color: FoodColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: const PhosphorIcon(
              PhosphorIconsBold.minus,
              size: 15,
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$qty',
              style: RapidTextStyles.captionBold.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            child: const PhosphorIcon(
              PhosphorIconsBold.plus,
              size: 15,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
