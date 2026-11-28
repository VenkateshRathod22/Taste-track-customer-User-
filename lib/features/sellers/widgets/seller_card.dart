import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../data/sellers.dart';
import 'seller_avatar.dart';
import 'seller_cover_image.dart';
import 'store_status_widgets.dart';

class SellerCard extends StatelessWidget {
  const SellerCard({
    super.key,
    required this.seller,
    this.wide = false,
    this.onTap,
  });

  final Seller seller;
  final bool wide;
  final VoidCallback? onTap;

  static const _coverHeight = 78.0;
  static const _coverStackHeight = 90.0;
  static const _avatarSize = 44.0;
  static const _avatarOverlap = 22.0;

  String get _categoryLine => seller.category.replaceAll(' & ', ' · ');

  String _deliveryLabel(AppLocalizations l10n) => seller.deliveryFee == 0
      ? l10n.storeFreeDelivery
      : l10n.storeDeliveryFee(Money.format(seller.deliveryFee));

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: wide ? 236 : null,
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RapidColors.border),
        ),
        clipBehavior: Clip.none,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: _coverStackHeight,
                  width: double.infinity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PositionedDirectional(
                        top: 0,
                        start: 0,
                        end: 0,
                        height: _coverHeight,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(17),
                          ),
                          child: StoreAvailabilityDim(
                            seller: seller,
                            child:
                                SellerCoverImage(seller: seller, iconSize: 28),
                          ),
                        ),
                      ),
                      if (!seller.canOrder)
                        PositionedDirectional(
                          top: 10,
                          end: 10,
                          child: StoreStatusTag(seller: seller, compact: true),
                        ),
                      if (seller.badge.isNotEmpty)
                        PositionedDirectional(
                          top: 10,
                          start: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: RapidColors.surface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              seller.badge.toUpperCase(),
                              style: RapidTextStyles.micro.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: RapidColors.ink,
                              ),
                            ),
                          ),
                        ),
                      if (seller.eta.isNotEmpty)
                        PositionedDirectional(
                          top: _coverHeight - 12,
                          end: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: RapidColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: RapidColors.border),
                            ),
                            child: Text(
                              seller.eta,
                              style: RapidTextStyles.captionBold.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              seller.name,
                              style: RapidTextStyles.bodyMedium.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (seller.verified) ...[
                            const SizedBox(width: 5),
                            const SellerVerifiedIcon(size: 15),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _categoryLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          PhosphorIcon(
                            PhosphorIconsFill.star,
                            size: 13,
                            color: RapidColors.warning,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            seller.rating.toStringAsFixed(1),
                            style: RapidTextStyles.captionBold.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              color: RapidColors.border,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _deliveryLabel(context.l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            PositionedDirectional(
              start: 14,
              top: _coverHeight - _avatarOverlap,
              child: SellerAvatar(
                name: seller.name,
                imageUrl: seller.logoUrl,
                size: _avatarSize,
                verified: false,
                borderWidth: 3,
                primaryStyle: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
