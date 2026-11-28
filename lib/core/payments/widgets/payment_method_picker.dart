import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../i18n/l10n.dart';
import '../models/payment_models.dart';
import '../platform_pay.dart';

export '../platform_pay.dart' show PlatformPayKind;
import '../../money/money.dart';

/// A selected way to pay. Either a gateway, the wallet, or cash.
sealed class SelectedPaymentMethod {
  const SelectedPaymentMethod();
}

class GatewayPayment extends SelectedPaymentMethod {
  const GatewayPayment(this.option, {this.platformPay});
  final PaymentGatewayOption option;

  /// Apple Pay / Google Pay through [option] (Stripe) instead of a card.
  final PlatformPayKind? platformPay;
}

class WalletPayment extends SelectedPaymentMethod {
  const WalletPayment();
}

class CashPayment extends SelectedPaymentMethod {
  const CashPayment();
}

/// Renders whichever methods the server says are available.
///
/// Nothing is hardcoded: if the operator disables a gateway in the admin panel
/// it disappears here without an app release.
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({
    super.key,
    required this.gateways,
    required this.selected,
    required this.onSelected,
    this.walletBalance,
    this.orderTotal,
    this.showCash = true,
    this.walletCurrency,
    this.orderCurrency,
    this.walletCharge,
    this.crossCurrencyEnabled = true,
    this.platformPay,
  });

  /// The device wallet that can pay through the Stripe gateway here
  /// ([PlatformPay.availableFor]); null hides the option.
  final PlatformPayKind? platformPay;

  final List<PaymentGatewayOption> gateways;
  final SelectedPaymentMethod? selected;
  final ValueChanged<SelectedPaymentMethod> onSelected;
  final double? walletBalance;

  /// The order's total, in [orderCurrency].
  final double? orderTotal;
  final bool showCash;

  /// The wallet's own currency (payment methods `wallet.currency`); the
  /// active market's when unknown.
  final CurrencyFormat? walletCurrency;

  /// The currency the order is priced in (the store's). Gateways that can't
  /// charge it are hidden.
  final CurrencyFormat? orderCurrency;

  /// The server's preview of paying [orderTotal] from the wallet (a quote's
  /// `wallet` block) — the authority on sufficiency and conversion.
  final WalletCharge? walletCharge;
  final bool crossCurrencyEnabled;

  WalletOptionState? get _wallet => walletBalance == null
      ? null
      : WalletOptionState.evaluate(
          balance: walletBalance!,
          walletCurrency: walletCurrency ?? Money.marketFormat,
          orderTotal: orderTotal,
          orderCurrency: orderCurrency,
          charge: walletCharge,
          crossCurrencyEnabled: crossCurrencyEnabled,
        );

  String _walletSubtitle(BuildContext context, WalletOptionState wallet) {
    final l10n = context.l10n;
    if (wallet.unavailableReason != null ||
        (!wallet.enabled && !wallet.shortBalance && orderTotal != null)) {
      return wallet.unavailableReason ?? l10n.paymentWalletOtherCurrency;
    }
    final balance = wallet.shortBalance
        ? l10n.paymentWalletBalanceShort(wallet.balanceText)
        : l10n.paymentWalletBalance(wallet.balanceText);
    final charge = wallet.chargeText;
    return charge == null
        ? balance
        : '$balance · ${l10n.paymentWalletConverted(charge)}';
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _wallet;
    final code = orderCurrency?.code;
    final payable =
        gateways.where((g) => g.supports(code)).toList(growable: false);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Device wallet first: one tap, no card form.
        if (platformPay != null)
          for (final gateway
              in payable.where((g) => g.gateway == PaymentGateway.stripe))
            _Tile(
              mark: platformPay == PlatformPayKind.applePay
                  ? const RapidPayMark.applePay()
                  : const RapidPayMark.googlePay(),
              title: platformPay == PlatformPayKind.applePay
                  ? l10n.paymentApplePay
                  : l10n.paymentGooglePay,
              subtitle: gateway.isTestMode ? l10n.paymentTestMode : null,
              selected: selected is GatewayPayment &&
                  (selected as GatewayPayment).platformPay == platformPay,
              onTap: () =>
                  onSelected(GatewayPayment(gateway, platformPay: platformPay)),
            ),
        for (final gateway in payable)
          _Tile(
            mark: gateway.gateway == PaymentGateway.stripe &&
                    (gateway.imageUrl ?? '').isEmpty
                ? const RapidPayMark.card()
                : RapidPayMark.icon(_iconFor(gateway.gateway),
                    imageUrl: gateway.imageUrl),
            title: gateway.label,
            subtitle: [
              if (gateway.gateway == PaymentGateway.stripe) 'Visa · Mastercard',
              if (gateway.isTestMode) l10n.paymentTestMode,
            ].join(' · '),
            selected: selected is GatewayPayment &&
                (selected as GatewayPayment).platformPay == null &&
                (selected as GatewayPayment).option.gateway == gateway.gateway,
            onTap: () => onSelected(GatewayPayment(gateway)),
          ),
        if (showCash)
          _Tile(
            mark: const RapidPayMark.cash(),
            title: l10n.paymentCashOnDelivery,
            subtitle: l10n.paymentCashOnDeliverySubtitle,
            selected: selected is CashPayment,
            onTap: () => onSelected(const CashPayment()),
          ),
        if (wallet != null)
          _Tile(
            mark: const RapidPayMark.wallet(),
            title: l10n.paymentWallet,
            subtitle: _walletSubtitle(context, wallet),
            selected: selected is WalletPayment,
            enabled: wallet.enabled,
            onTap: () => onSelected(const WalletPayment()),
          ),
        if (payable.isEmpty && walletBalance == null && !showCash)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.paymentNoMethods,
              style: RapidTextStyles.caption,
            ),
          ),
      ],
    );
  }

  IconData _iconFor(PaymentGateway gateway) => switch (gateway) {
        PaymentGateway.stripe => PhosphorIconsRegular.creditCard,
        PaymentGateway.paypal => PhosphorIconsRegular.paypalLogo,
        PaymentGateway.razorpay => PhosphorIconsRegular.bank,
        PaymentGateway.myFatoorah => PhosphorIconsRegular.creditCard,
        PaymentGateway.flutterwave => PhosphorIconsRegular.waveSine,
        PaymentGateway.bkash => PhosphorIconsRegular.deviceMobile,
        PaymentGateway.mercadoPago => PhosphorIconsRegular.handshake,
        PaymentGateway.paytabs => PhosphorIconsRegular.creditCard,
        PaymentGateway.tabby => PhosphorIconsRegular.calendarDots,
        PaymentGateway.paymob => PhosphorIconsRegular.wallet,
        PaymentGateway.midtrans => PhosphorIconsRegular.qrCode,
        PaymentGateway.unknown => PhosphorIconsRegular.creditCard,
      };
}

/// One payment row: mark, name, detail and a radio (CHECKOUT_V2 scale).
class _Tile extends StatelessWidget {
  const _Tile({
    required this.mark,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.enabled = true,
  });

  final Widget mark;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = subtitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Semantics(
          button: true,
          selected: selected,
          enabled: enabled,
          child: Material(
            color: selected ? RapidColors.surface2 : RapidColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selected ? RapidColors.ink : RapidColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      mark,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: RapidTextStyles.bodyMedium
                                  .weight(FontWeight.w700)
                                  .copyWith(
                                    fontSize: 14,
                                    color: RapidColors.ink,
                                  ),
                            ),
                            if (detail != null && detail.isNotEmpty)
                              Text(detail,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: RapidTextStyles.caption
                                      .copyWith(fontSize: 11.5)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                selected ? RapidColors.ink : RapidColors.border,
                            width: selected ? 6 : 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
