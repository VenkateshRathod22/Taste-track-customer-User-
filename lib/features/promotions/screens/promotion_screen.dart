import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'package:rapidmart_screens/rapidmart_screens.dart' show CouponData;

import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../cart/widgets/catalog_product_card.dart';
import '../../engagement/data/app_links.dart';
import '../../home/widgets/set_location_prompt.dart';
import '../../screens/data/screen_services.dart';
import '../controllers/promotion_controller.dart';
import '../models/promotion_detail.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../search/widgets/search_results_shimmer.dart';
import '../../home/widgets/module_back_bar.dart';

class PromotionScreen extends GetView<PromotionController> {
  const PromotionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final promotion = controller.promotion.value;
      final error = controller.error.value;

      if (controller.isLoading.value && promotion == null) {
        return Scaffold(
          backgroundColor: RapidColors.surface,
          appBar: const PageBar(title: ''),
          body: ListView(
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              DetailShimmer(
                  hero: true, sections: 0, padding: EdgeInsets.all(16)),
              SearchResultsShimmer(itemCount: 4, shrinkWrap: true),
            ],
          ),
        );
      }

      if (error != PromotionLoadError.none || promotion == null) {
        if (error == PromotionLoadError.failed) {
          return _StateScaffold(
              child: LoadErrorPage(onRetry: controller.loadPromotion));
        }
        return _StateScaffold(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.promoNotFound,
                textAlign: TextAlign.center,
                style:
                    RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
              ),
            ],
          ),
        );
      }

      final products = controller.products;

      return Scaffold(
        backgroundColor: RapidColors.surface,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: l10n.commonBack,
                      child: GestureDetector(
                        onTap: AppNav.back,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: RapidColors.surface2,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              context.backArrow,
                              size: 18,
                              color: RapidColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    RapidIconButton(
                      icon:
                          const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
                      filled: true,
                      size: 38,
                      onTap: () => _sharePromotion(context, promotion),
                    ),
                  ],
                ),
              ),
              _PromotionHeader(promotion: promotion),
              Obx(() => _PromotionWindow(
                    promotion: promotion,
                    now: controller.now.value,
                  )),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Text(
                  l10n.promoProductCount(products.length),
                  style: RapidTextStyles.subhead.copyWith(fontSize: 15),
                ),
              ),
              Expanded(
                child: controller.needsLocation.value
                    ? const SingleChildScrollView(child: SetLocationPrompt())
                    : products.isEmpty
                        ? Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                l10n.promoNoProducts,
                                textAlign: TextAlign.center,
                                style: RapidTextStyles.body
                                    .copyWith(color: RapidColors.inkMuted),
                              ),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            gridDelegate: RapidProductGrid.delegate(
                                context, MediaQuery.sizeOf(context).width - 32),
                            itemCount: products.length,
                            itemBuilder: (_, index) {
                              final product = products[index];
                              // The offer price for item-level promotions that
                              // apply by themselves; checkout prices it too.
                              final base = product.priceValue;
                              final offer = base != null &&
                                      promotion
                                          .showsOfferPrice(controller.now.value)
                                  ? promotion.offerPrice(base)
                                  : null;
                              return Align(
                                alignment: Alignment.topCenter,
                                child: CatalogProductCard(
                                  product: product,
                                  width: double.infinity,
                                  price: offer != null
                                      ? Money.format(offer)
                                      : null,
                                  compareAtPrice: offer != null
                                      ? Money.format(base!)
                                      : null,
                                  discountLabel: offer != null
                                      ? '-${((1 - offer / base!) * 100).round()}%'
                                      : null,
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PromotionHeader extends StatelessWidget {
  const _PromotionHeader({required this.promotion});

  final PromotionDetail promotion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = promotion.voucherCode?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: RapidColors.successSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              promotion.discountLabel(l10n),
              style: RapidTextStyles.captionBold
                  .copyWith(color: RapidColors.success),
            ),
          ),
          const SizedBox(height: 10),
          Text(promotion.name, style: RapidTextStyles.heading),
          if (promotion.description != null &&
              promotion.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              promotion.description!,
              style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
            ),
          ],
          if (code.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: code));
                // Remembered so checkout pre-fills it, like Screen Builder
                // coupons.
                ScreenServices.couponMemory?.remember(CouponData(
                  promotionId: promotion.id,
                  code: code,
                  title: promotion.name,
                  expiresAt: promotion.endsAt,
                ));
                RapidToast.success(l10n.screenCouponCopied(code));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.promoUseCode(code),
                        style: RapidTextStyles.subhead
                            .copyWith(color: RapidColors.primary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    PhosphorIcon(PhosphorIconsRegular.copy,
                        size: 16, color: RapidColors.primary),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Ends in 02:14:09" / "Starts in …" / "This offer has ended".
class _PromotionWindow extends StatelessWidget {
  const _PromotionWindow({required this.promotion, required this.now});

  final PromotionDetail promotion;
  final DateTime now;

  static String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hms =
        '${two(d.inHours % 24)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return d.inDays > 0 ? '${d.inDays}d $hms' : hms;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String text;
    final bool warn;
    if (promotion.hasEnded(now)) {
      text = l10n.promoEnded;
      warn = true;
    } else if (!promotion.hasStarted(now)) {
      text = l10n.promoStartsIn(_format(promotion.startsAt!.difference(now)));
      warn = false;
    } else if (promotion.endsAt != null) {
      text = l10n.promoEndsIn(_format(promotion.endsAt!.difference(now)));
      warn = promotion.endsAt!.difference(now) < const Duration(hours: 24);
    } else {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          PhosphorIcon(PhosphorIconsRegular.timer,
              size: 16,
              color: warn ? RapidColors.danger : RapidColors.inkMuted),
          const SizedBox(width: 6),
          Text(
            text,
            style: RapidTextStyles.captionBold.copyWith(
              color: warn ? RapidColors.danger : RapidColors.inkMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shares the offer with its link (docs/ENGAGEMENT.md §Links).
void _sharePromotion(BuildContext context, PromotionDetail promotion) {
  final links = Get.find<AppConfigController>().bootstrap?.links;
  final url = ShareLinks.promotion(links?.baseUrl, promotion.id,
      scheme: links?.scheme ?? 'rapidmart');
  SharePlus.instance.share(ShareParams(
    text: context.l10n.engPromotionShareText(promotion.name, url),
    subject: promotion.name,
  ));
}

class _StateScaffold extends StatelessWidget {
  const _StateScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: const PageBar(title: ''),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: child,
        ),
      ),
    );
  }
}
