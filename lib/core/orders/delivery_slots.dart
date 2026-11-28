/// A delivery window a store offers for a scheduled order
/// (`GET /api/sellers/{slug}/delivery-slots`).
class DeliverySlot {
  const DeliverySlot({
    required this.start,
    required this.end,
    required this.label,
    this.dayLabel = '',
  });

  /// UTC ISO 8601 — sent back as `scheduled_for`.
  final String start;
  final String end;

  /// "7:30 – 8:00 PM" in the store's timezone.
  final String label;

  /// "Today" / "Tomorrow" / "Wed 15 Oct".
  final String dayLabel;

  /// "Tomorrow, 7:30 – 8:00 PM".
  String get fullLabel => dayLabel.isEmpty ? label : '$dayLabel, $label';
}

/// One day of slots.
class DeliveryDay {
  const DeliveryDay(
      {required this.date, required this.label, required this.slots});

  final String date;
  final String label;
  final List<DeliverySlot> slots;

  static List<DeliveryDay> listFromJson(Object? json) {
    final days = json is Map ? json['days'] : null;
    if (days is! List) return const [];
    return [
      for (final d in days)
        if (d is Map)
          DeliveryDay(
            date: d['date']?.toString() ?? '',
            label: d['label']?.toString() ?? '',
            slots: [
              for (final s in d['slots'] as List? ?? const [])
                if (s is Map && (s['start']?.toString() ?? '').isNotEmpty)
                  DeliverySlot(
                    start: s['start'].toString(),
                    end: s['end']?.toString() ?? '',
                    label: s['label']?.toString() ?? '',
                    dayLabel: d['label']?.toString() ?? '',
                  ),
            ],
          ),
    ].where((d) => d.slots.isNotEmpty).toList(growable: false);
  }
}
