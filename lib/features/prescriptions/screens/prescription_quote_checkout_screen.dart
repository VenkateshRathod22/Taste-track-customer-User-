import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../home/widgets/address_picker_sheet.dart';
import '../../home/widgets/module_back_bar.dart';
import '../controllers/prescription_quote_checkout_controller.dart';
import '../../../core/widgets/load_error.dart';
import '../../home/widgets/page_shimmers.dart';

const _pharmacyBlue = Color(0xFF2563EB);

/// Check out a pharmacy quote: delivery address, payment method and the
/// server-priced total, like any cart checkout.
class PrescriptionQuoteCheckoutScreen
    extends GetView<PrescriptionQuoteCheckoutController> {
  const PrescriptionQuoteCheckoutScreen(
      {super.key, required this.controllerTag});

  /// Per-page controller tag (see the route's binding in app_pages.dart).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  Future<void> _changeAddress() async {
    await AddressPickerSheet.show();
    await controller.refreshAddress();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(title: l10n.rxQuoteCheckoutTitle),
            Expanded(
              child: Obx(() {
                if (controller.isPreparing.value) {
                  return const DetailShimmer();
                }
                if (controller.loadError.value.isNotEmpty) {
                  return LoadErrorPage(onRetry: controller.prepare);
                }
                final rxQuote = controller.rxQuote!;
                final currency = CurrencyFormat.resolve(rxQuote.currency);
                String money(double value) =>
                    Money.format(value, currency: currency);
                final priced = controller.quote.value;

                return ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 24),
                  children: [
                    Text(l10n.checkoutDeliverTo,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 16)),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: RapidRadius.brMd,
                      onTap: _changeAddress,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: RapidRadius.brMd,
                          border: Border.all(color: RapidColors.border),
                        ),
                        child: Row(
                          children: [
                            const PhosphorIcon(PhosphorIconsRegular.mapPin,
                                size: 18, color: _pharmacyBlue),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                controller.address.value?.display ??
                                    l10n.checkoutNoAddress,
                                style:
                                    RapidTextStyles.body.copyWith(fontSize: 13),
                              ),
                            ),
                            Text(l10n.checkoutChange,
                                style: RapidTextStyles.captionBold
                                    .copyWith(color: _pharmacyBlue)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                        rxQuote.pharmacyName != null
                            ? l10n.rxQuoteFrom(rxQuote.pharmacyName!)
                            : l10n.checkoutYourOrder,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 16)),
                    const SizedBox(height: 8),
                    for (final item in rxQuote.orderableItems)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 8),
                        child: Row(
                          children: [
                            Text('${item.qty}×',
                                style: RapidTextStyles.captionBold
                                    .copyWith(color: RapidColors.ink)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(item.title,
                                    style: RapidTextStyles.body
                                        .copyWith(fontSize: 13.5))),
                            Text(money(item.lineTotal),
                                style: RapidTextStyles.body
                                    .copyWith(fontSize: 13.5)),
                          ],
                        ),
                      ),
                    if (rxQuote.unavailableItems.isNotEmpty)
                      Text(
                        l10n.rxQuoteUnavailableCount(
                            rxQuote.unavailableItems.length),
                        style: RapidTextStyles.caption
                            .copyWith(color: RapidColors.danger, fontSize: 12),
                      ),
                    const SizedBox(height: 20),
                    Text(l10n.payWith,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 16)),
                    const SizedBox(height: 10),
                    PaymentMethodPicker(
                      gateways: controller.gateways,
                      selected: controller.selectedMethod.value,
                      onSelected: controller.selectMethod,
                      walletBalance: controller.walletBalance.value,
                      walletCurrency: controller.walletCurrency.value,
                      crossCurrencyEnabled:
                          controller.walletCrossCurrency.value,
                      orderTotal: priced?.total,
                      orderCurrency: priced?.currency,
                      walletCharge: priced?.wallet,
                      platformPay: controller.platformPay.value,
                      showCash: controller.cashAvailable.value &&
                          priced?.cashOnDelivery != false,
                    ),
                    const SizedBox(height: 16),
                    if (controller.isQuoting.value && priced == null)
                      Text(l10n.checkoutCalculating,
                          style: RapidTextStyles.caption)
                    else if (priced == null)
                      Text(controller.quoteError.value,
                          style: RapidTextStyles.caption
                              .copyWith(color: RapidColors.danger))
                    else ...[
                      _TotalRow(l10n.commonSubtotal, money(priced.subtotal)),
                      _TotalRow(
                          l10n.checkoutDeliveryFee, money(priced.deliveryFee)),
                      if (priced.serviceFee > 0)
                        _TotalRow(
                            l10n.checkoutServiceFee, money(priced.serviceFee)),
                      for (final fee in priced.bill.extraFees)
                        _TotalRow(fee.label, money(fee.amount)),
                      if (priced.discount > 0)
                        _TotalRow(l10n.checkoutDiscount,
                            '−${money(priced.discount)}'),
                      for (final tax in priced.bill.addedTaxes)
                        _TotalRow(tax.label, money(tax.amount)),
                      const Divider(height: 18),
                      _TotalRow(l10n.commonTotal, money(priced.total),
                          bold: true),
                      for (final tax in priced.bill.includedTaxes)
                        _TotalRow(l10n.checkoutTaxIncluded(tax.label),
                            money(tax.amount)),
                    ],
                    if (controller.placeError.value.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(controller.placeError.value,
                          style: RapidTextStyles.caption
                              .copyWith(color: RapidColors.danger)),
                    ],
                  ],
                );
              }),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
                child: Obx(() {
                  final total = controller.quote.value?.total;
                  final currency = controller.rxQuote == null
                      ? null
                      : CurrencyFormat.resolve(controller.rxQuote!.currency);
                  return RapidButton(
                    label: total == null
                        ? l10n.checkoutPlaceOrder
                        : l10n.checkoutPlaceOrderTotal(
                            Money.format(total, currency: currency)),
                    loading: controller.isPlacing.value,
                    onPressed:
                        controller.canPlace ? controller.placeOrder : null,
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? RapidTextStyles.bodyMedium.copyWith(fontSize: 15)
        : RapidTextStyles.body.copyWith(fontSize: 13.5);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
