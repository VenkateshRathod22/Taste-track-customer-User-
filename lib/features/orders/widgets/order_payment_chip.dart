import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/orders/models/order_models.dart';

/// Label + tone for an order's payment state ([CustomerOrder.paymentBadge]).
/// Null for [OrderPaymentBadge.none].
({String label, RapidBadgeVariant variant})? orderPaymentChipStyle(
    AppLocalizations l10n, CustomerOrder order) {
  return switch (order.paymentBadge) {
    OrderPaymentBadge.paid => (
        label: l10n.ordersPaid,
        variant: RapidBadgeVariant.success
      ),
    OrderPaymentBadge.refunded => (
        label: l10n.ordersBadgeRefunded,
        variant: RapidBadgeVariant.accent
      ),
    OrderPaymentBadge.partiallyRefunded => (
        label: l10n.ordersBadgePartiallyRefunded,
        variant: RapidBadgeVariant.accent
      ),
    OrderPaymentBadge.awaitingPayment => (
        label: l10n.ordersBadgeAwaitingPayment,
        variant: RapidBadgeVariant.warning
      ),
    OrderPaymentBadge.cashOnDelivery => (
        label: l10n.ordersBadgeCashOnDelivery,
        variant: RapidBadgeVariant.muted
      ),
    OrderPaymentBadge.unpaid => (
        label: l10n.ordersUnpaid,
        variant: RapidBadgeVariant.warning
      ),
    OrderPaymentBadge.none => null,
  };
}

/// Paid / Refunded / Partially refunded / Awaiting payment / Cash on
/// delivery / Unpaid — one rule for the list, receipt and tracking.
class OrderPaymentChip extends StatelessWidget {
  const OrderPaymentChip({super.key, required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final style = orderPaymentChipStyle(context.l10n, order);
    if (style == null) return const SizedBox.shrink();
    return RapidBadge(label: style.label, variant: style.variant);
  }
}
