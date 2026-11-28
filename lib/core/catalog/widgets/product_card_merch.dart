import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../features/search/data/search_products.dart';
import '../../i18n/l10n.dart';

/// The signal line a catalog product card carries, if any: the server's
/// (low stock → category rank → price drop → free delivery, ProductMerch),
/// else the local low-stock line for payloads without one.
RapidProductSignal? productCardSignal(BuildContext context, SearchProduct p) {
  final label = p.signalLabel;
  if (label != null && label.isNotEmpty) {
    final (IconData icon, RapidMerchTone tone) = switch (p.signalKind) {
      'low_stock' => (PhosphorIconsFill.fire, RapidMerchTone.priceDrop),
      'rank' => (PhosphorIconsFill.trophy, RapidMerchTone.rank),
      'price_drop' => (PhosphorIconsFill.trendDown, RapidMerchTone.priceDrop),
      'free_delivery' => (PhosphorIconsFill.moped, RapidMerchTone.savings),
      _ => (PhosphorIconsFill.info, RapidMerchTone.neutral),
    };
    return RapidProductSignal(label: label, icon: icon, tone: tone);
  }
  final qty = p.stockQty;
  if (!p.inStock || qty == null || qty <= 0 || qty > kRapidLowStockAt) {
    return null;
  }
  return RapidProductSignal(
    label: context.l10n.cardOnlyLeft(qty),
    icon: PhosphorIconsFill.fire,
  );
}
