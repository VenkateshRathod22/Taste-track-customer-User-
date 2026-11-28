import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../data/sellers.dart';
import 'store_availability_text.dart';

/// Shown on a store or restaurant page while it can't take orders: paused
/// by the seller, or outside its opening hours ("Closed right now · opens
/// tomorrow at 09:00"). Renders nothing while the store can order.
class StoreAvailabilityBanner extends StatelessWidget {
  StoreAvailabilityBanner({
    super.key,
    required Seller seller,
    this.margin = const EdgeInsets.fromLTRB(16, 14, 16, 0),
  })  : status = seller.status,
        storeName = seller.name;

  /// For pages that only know the store's [status] (a product page).
  const StoreAvailabilityBanner.forStatus({
    super.key,
    required this.status,
    this.storeName = '',
    this.margin = const EdgeInsets.fromLTRB(16, 14, 16, 0),
  });

  final StoreStatus status;
  final String storeName;
  final EdgeInsetsGeometry margin;

  /// Snackbar for an add tap on a store that can't order; returns true when
  /// the add was blocked.
  static bool blockIfUnavailable(Seller? seller) =>
      seller != null && blockIfStatusUnavailable(seller.status);

  /// [blockIfUnavailable] for callers that only hold a product: looks the
  /// store up in [StoreStatusRegistry]. Unknown stores aren't blocked —
  /// the checkout quote refuses them instead.
  static bool blockIfKnownUnavailable(String? sellerSlug) {
    final status = StoreStatusRegistry.of(sellerSlug);
    return status != null && blockIfStatusUnavailable(status);
  }

  static bool blockIfStatusUnavailable(StoreStatus status) {
    // Closed but schedulable: the basket fills, checkout picks a slot.
    if (status.canTakeOrders) return false;
    final String title;
    final String body;
    if (status.isPaused || status.serverBlocked) {
      title = l10n.storePausedTitle;
      body = l10n.storePausedBody(status.name);
    } else {
      title = status.name.isEmpty
          ? l10n.hoursClosedNowTitle
          : l10n.hoursStoreClosedTitle(status.name);
      final opensAt = status.opensAt;
      body = opensAt != null && opensAt.isAfter(DateTime.now())
          ? '${storeOpensLabel(l10n, opensAt)}\n${l10n.hoursAddWhenOpen}'
          : l10n.hoursAddWhenOpen;
    }
    RapidToast.warning(body, title: title, icon: PhosphorIconsFill.clock);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (status.canOrder) return const SizedBox.shrink();
    final name = status.name.isNotEmpty ? status.name : storeName;
    final l10n = context.l10n;
    final paused = status.isPaused || status.serverBlocked;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final String title;
    final String body;
    if (paused) {
      title = l10n.storePausedTitle;
      body = l10n.storePausedBody(name);
    } else {
      final opensAt = status.opensAt;
      title = opensAt != null && opensAt.isAfter(DateTime.now())
          ? '${l10n.hoursClosedNowTitle} · '
              '${storeOpensLabel(l10n, opensAt, locale: locale)}'
          : l10n.hoursClosedNowTitle;
      body = status.canSchedule ? l10n.hoursScheduleNote : l10n.hoursBrowseNote;
    }

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(
            paused ? PhosphorIconsFill.pauseCircle : PhosphorIconsFill.clock,
            size: 20,
            color: RapidColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: RapidTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(body, style: RapidTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
