import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../engagement/data/app_links.dart';
import '../controllers/product_detail_controller.dart';

/// Shares the product's name (and the store it's from) through the OS
/// share sheet.
Future<void> shareProduct(BuildContext context, ProductDetail detail) async {
  final app = Get.find<AppConfigController>().branding.siteTitle;
  final product = detail.summary;
  final text = product.seller.trim().isNotEmpty
      ? context.l10n.productShareTextFromStore(
          product.title, product.price, product.seller.trim(), app)
      : context.l10n.productShareText(product.title, product.price, app);
  // The link opens the product in the app (or its web page).
  final links = Get.find<AppConfigController>().bootstrap?.links;
  final url = detail.shareUrl ??
      ShareLinks.product(links?.baseUrl, product.id,
          module: product.sellerModule,
          official: product.official,
          scheme: links?.scheme ?? 'rapidmart');
  await SharePlus.instance
      .share(ShareParams(text: '$text\n$url', subject: product.title));
}

/// Not-found / failed state for both product page layouts.
class ProductLoadErrorScaffold extends StatelessWidget {
  const ProductLoadErrorScaffold({super.key, required this.controller});

  final ProductDetailController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = controller.error.value == ProductLoadError.failed;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        backgroundColor: RapidColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: PhosphorIcon(context.backArrow, color: RapidColors.ink),
          tooltip: l10n.commonBack,
          onPressed: AppNav.back,
        ),
      ),
      body: failed
          ? LoadErrorPage(onRetry: controller.loadProduct)
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.package,
                      size: 48,
                      color: RapidColors.inkMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.productNotFound,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.body,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Stars + "4.6 · 12 reviews" for the product itself. Callers only show it
/// when the product has at least one review.
class ProductRatingRow extends StatelessWidget {
  const ProductRatingRow({
    super.key,
    required this.rating,
    required this.reviews,
  });

  final double rating;
  final int reviews;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          5,
          (i) => PhosphorIcon(
            i < rating.round()
                ? PhosphorIconsFill.star
                : PhosphorIconsRegular.star,
            size: 15,
            color: RapidColors.warning,
          ),
        ),
        const SizedBox(width: 6),
        Text(rating.toStringAsFixed(1), style: RapidTextStyles.captionBold),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            context.l10n.productReviewCount(reviews),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RapidTextStyles.caption,
          ),
        ),
      ],
    );
  }
}

/// Round − / + target used by the product page steppers.
class ProductQtyButton extends StatelessWidget {
  const ProductQtyButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: PhosphorIcon(
            icon,
            size: 16,
            color: onTap == null ? RapidColors.border : RapidColors.ink,
          ),
        ),
      ),
    );
  }
}
