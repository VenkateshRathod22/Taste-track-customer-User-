/// A home-collection lab booking (GET /api/lab-tests/bookings).
/// One test a booking or quote covers (`included_tests`) — on its own or
/// through a package.
class LabIncludedTest {
  const LabIncludedTest(
      {required this.id, required this.name, this.packageId, this.packageName});

  final int id;
  final String name;
  final int? packageId;
  final String? packageName;

  static List<LabIncludedTest> listFrom(Object? raw) => raw is List
      ? raw
          .whereType<Map>()
          .map((t) => LabIncludedTest(
                id: (t['id'] as num?)?.toInt() ?? 0,
                name: t['name']?.toString() ?? '',
                packageId: (t['package_id'] as num?)?.toInt(),
                packageName: t['package_name']?.toString(),
              ))
          .where((t) => t.name.isNotEmpty)
          .toList(growable: false)
      : const [];
}

class LabBooking {
  const LabBooking({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.total,
    required this.currency,
    this.labId,
    this.labName,
    this.labTimezone,
    this.tests = const [],
    this.includedTests = const [],
    this.slotStart,
    this.slotEnd,
    this.instructions,
    this.address,
    this.awaitingPayment = false,
    this.canCancel = false,
    this.canReschedule = false,
    this.cancellationReason,
    this.placedAt,
  });

  factory LabBooking.fromJson(Map<String, dynamic> json) {
    final lab = json['lab'];
    return LabBooking(
      id: json['id'] as int,
      number: json['number']?.toString() ?? '${json['id']}',
      status: json['status'] as String? ?? 'pending',
      statusLabel: json['status_label'] as String? ?? '',
      total: (json['total'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? '',
      labId: lab is Map ? lab['id'] as int? : null,
      labName: lab is Map ? lab['name'] as String? : null,
      labTimezone: lab is Map ? lab['timezone'] as String? : null,
      tests: (json['tests'] as List? ?? const [])
          .whereType<Map>()
          .map((t) => t['title']?.toString() ?? '')
          .where((t) => t.isNotEmpty)
          .toList(),
      includedTests: LabIncludedTest.listFrom(json['included_tests']),
      slotStart: DateTime.tryParse(json['slot_start'] as String? ?? ''),
      slotEnd: DateTime.tryParse(json['slot_end'] as String? ?? ''),
      instructions: json['instructions'] as String?,
      address: json['address'] as String?,
      awaitingPayment: json['awaiting_payment'] as bool? ?? false,
      canCancel: json['can_cancel'] as bool? ?? false,
      canReschedule: json['can_reschedule'] as bool? ?? false,
      cancellationReason: json['cancellation_reason'] as String?,
      placedAt: DateTime.tryParse(json['placed_at'] as String? ?? ''),
    );
  }

  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final double total;
  final String currency;
  final int? labId;
  final String? labName;
  final String? labTimezone;
  final List<String> tests;

  /// Every test covered, packages expanded (`included_tests`; [] from an
  /// older server).
  final List<LabIncludedTest> includedTests;
  final DateTime? slotStart;
  final DateTime? slotEnd;
  final String? instructions;
  final String? address;
  final bool awaitingPayment;
  final bool canCancel;
  final bool canReschedule;
  final String? cancellationReason;
  final DateTime? placedAt;

  bool get isFinished =>
      status == 'delivered' || status == 'cancelled' || status == 'rejected';
}

/// One collection slot offered by the lab. [localDate]/[localStart] are in
/// the lab's own timezone; [start]/[end] are exact instants (UTC).
class LabSlot {
  const LabSlot({
    required this.start,
    required this.end,
    required this.localDate,
    required this.localStart,
    required this.localEnd,
    required this.remaining,
    required this.available,
  });

  factory LabSlot.fromJson(Map<String, dynamic> json) => LabSlot(
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        localDate: json['local_date'] as String? ?? '',
        localStart: json['local_start'] as String? ?? '',
        localEnd: json['local_end'] as String? ?? '',
        remaining: json['remaining'] as int? ?? 0,
        available: json['available'] as bool? ?? false,
      );

  final DateTime start;
  final DateTime end;
  final String localDate;
  final String localStart;
  final String localEnd;
  final int remaining;
  final bool available;

  /// Whether this device would show a different clock time than the lab's
  /// (customer in another timezone) — the screen then names the lab's zone.
  bool get differsFromDeviceTime {
    final local = start.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm' != localStart;
  }
}

class LabAvailability {
  const LabAvailability({
    required this.timezone,
    required this.days,
    this.labId,
  });

  factory LabAvailability.fromJson(Map<String, dynamic> json) {
    final lab = json['lab'];
    return LabAvailability(
      labId: lab is Map ? lab['id'] as int? : null,
      timezone: json['timezone'] as String? ?? '',
      days: (json['days'] as List? ?? const [])
          .whereType<Map>()
          .map((day) => (
                date: day['date']?.toString() ?? '',
                slots: (day['slots'] as List? ?? const [])
                    .whereType<Map>()
                    .map((s) => LabSlot.fromJson(Map<String, dynamic>.from(s)))
                    .toList(),
              ))
          .toList(),
    );
  }

  final int? labId;
  final String timezone;
  final List<({String date, List<LabSlot> slots})> days;

  List<LabSlot> get slots => [for (final day in days) ...day.slots];
}
