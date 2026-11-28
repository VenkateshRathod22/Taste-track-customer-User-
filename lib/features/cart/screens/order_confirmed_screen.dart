import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';

/// Shown right after checkout. The order is only *placed* at this point — the
/// store still has to accept it — so the copy says so, and the customer hears
/// about acceptance through push and the in-app inbox.
class OrderConfirmedScreen extends StatelessWidget {
  const OrderConfirmedScreen({
    super.key,
    required this.orderNumber,
    String? storeName,
    this.orderDbId,
  }) : _storeName = storeName;

  /// Reads the route once, when it is built (`Get.parameters` /
  /// `Get.arguments` follow whatever route is on top).
  factory OrderConfirmedScreen.fromRoute() {
    final args = Get.arguments;
    final name = args is Map && args['storeName'] is String
        ? (args['storeName'] as String).trim()
        : '';
    return OrderConfirmedScreen(
      orderNumber: Get.parameters['id'] ?? '',
      storeName: name.isEmpty ? null : name,
      orderDbId:
          args is Map && args['orderId'] is int ? args['orderId'] as int : null,
    );
  }

  /// Customer-facing order number from the route.
  final String orderNumber;
  final String? _storeName;

  String get storeName =>
      _storeName ?? Get.find<AppConfigController>().branding.siteTitle;

  /// Database id, needed to fetch the order on the tracking screen.
  final int? orderDbId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              const Spacer(),
              RapidSuccessCheck(
                color: RapidColors.accent,
                checkColor: RapidColors.onAccent,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.orderPlacedTitle,
                style: RapidTextStyles.displayLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.orderPlacedBody(storeName),
                style:
                    RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _orderTile(context),
              const Spacer(),
              RapidButton(
                label: l10n.orderPlacedTrack,
                icon: const PhosphorIcon(PhosphorIconsRegular.mapPinLine),
                // Must build the concrete path: passing the route pattern
                // with `parameters` leaves the literal ":id" in the URL
                // instead of substituting it.
                onPressed: () => AppNav.offNamed(
                  AppRoutes.orderTrackingWithId('${orderDbId ?? orderNumber}'),
                ),
              ),
              const SizedBox(height: 12),
              RapidButton(
                label: l10n.orderPlacedContinue,
                variant: RapidButtonVariant.ghost,
                onPressed: AppNav.toHome,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orderTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Row(
        children: [
          PhosphorIcon(PhosphorIconsRegular.storefront,
              size: 18, color: RapidColors.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(storeName,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w700)),
                if (orderNumber.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(context.l10n.orderPlacedNumber(orderNumber),
                      style: RapidTextStyles.caption
                          .copyWith(color: RapidColors.inkMuted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
