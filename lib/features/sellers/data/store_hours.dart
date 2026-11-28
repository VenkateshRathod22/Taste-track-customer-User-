import 'package:intl/intl.dart';

/// Wraps [text] in a left-to-right isolate (U+2066 … U+2069) so a time or a
/// "18:00 – 02:00" range keeps its order inside Arabic text.
String ltrIsolate(String text) => '\u2066$text\u2069';

/// A wall-clock time from the store's schedule ("09:00", or "24:00" for the
/// end of the day), kept as minutes since midnight.
class StoreTime {
  const StoreTime(this.minutes);

  /// 0 … 1440 (1440 = "24:00").
  final int minutes;

  static StoreTime? parse(Object? raw) {
    if (raw is! String) return null;
    final match = RegExp(r'^\s*(\d{1,2}):(\d{2})').firstMatch(raw);
    if (match == null) return null;
    final h = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    if (m > 59 || h > 24 || (h == 24 && m != 0)) return null;
    return StoreTime(h * 60 + m);
  }

  /// Locale-formatted 24-hour clock; "24:00" reads as midnight ("00:00").
  String format([String? locale]) {
    final m = minutes % 1440;
    return DateFormat.Hm(locale).format(DateTime(2000, 1, 1, m ~/ 60, m % 60));
  }
}

/// One open interval of a day. `close <= open` runs past midnight.
class StoreHoursRange {
  const StoreHoursRange({required this.open, required this.close});

  final StoreTime open;
  final StoreTime close;

  static StoreHoursRange? fromJson(Object? json) {
    if (json is! Map) return null;
    final open = StoreTime.parse(json['open']);
    final close = StoreTime.parse(json['close']);
    if (open == null || close == null) return null;
    return StoreHoursRange(open: open, close: close);
  }

  /// Midnight to midnight ("00:00"–"24:00", or "00:00"–"00:00").
  bool get isAllDay =>
      open.minutes == 0 && (close.minutes == 1440 || close.minutes == 0);

  /// Ends after midnight, e.g. 18:00 – 02:00.
  bool get isOvernight => !isAllDay && close.minutes <= open.minutes;

  /// "18:00 – 02:00", isolated left-to-right for Arabic.
  String label([String? locale]) =>
      ltrIsolate('${open.format(locale)} – ${close.format(locale)}');
}

/// The `hours` block of SellerProfileResource.
///
/// [weekly] is null when the seller never set hours — the store counts as
/// always open and the app shows no schedule. A day with no ranges is closed.
class StoreHours {
  const StoreHours({this.weekly, this.timezone});

  /// Keyed by [DateTime.monday] … [DateTime.sunday].
  final Map<int, List<StoreHoursRange>>? weekly;
  final String? timezone;

  static const _dayKeys = {
    'mon': DateTime.monday,
    'tue': DateTime.tuesday,
    'wed': DateTime.wednesday,
    'thu': DateTime.thursday,
    'fri': DateTime.friday,
    'sat': DateTime.saturday,
    'sun': DateTime.sunday,
  };

  bool get isSet => weekly != null;

  List<StoreHoursRange> rangesFor(int weekday) =>
      weekly?[weekday] ?? const <StoreHoursRange>[];

  factory StoreHours.fromJson(Object? json) {
    if (json is! Map) return const StoreHours();
    final timezone = json['timezone'] as String?;
    final rawWeekly = json['weekly'];
    if (rawWeekly is! Map) return StoreHours(timezone: timezone);

    final weekly = <int, List<StoreHoursRange>>{
      for (final day in _dayKeys.values) day: const <StoreHoursRange>[],
    };
    rawWeekly.forEach((key, value) {
      final k = '$key'.toLowerCase();
      final day = _dayKeys[k.length >= 3 ? k.substring(0, 3) : k];
      if (day == null || value is! List) return;
      final ranges = value
          .map(StoreHoursRange.fromJson)
          .whereType<StoreHoursRange>()
          .toList(growable: false)
        ..sort((a, b) => a.open.minutes.compareTo(b.open.minutes));
      weekly[day] = ranges;
    });
    return StoreHours(weekly: weekly, timezone: timezone);
  }
}

/// One row of the weekly schedule as the app shows it.
class StoreScheduleDay {
  const StoreScheduleDay({
    required this.weekday,
    required this.dayName,
    required this.hoursLabel,
    required this.isToday,
    required this.isClosed,
  });

  final int weekday;

  /// Localized full weekday name ("Monday", "الاثنين").
  final String dayName;

  /// "09:00 – 22:00", several ranges joined with ", ", or the closed /
  /// open-all-day label.
  final String hoursLabel;
  final bool isToday;
  final bool isClosed;
}

/// The week as display rows, starting on [firstDayOfWeek] (a
/// [DateTime.weekday] value — the locale's first day). Empty when the
/// seller never set hours.
List<StoreScheduleDay> buildWeeklySchedule(
  StoreHours hours, {
  required DateTime today,
  required int firstDayOfWeek,
  required String closedLabel,
  required String allDayLabel,
  String? locale,
}) {
  if (!hours.isSet) return const [];
  // 2024-01-01 was a Monday: a fixed week to name the days from.
  final names = DateFormat.EEEE(locale);
  return [
    for (var i = 0; i < 7; i++)
      () {
        final weekday = (firstDayOfWeek - 1 + i) % 7 + 1;
        final ranges = hours.rangesFor(weekday);
        final String label;
        if (ranges.isEmpty) {
          label = closedLabel;
        } else if (ranges.any((r) => r.isAllDay)) {
          label = allDayLabel;
        } else {
          label = ranges.map((r) => r.label(locale)).join(', ');
        }
        return StoreScheduleDay(
          weekday: weekday,
          dayName: names.format(DateTime(2024, 1, weekday)),
          hoursLabel: label,
          isToday: today.weekday == weekday,
          isClosed: ranges.isEmpty,
        );
      }(),
  ];
}

/// When a closed store opens again, relative to [now].
enum StoreOpensDay { today, tomorrow, later }

/// [opensAt] (converted to the device's clock) split into what the UI needs
/// to say "opens today at 09:00", "opens tomorrow at 09:00" or "opens
/// Monday at 09:00". [time] is already isolated left-to-right.
({StoreOpensDay day, String time, String weekday, String shortWeekday})
    describeOpening(DateTime opensAt, {required DateTime now, String? locale}) {
  final local = opensAt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(local.year, local.month, local.day);
  final diff = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
  return (
    day: diff <= 0
        ? StoreOpensDay.today
        : diff == 1
            ? StoreOpensDay.tomorrow
            : StoreOpensDay.later,
    time: ltrIsolate(DateFormat.Hm(locale).format(local)),
    weekday: DateFormat.EEEE(locale).format(local),
    shortWeekday: DateFormat.E(locale).format(local),
  );
}
