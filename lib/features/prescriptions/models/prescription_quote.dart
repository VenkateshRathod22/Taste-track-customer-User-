/// A pharmacy's catalog quote for an uploaded prescription
/// (docs/PRESCRIPTIONS.md). Accepting it is a normal checkout of its
/// orderable lines with `prescription_quote_id`.
class PrescriptionQuote {
  const PrescriptionQuote({
    required this.id,
    required this.status,
    required this.isOpen,
    required this.subtotal,
    required this.currency,
    required this.items,
    this.notes,
    this.validUntil,
    this.orderId,
    this.pharmacyId,
    this.pharmacyName,
    this.pharmacySlug,
  });

  factory PrescriptionQuote.fromJson(Map<String, dynamic> json) {
    final pharmacy = json['pharmacy'];
    return PrescriptionQuote(
      id: json['id'] as int,
      status: json['status'] as String? ?? 'sent',
      isOpen: json['is_open'] as bool? ?? false,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? '',
      notes: json['notes'] as String?,
      validUntil:
          DateTime.tryParse(json['valid_until'] as String? ?? '')?.toLocal(),
      orderId: json['order_id'] as int?,
      pharmacyId: pharmacy is Map ? pharmacy['id'] as int? : null,
      pharmacyName: pharmacy is Map ? pharmacy['name'] as String? : null,
      pharmacySlug: pharmacy is Map ? pharmacy['slug'] as String? : null,
      items: (json['items'] as List? ?? const [])
          .whereType<Map>()
          .map((item) =>
              PrescriptionQuoteItem.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }

  final int id;

  /// sent | accepted | declined | expired | superseded
  final String status;
  final bool isOpen;
  final double subtotal;
  final String currency;
  final String? notes;
  final DateTime? validUntil;
  final int? orderId;
  final int? pharmacyId;
  final String? pharmacyName;
  final String? pharmacySlug;
  final List<PrescriptionQuoteItem> items;

  /// Lines the customer can actually check out.
  List<PrescriptionQuoteItem> get orderableItems =>
      items.where((item) => item.orderable).toList(growable: false);

  List<PrescriptionQuoteItem> get unavailableItems =>
      items.where((item) => !item.orderable).toList(growable: false);
}

class PrescriptionQuoteItem {
  const PrescriptionQuoteItem({
    required this.id,
    required this.title,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
    required this.status,
    required this.orderable,
    this.productId,
    this.imageUrl,
    this.substituteFor,
    this.note,
  });

  factory PrescriptionQuoteItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionQuoteItem(
      id: json['id'] as int,
      productId: json['product_id'] as int?,
      title: json['title'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      qty: json['qty'] as int? ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'available',
      orderable: json['orderable'] as bool? ?? false,
      substituteFor: json['substitute_for'] as String?,
      note: json['note'] as String?,
    );
  }

  final int id;
  final int? productId;
  final String title;
  final String? imageUrl;
  final int qty;
  final double unitPrice;
  final double lineTotal;

  /// available | substitute | unavailable
  final String status;
  final bool orderable;
  final String? substituteFor;
  final String? note;

  bool get isSubstitute => status == 'substitute';
}
