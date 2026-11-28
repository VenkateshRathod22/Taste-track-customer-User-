/// The fee and tax lines of a bill — the checkout quote or a placed order —
/// as the server sends them (`fees`, `taxes`; docs/TAX_FEES_REPORTS.md).
///
/// Labels arrive already in the app's language ("Busy area fee",
/// "VAT 15%"). Delivery and service fees keep their own rows on every bill;
/// this adds what newer backends charge on top: the busy-area (surge) and
/// small-order fees, and tax — added on top (exclusive) or included in the
/// prices (shown under the total).
class BillLines {
  const BillLines({this.fees = const [], this.taxes = const []});

  final List<BillFeeLine> fees;
  final List<BillTaxLine> taxes;

  static const empty = BillLines();

  /// Parses `fees` / `taxes` from a quote or an order's `totals`; an older
  /// backend without them gives an empty bill.
  factory BillLines.fromJson(Map<String, dynamic> json) {
    final fees = json['fees'];
    final taxes = json['taxes'];
    return BillLines(
      fees: fees is List
          ? fees
              .whereType<Map>()
              .map((f) => BillFeeLine.fromJson(Map<String, dynamic>.from(f)))
              .toList(growable: false)
          : const [],
      taxes: taxes is List
          ? taxes
              .whereType<Map>()
              .map((t) => BillTaxLine.fromJson(Map<String, dynamic>.from(t)))
              .toList(growable: false)
          : const [],
    );
  }

  /// Fees other than delivery and service, in the server's order.
  List<BillFeeLine> get extraFees => fees
      .where((f) =>
          f.key != BillFeeLine.delivery &&
          f.key != BillFeeLine.service &&
          f.amount > 0)
      .toList(growable: false);

  /// Tax added on top of the prices — rows before the total.
  List<BillTaxLine> get addedTaxes =>
      taxes.where((t) => !t.inclusive && t.amount > 0).toList(growable: false);

  /// Tax already inside the prices — "Includes VAT 15%" under the total.
  List<BillTaxLine> get includedTaxes =>
      taxes.where((t) => t.inclusive && t.amount > 0).toList(growable: false);
}

class BillFeeLine {
  const BillFeeLine({
    required this.key,
    required this.label,
    required this.amount,
    this.free = false,
  });

  static const delivery = 'delivery_fee';
  static const service = 'service_fee';
  static const surge = 'surge_fee';
  static const smallOrder = 'small_order_fee';

  final String key;
  final String label;
  final double amount;
  final bool free;

  factory BillFeeLine.fromJson(Map<String, dynamic> json) => BillFeeLine(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        amount: _amount(json['amount']),
        free: json['free'] == true,
      );
}

class BillTaxLine {
  const BillTaxLine({
    required this.label,
    required this.amount,
    required this.inclusive,
    this.kind,
  });

  final String label;
  final double amount;
  final bool inclusive;
  final String? kind;

  factory BillTaxLine.fromJson(Map<String, dynamic> json) => BillTaxLine(
        label: json['label']?.toString() ?? '',
        amount: _amount(json['amount']),
        inclusive: json['inclusive'] == true,
        kind: json['kind']?.toString(),
      );
}

double _amount(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
