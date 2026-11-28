import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../data/sellers.dart';
import 'store_availability_text.dart';

/// Opacity for the cover of a store that can't order right now — still
/// readable and tappable, just visibly "not now".
const double kUnavailableCoverOpacity = 0.55;

/// Dims [child] (a store card's cover) while [seller] can't take orders.
class StoreAvailabilityDim extends StatelessWidget {
  const StoreAvailabilityDim({
    super.key,
    required this.seller,
    required this.child,
  });

  final Seller seller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (seller.canOrder) return child;
    return Opacity(opacity: kUnavailableCoverOpacity, child: child);
  }
}

/// "Closed" / "Opens 09:00" / "Paused" pill for store cards. Renders nothing
/// while the store can order.
class StoreStatusTag extends StatelessWidget {
  const StoreStatusTag({super.key, required this.seller, this.compact = false});

  final Seller seller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = storeStatusTag(
      context.l10n,
      seller.status,
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    if (label == null) return const SizedBox.shrink();
    final paused = seller.status.isPaused || seller.status.serverBlocked;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: RapidColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: RapidColors.shadowColor.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            paused ? PhosphorIconsFill.pauseCircle : PhosphorIconsFill.clock,
            size: compact ? 11 : 12,
            color: paused ? RapidColors.warning : RapidColors.danger,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            style: RapidTextStyles.captionBold.copyWith(
              fontSize: compact ? 10.5 : 11,
              fontWeight: FontWeight.w700,
              color: RapidColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Open / closed pill for a store page: a green dot with the server's
/// `hours_label` while open, a red one while closed, amber while paused.
/// Renders nothing for an always-open store with no label.
class StoreOpenPill extends StatelessWidget {
  const StoreOpenPill({super.key, required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = seller.status;
    final Color dot;
    final String label;
    if (status.isPaused || status.serverBlocked) {
      dot = RapidColors.warning;
      label = l10n.hoursTagPaused;
    } else if (!status.isOpenNow) {
      dot = RapidColors.danger;
      label = seller.hoursLabel.isNotEmpty && !seller.status.openAtFetch
          ? seller.hoursLabel
          : l10n.hoursClosed;
    } else {
      dot = RapidColors.success;
      // The server's label was built while open; if it was built while
      // closed and the store has since opened, say so plainly.
      label = seller.status.openAtFetch ? seller.hoursLabel : l10n.hoursOpenNow;
      if (label.isEmpty) return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: RapidColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RapidTextStyles.captionBold.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: RapidColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Opening hours" row that expands to the weekly schedule — the locale's
/// first day first, today highlighted, closed days and overnight ranges
/// spelled out. Renders nothing when the seller never set hours.
class StoreHoursSection extends StatefulWidget {
  const StoreHoursSection({
    super.key,
    required this.seller,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Seller seller;
  final EdgeInsetsGeometry padding;

  @override
  State<StoreHoursSection> createState() => _StoreHoursSectionState();
}

class _StoreHoursSectionState extends State<StoreHoursSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final seller = widget.seller;
    if (!seller.hours.isSet) return const SizedBox.shrink();

    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    // MaterialLocalizations counts from Sunday = 0; DateTime from Monday = 1.
    final firstIndex = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final days = buildWeeklySchedule(
      seller.hours,
      today: DateTime.now(),
      firstDayOfWeek: firstIndex == 0 ? DateTime.sunday : firstIndex,
      closedLabel: l10n.hoursClosed,
      allDayLabel: l10n.hoursOpen24h,
      locale: locale,
    );
    final today = days.where((d) => d.isToday).firstOrNull;
    final open = seller.isOpenNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          label: _expanded ? l10n.hoursHideSchedule : l10n.hoursShowSchedule,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: widget.padding,
              child: Row(
                children: [
                  PhosphorIcon(PhosphorIconsRegular.clock,
                      size: 16, color: RapidColors.ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: RapidTextStyles.caption
                            .copyWith(fontSize: 13, height: 1.4),
                        children: [
                          TextSpan(
                            text: l10n.hoursOpeningHours,
                            style: RapidTextStyles.captionBold.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: RapidColors.ink,
                            ),
                          ),
                          if (today != null)
                            TextSpan(
                              text: ' · ${today.hoursLabel}',
                              style: TextStyle(
                                color: open
                                    ? RapidColors.inkMuted
                                    : RapidColors.danger,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: PhosphorIcon(PhosphorIconsRegular.caretDown,
                        size: 15, color: RapidColors.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: AlignmentDirectional.topStart,
          child: !_expanded
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(40, 0, 14, 12),
                  child: Column(
                    children: [for (final day in days) _DayRow(day: day)],
                  ),
                ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});

  final StoreScheduleDay day;

  @override
  Widget build(BuildContext context) {
    final style = RapidTextStyles.caption.copyWith(
      fontSize: 13,
      height: 1.3,
      fontWeight: day.isToday ? FontWeight.w800 : FontWeight.w500,
      color: day.isToday
          ? RapidColors.ink
          : (day.isClosed ? RapidColors.inkMuted : RapidColors.ink),
    );
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: day.isToday ? RapidColors.surface2 : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(day.dayName, style: style)),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Text(
              day.hoursLabel,
              textAlign: TextAlign.end,
              style: style.copyWith(
                color: day.isClosed ? RapidColors.danger : style.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
