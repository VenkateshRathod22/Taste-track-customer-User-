import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';

class PromotionDetail {
  const PromotionDetail({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.discountType,
    required this.discountValue,
    this.flashPrice,
    this.voucherCode,
    required this.productIds,
    required this.categorySlugs,
    this.startsAt,
    this.endsAt,
  });

  /// Item-level promotion types whose discount shows on product prices.
  static const _itemTypes = {'flash_sale', 'product_discount', 'campaign_sale'};

  final int id;
  final String name;
  final String? description;
  final String type;
  final String discountType;
  final double discountValue;
  final double? flashPrice;
  final String? voucherCode;
  final List<int> productIds;
  final List<String> categorySlugs;

  /// The live window; null = open-ended.
  final DateTime? startsAt;
  final DateTime? endsAt;

  bool hasStarted(DateTime now) => startsAt == null || !now.isBefore(startsAt!);

  bool hasEnded(DateTime now) => endsAt != null && !now.isBefore(endsAt!);

  /// Whether cards should show the offer price: an item-level discount that
  /// applies by itself (no code to type) and is live.
  bool showsOfferPrice(DateTime now) =>
      _itemTypes.contains(type) &&
      (voucherCode == null || voucherCode!.trim().isEmpty) &&
      hasStarted(now) &&
      !hasEnded(now);

  /// What [price] costs under this offer; null when it doesn't change it.
  double? offerPrice(double price) {
    final double result;
    if (flashPrice != null) {
      result = flashPrice!;
    } else {
      switch (discountType) {
        case 'percent':
          result = price * (1 - (discountValue.clamp(0, 100) / 100));
        case 'fixed':
          result = price - discountValue;
        case 'fixed_price':
          result = discountValue;
        default:
          return null;
      }
    }
    final rounded = double.parse((result < 0 ? 0 : result).toStringAsFixed(2));
    return rounded < price ? rounded : null;
  }

  String discountLabel(AppLocalizations l10n) {
    if (flashPrice != null) {
      return l10n.promoFromPrice(Money.format(flashPrice!));
    }

    return switch (discountType) {
      'percent' => l10n.promoPercentOff(
          discountValue.toStringAsFixed(discountValue % 1 == 0 ? 0 : 1)),
      'fixed' => l10n.promoAmountOff(Money.format(discountValue)),
      'fixed_price' => l10n.promoSpecialPrice,
      _ => l10n.promoSpecialOffer,
    };
  }

  factory PromotionDetail.fromJson(Map<String, dynamic> json) {
    return PromotionDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      type: json['type'] as String? ?? '',
      discountType: json['discount_type'] as String? ?? '',
      discountValue: (json['discount_value'] as num?)?.toDouble() ?? 0,
      flashPrice: (json['flash_price'] as num?)?.toDouble(),
      voucherCode: json['voucher_code'] as String?,
      productIds: (json['product_ids'] as List<dynamic>? ?? const [])
          .whereType<num>()
          .map((id) => id.toInt())
          .toList(growable: false),
      categorySlugs: (json['category_slugs'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      startsAt:
          DateTime.tryParse(json['starts_at'] as String? ?? '')?.toLocal(),
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? '')?.toLocal(),
    );
  }
}
