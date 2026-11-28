import '../../patients/models/patient.dart';
import 'prescription_file.dart';
import 'prescription_quote.dart';

/// A customer's prescription (docs/PRESCRIPTIONS.md):
/// pending_review → approved (reusable until [validUntil] / [usesLeft]) |
/// rejected (upload again) | expired.
class Prescription {
  const Prescription({
    required this.id,
    required this.status,
    required this.statusLabel,
    this.kind = 'attach',
    this.notes,
    this.patient,
    this.pharmacyId,
    this.pharmacyName,
    this.anyNearbyPharmacy = false,
    this.rejectionCode,
    this.rejectionReason,
    this.canReupload = false,
    this.validUntil,
    this.maxUses,
    this.uses = 0,
    this.usesLeft,
    this.isUsable = false,
    this.files = const [],
    this.quote,
    this.orders = const [],
    this.createdAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    final patientJson = json['patient'];
    final pharmacy = json['pharmacy'];
    final quote = json['quote'];

    return Prescription(
      id: json['id'] as int,
      status: json['status'] as String? ?? 'pending_review',
      statusLabel: json['status_label'] as String? ?? '',
      kind: json['kind'] as String? ?? 'attach',
      notes: json['notes'] as String?,
      patient: patientJson is Map
          ? Patient.fromJson(Map<String, dynamic>.from(patientJson))
          : null,
      pharmacyId: pharmacy is Map ? pharmacy['id'] as int? : null,
      pharmacyName: pharmacy is Map ? pharmacy['name'] as String? : null,
      anyNearbyPharmacy: json['any_nearby_pharmacy'] as bool? ?? false,
      rejectionCode: json['rejection_code'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      canReupload: json['can_reupload'] as bool? ?? false,
      validUntil:
          DateTime.tryParse(json['valid_until'] as String? ?? '')?.toLocal(),
      maxUses: json['max_uses'] as int?,
      uses: json['uses'] as int? ?? 0,
      usesLeft: json['uses_left'] as int?,
      isUsable: json['is_usable'] as bool? ?? false,
      files: (json['files'] as List? ?? const [])
          .whereType<Map>()
          .map((item) =>
              PrescriptionFile.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      quote: quote is Map
          ? PrescriptionQuote.fromJson(Map<String, dynamic>.from(quote))
          : null,
      orders: (json['orders'] as List? ?? const [])
          .whereType<Map>()
          .map((item) =>
              PrescriptionOrderRef.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
    );
  }

  final int id;
  final String status;
  final String statusLabel;

  /// `quote` (upload and get a quote) or `attach` (for checkout).
  final String kind;
  final String? notes;
  final Patient? patient;
  final int? pharmacyId;
  final String? pharmacyName;
  final bool anyNearbyPharmacy;
  final String? rejectionCode;
  final String? rejectionReason;
  final bool canReupload;
  final DateTime? validUntil;
  final int? maxUses;
  final int uses;
  final int? usesLeft;

  /// Can cover a new cart right now.
  final bool isUsable;
  final List<PrescriptionFile> files;
  final PrescriptionQuote? quote;
  final List<PrescriptionOrderRef> orders;
  final DateTime? createdAt;

  bool get isPendingReview => status == 'pending_review';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isExpired => status == 'expired';
  bool get isQuoteRequest => kind == 'quote';

  /// A quote is waiting for the customer to accept or decline.
  bool get hasOpenQuote => quote?.isOpen ?? false;
}

/// An order this prescription was used for.
class PrescriptionOrderRef {
  const PrescriptionOrderRef({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.total,
    required this.currency,
    this.rxStatus,
    this.storeName,
    this.placedAt,
  });

  factory PrescriptionOrderRef.fromJson(Map<String, dynamic> json) {
    return PrescriptionOrderRef(
      id: json['id'] as int,
      number: json['number'] as String? ?? '',
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      rxStatus: json['rx_status'] as String?,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? '',
      storeName: json['store_name'] as String?,
      placedAt:
          DateTime.tryParse(json['placed_at'] as String? ?? '')?.toLocal(),
    );
  }

  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final String? rxStatus;
  final double total;
  final String currency;
  final String? storeName;
  final DateTime? placedAt;
}

/// A pharmacy the customer can send a prescription to.
class PharmacyOption {
  const PharmacyOption({required this.id, required this.name, this.logoUrl});

  factory PharmacyOption.fromJson(Map<String, dynamic> json) => PharmacyOption(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        logoUrl: json['logo_url'] as String?,
      );

  final int id;
  final String name;
  final String? logoUrl;
}
