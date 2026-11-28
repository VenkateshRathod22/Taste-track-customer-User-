import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../sellers/data/sellers.dart';
import '../../sellers/widgets/store_availability_text.dart';

/// Tells the customer a basket's store can't take the order right now —
/// closed outside its hours (with when it opens) or paused by the seller.
///
/// Compact (cart) shows one line; the full version (checkout) adds why
/// Place order is disabled and a "Check again" action.
class StoreClosedNotice extends StatelessWidget {
  const StoreClosedNotice({
    super.key,
    required this.status,
    this.storeName = '',
    this.onCheckAgain,
    this.compact = false,
  });

  final StoreStatus status;

  /// Fallback when [status] carries no name (the basket's own name).
  final String storeName;
  final VoidCallback? onCheckAgain;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = status.name.isNotEmpty ? status.name : storeName;
    final paused = status.isPaused || status.serverBlocked;
    final opensAt = status.opensAt;
    final opens = !paused && opensAt != null && opensAt.isAfter(DateTime.now())
        ? storeOpensLabel(l10n, opensAt, locale: locale)
        : null;

    final String title;
    final String body;
    if (compact) {
      title = paused
          ? l10n.hoursCartPausedNotice(name)
          : l10n.hoursCartClosedNotice(name);
      body = opens ?? '';
    } else if (paused) {
      title = l10n.storePausedTitle;
      body = '${l10n.storePausedBody(name)}\n${l10n.hoursCheckoutClosedBody}';
    } else {
      title = name.isEmpty
          ? l10n.hoursClosedNowTitle
          : l10n.hoursStoreClosedTitle(name);
      body = opens == null
          ? l10n.hoursCheckoutClosedBody
          : '$opens\n${l10n.hoursCheckoutClosedBody}';
    }

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: RapidColors.warningSoft,
        borderRadius: BorderRadius.circular(compact ? 12 : 14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(
            paused ? PhosphorIconsFill.pauseCircle : PhosphorIconsFill.clock,
            size: compact ? 16 : 20,
            color: RapidColors.warning,
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: compact
                      ? RapidTextStyles.caption.copyWith(
                          fontSize: 12.5,
                          height: 1.35,
                          color: RapidColors.ink,
                          fontWeight: FontWeight.w600,
                        )
                      : RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w700),
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: RapidTextStyles.caption.copyWith(
                      fontSize: compact ? 12 : null,
                      height: 1.35,
                    ),
                  ),
                ],
                if (onCheckAgain != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onCheckAgain,
                    child: Text(
                      l10n.hoursCheckAgain,
                      style: RapidTextStyles.captionBold.copyWith(
                        fontSize: 13,
                        color: RapidColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
