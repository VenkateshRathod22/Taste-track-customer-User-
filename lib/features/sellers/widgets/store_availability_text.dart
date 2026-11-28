import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../data/sellers.dart';

/// Locale for intl formatting outside a widget (snackbars, controllers).
String? get _appLocale => Get.locale?.toLanguageTag();

/// "Opens today at 09:00" / "Opens tomorrow at 09:00" / "Opens Monday at
/// 09:00", in the device's clock and language.
String storeOpensLabel(
  AppLocalizations l10n,
  DateTime opensAt, {
  DateTime? now,
  String? locale,
}) {
  final at = describeOpening(
    opensAt,
    now: now ?? DateTime.now(),
    locale: locale ?? _appLocale,
  );
  return switch (at.day) {
    StoreOpensDay.today => l10n.hoursOpensTodayAt(at.time),
    StoreOpensDay.tomorrow => l10n.hoursOpensTomorrowAt(at.time),
    StoreOpensDay.later => l10n.hoursOpensDayAt(at.weekday, at.time),
  };
}

/// Short card tag for a store that can't take orders: "Paused", "Opens
/// 09:00", "Opens tomorrow", "Opens Mon", or "Closed". Null when the store
/// can order.
String? storeStatusTag(
  AppLocalizations l10n,
  StoreStatus status, {
  DateTime? now,
  String? locale,
}) {
  final at = now ?? DateTime.now();
  if (status.canOrderAt(at)) return null;
  if (status.isPaused || status.serverBlocked) return l10n.hoursTagPaused;
  final opensAt = status.opensAt;
  if (opensAt == null || !opensAt.isAfter(at)) return l10n.hoursClosed;
  final d = describeOpening(opensAt, now: at, locale: locale ?? _appLocale);
  return switch (d.day) {
    StoreOpensDay.today => l10n.hoursTagOpensAt(d.time),
    StoreOpensDay.tomorrow => l10n.hoursTagOpensTomorrow,
    StoreOpensDay.later => l10n.hoursTagOpensDay(d.shortWeekday),
  };
}

/// One line for a closed store: when it opens, or plain "Closed right now".
String storeClosedLine(AppLocalizations l10n, StoreStatus status,
    {String? locale}) {
  final opensAt = status.opensAt;
  if (opensAt == null || !opensAt.isAfter(DateTime.now())) {
    return l10n.hoursClosedNowTitle;
  }
  return storeOpensLabel(l10n, opensAt, locale: locale);
}
