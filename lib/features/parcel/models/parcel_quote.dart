import '../../../core/money/money.dart';

/// A courier request as the API returns it (`ParcelRequestResource`) — the
/// created request, the history list, and the live tracking screen.
class ParcelQuote {
  const ParcelQuote({
    required this.id,
    required this.distanceKm,
    required this.fare,
    required this.status,
    this.number,
    this.dropoffLine,
    this.pickupLine,
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.receiverName,
    this.receiverPhone,
    this.vehicle,
    this.contents,
    this.currency,
    this.fareLabel,
    this.paymentMethod,
    this.paymentStatus,
    this.awaitingPayment = false,
    this.riderStatus,
    this.canCancel = false,
    this.riderName,
    this.riderPhone,
    this.riderLat,
    this.riderLng,
    this.riderLocatedAt,
    this.riderVehicleLabel,
    this.riderPlate,
    this.createdAt,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.cancelledAt,
    this.returnedAt,
    this.deliveryFailureLabel,
    this.cancellationReason,
    this.refundedAmount,
  });

  final int id;
  final double distanceKm;
  final double fare;

  /// `pending_payment`, `searching`, `assigned`, `picked_up`, `delivered`,
  /// `returned` or `cancelled`.
  final String status;
  final String? number;
  final String? dropoffLine;
  final String? pickupLine;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? receiverName;
  final String? receiverPhone;
  final String? vehicle;
  final String? contents;

  /// ISO code the fare was frozen in (the pickup market's); null from an
  /// older server — the market currency applies.
  final String? currency;

  /// The server's formatted fare (`fare_label`).
  final String? fareLabel;

  /// `cash_sender`, `cash_receiver`, `wallet` or `card`.
  final String? paymentMethod;
  final String? paymentStatus;

  /// Card booking not paid yet: nothing is dispatched until it is.
  final bool awaitingPayment;

  /// The courier's step: heading_to_pickup, at_pickup, on_the_way, at_dropoff, returning…
  final String? riderStatus;
  final bool canCancel;
  final String? riderName;
  final String? riderPhone;

  /// Courier's last known position (only while they carry it, when fresh).
  final double? riderLat;
  final double? riderLng;
  final DateTime? riderLocatedAt;
  final String? riderVehicleLabel;
  final String? riderPlate;
  final DateTime? createdAt;
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final DateTime? returnedAt;

  /// Why the delivery failed, in the user's language.
  final String? deliveryFailureLabel;
  final String? cancellationReason;
  final double? refundedAmount;

  bool get isTerminal =>
      status == 'delivered' || status == 'cancelled' || status == 'returned';

  /// The fare in its own currency.
  String get formattedFare =>
      fareLabel ??
      Money.format(fare,
          currency: currency == null ? null : CurrencyFormat.resolve(currency));

  String money(num amount) => Money.format(amount,
      currency: currency == null ? null : CurrencyFormat.resolve(currency));

  /// What the tracking screen shows (steps, map, actions).
  ParcelTracking get tracking => ParcelTracking(this);

  factory ParcelQuote.fromJson(Map<String, dynamic> json) {
    final pickup = json['pickup'] is Map ? json['pickup'] as Map : const {};
    final dropoff = json['dropoff'] is Map ? json['dropoff'] as Map : const {};
    final rider = json['rider'] is Map ? json['rider'] as Map : null;
    double? n(Object? v) =>
        v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
    String? s(Object? v) {
      final text = v?.toString().trim();
      return text == null || text.isEmpty ? null : text;
    }

    DateTime? at(Object? v) => DateTime.tryParse(v as String? ?? '')?.toLocal();
    return ParcelQuote(
      id: (json['id'] as num?)?.toInt() ?? 0,
      number: s(json['number']),
      distanceKm: n(json['distance_km']) ?? 0,
      fare: n(json['fare']) ?? 0,
      status: json['status'] as String? ?? 'searching',
      pickupLine: s(pickup['line1']),
      pickupLat: n(pickup['lat']),
      pickupLng: n(pickup['lng']),
      dropoffLine: s(dropoff['line1']),
      dropoffLat: n(dropoff['lat']),
      dropoffLng: n(dropoff['lng']),
      receiverName: s(dropoff['name']),
      receiverPhone: s(dropoff['phone']),
      vehicle: s(json['vehicle']),
      contents: s(json['contents']),
      currency: s(json['currency']),
      fareLabel: s(json['fare_label']),
      paymentMethod: s(json['payment_method']),
      paymentStatus: s(json['payment_status']),
      awaitingPayment: json['awaiting_payment'] as bool? ?? false,
      riderStatus: s(json['rider_status']),
      canCancel: json['can_cancel'] as bool? ?? false,
      riderName: rider == null ? null : s(rider['name']),
      riderPhone: rider == null ? null : s(rider['phone']),
      riderLat: rider == null ? null : n(rider['lat']),
      riderLng: rider == null ? null : n(rider['lng']),
      riderLocatedAt: rider == null ? null : at(rider['located_at']),
      riderVehicleLabel: rider == null ? null : s(rider['vehicle_label']),
      riderPlate: rider == null ? null : s(rider['plate']),
      createdAt: at(json['created_at']),
      assignedAt: at(json['assigned_at']),
      pickedUpAt: at(json['picked_up_at']),
      deliveredAt: at(json['delivered_at']),
      cancelledAt: at(json['cancelled_at']),
      returnedAt: at(json['returned_at']),
      deliveryFailureLabel: s(json['delivery_failure_reason_label']),
      cancellationReason: s(json['cancellation_reason']),
      refundedAmount: n(json['refunded_amount']),
    );
  }
}

/// The steps of a parcel trip as the customer sees them.
enum ParcelStep { requested, assigned, pickedUp, delivered }

/// Tracking-screen state derived from a [ParcelQuote]: which step is
/// current, whether the courier can be shown / called, and which actions
/// apply. Pure logic, unit-tested.
class ParcelTracking {
  const ParcelTracking(this.parcel);

  final ParcelQuote parcel;

  /// The step reached so far (requested until a courier takes it).
  ParcelStep get step => switch (parcel.status) {
        'assigned' => ParcelStep.assigned,
        'picked_up' => ParcelStep.pickedUp,
        'delivered' => ParcelStep.delivered,
        // A return still went through pickup.
        'returned' => ParcelStep.pickedUp,
        'cancelled' => parcel.pickedUpAt != null
            ? ParcelStep.pickedUp
            : parcel.assignedAt != null
                ? ParcelStep.assigned
                : ParcelStep.requested,
        _ => ParcelStep.requested,
      };

  bool reached(ParcelStep s) => s.index <= step.index;

  /// A courier is carrying (or heading to) the parcel right now.
  bool get isActive =>
      parcel.status == 'assigned' || parcel.status == 'picked_up';

  /// Still moving: keep polling.
  bool get shouldPoll => !parcel.isTerminal;

  bool get canCallCourier =>
      isActive && (parcel.riderPhone ?? '').trim().isNotEmpty;

  bool get showCourierOnMap =>
      isActive && parcel.riderLat != null && parcel.riderLng != null;

  bool get canCancel => parcel.canCancel && !parcel.isTerminal;

  bool get needsPayment =>
      parcel.awaitingPayment && parcel.status == 'pending_payment';

  /// The courier couldn't deliver and is bringing it back.
  bool get isReturning =>
      parcel.status == 'picked_up' && parcel.riderStatus == 'returning';

  bool get courierAtDoor =>
      parcel.status == 'picked_up' && parcel.riderStatus == 'at_dropoff';
}
