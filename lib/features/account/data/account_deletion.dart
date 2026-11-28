/// GET /api/account/delete-request — what deleting the account does and
/// whether it can happen now (docs/ACCOUNT_DELETION.md).
class AccountDeletionSummary {
  const AccountDeletionSummary({
    required this.pending,
    this.scheduledFor,
    this.canDelete = true,
    this.blockers = const [],
    this.wallet,
    this.graceDays = 14,
    this.deletes = const [],
    this.keeps = const [],
  });

  /// A request is waiting out its grace period.
  final bool pending;
  final DateTime? scheduledFor;
  final bool canDelete;
  final List<DeletionBlocker> blockers;

  /// Positive wallet money that is given up; null when there is none.
  final ForfeitedWallet? wallet;
  final int graceDays;

  /// Server-written, already localised sentences.
  final List<String> deletes;
  final List<String> keeps;

  factory AccountDeletionSummary.fromJson(Map<String, dynamic> json) {
    final request = json['request'];
    final wallet = json['wallet'];
    return AccountDeletionSummary(
      pending: json['status'] == 'pending',
      scheduledFor: request is Map
          ? DateTime.tryParse(request['scheduled_for']?.toString() ?? '')
          : null,
      canDelete: json['can_delete'] as bool? ?? true,
      blockers: _list(json['blockers'])
          .whereType<Map>()
          .map((b) => DeletionBlocker.fromJson(Map<String, dynamic>.from(b)))
          .toList(growable: false),
      wallet: wallet is Map
          ? ForfeitedWallet.fromJson(Map<String, dynamic>.from(wallet))
          : null,
      graceDays: (json['grace_days'] as num?)?.toInt() ?? 14,
      deletes: _list(json['deletes']).map((e) => e.toString()).toList(),
      keeps: _list(json['keeps']).map((e) => e.toString()).toList(),
    );
  }

  static List<Object?> _list(Object? value) => value is List ? value : const [];
}

class DeletionBlocker {
  const DeletionBlocker({required this.code, required this.message});

  /// `active_orders`, `seller_open_orders`, `rider_cash_held`…
  final String code;
  final String message;

  factory DeletionBlocker.fromJson(Map<String, dynamic> json) =>
      DeletionBlocker(
        code: json['code']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
      );
}

class ForfeitedWallet {
  const ForfeitedWallet({required this.formatted, this.currency});

  /// Formatted by the server in the wallet's own currency.
  final String formatted;
  final String? currency;

  factory ForfeitedWallet.fromJson(Map<String, dynamic> json) =>
      ForfeitedWallet(
        formatted: json['formatted']?.toString() ?? '',
        currency: json['currency']?.toString(),
      );
}
