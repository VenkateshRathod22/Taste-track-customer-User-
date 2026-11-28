import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../controllers/wallet_controller.dart';
import '../../../core/money/money.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';

/// Top up, its own page: the amount is the big number (type it, or pick a
/// preset), then the payment method, then a dock with the balance it leads
/// to and the Add button.
class TopUpScreen extends GetView<WalletController> {
  const TopUpScreen({super.key});

  Future<void> _topUp(BuildContext context) async {
    final amount = controller.topUpAmount.value;
    // Still processing at the provider, the controller waits on it ("check
    // again") rather than show a failure that invites a second top-up, and
    // reloads the balance once it settles.
    final result = await controller.topUp();

    if (!context.mounted) return;

    if (result.isUnsettled) {
      RapidToast.info(context.l10n.payProcessingBody);
      AppNav.back();
      return;
    }

    if (result.succeeded) {
      RapidToast.success(
          context.l10n.walletTopUpAdded(controller.money(amount)));
      AppNav.back();
      return;
    }

    // A cancelled payment isn't an error worth shouting about.
    if (result.cancelled) return;

    RapidToast.error(result.message ?? context.l10n.paymentNotCompleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface2,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: RapidColors.surface,
            child: SafeArea(
              bottom: false,
              child: Obx(() => ModuleBackBar(
                    title: l10n.walletTopUpTitle,
                    subtitle: controller.isLoading.value
                        ? null
                        : l10n.walletBalanceShort(
                            controller.money(controller.balance.value)),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  )),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const DetailShimmer(sections: 1);
              }
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  _AmountSection(controller: controller),
                  const SizedBox(height: 8),
                  _PayWithSection(controller: controller),
                  const SizedBox(height: 16),
                ],
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: _Dock(onAdd: () => _topUp(context)),
    );
  }
}

class _AmountSection extends StatelessWidget {
  const _AmountSection({required this.controller});

  final WalletController controller;

  // Its own Obx: values read here are outside the page's Obx.
  @override
  Widget build(BuildContext context) => Obx(() => _build(context));

  Widget _build(BuildContext context) {
    final l10n = context.l10n;
    final currency = controller.currency.value ?? Money.marketFormat;
    final symbol = Text(
      currency.symbol,
      style: RapidTextStyles.display
          .weight(FontWeight.w800)
          .copyWith(fontSize: 26, color: RapidColors.inkMuted),
    );
    final error = controller.customAmountError.value;
    final limits = controller.limits.value;

    return Container(
      color: RapidColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          Text(
            l10n.walletAmountLabel.toUpperCase(),
            style: RapidTextStyles.caption
                .weight(FontWeight.w700)
                .copyWith(fontSize: 12, letterSpacing: 0.3),
          ),
          const SizedBox(height: 8),
          // The number is the input: tap to type your own amount.
          IntrinsicWidth(
            child: Container(
              padding: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: error.isEmpty
                        ? RapidColors.primary
                        : RapidColors.danger,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (!currency.symbolSuffix) ...[
                    symbol,
                    const SizedBox(width: 4),
                  ],
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 40),
                    child: IntrinsicWidth(
                      child: TextField(
                        controller: controller.customAmountController,
                        onChanged: controller.setCustomAmount,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        textAlign: TextAlign.center,
                        cursorColor: RapidColors.primary,
                        style: RapidTextStyles.display
                            .weight(FontWeight.w800)
                            .copyWith(
                                fontSize: 44, height: 1.1, letterSpacing: -1.2),
                        // The app's input theme draws a filled box; this one is bare.
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: '0',
                          hintStyle: RapidTextStyles.display
                              .weight(FontWeight.w800)
                              .copyWith(
                                  fontSize: 44, color: RapidColors.border),
                        ),
                      ),
                    ),
                  ),
                  if (currency.symbolSuffix) ...[
                    const SizedBox(width: 4),
                    symbol,
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.isNotEmpty
                ? error
                : l10n.walletTopUpRange(
                    controller.money(limits.min,
                        decimals: limits.min % 1 == 0 ? 0 : null),
                    controller.money(limits.max, decimals: 0)),
            textAlign: TextAlign.center,
            style: RapidTextStyles.caption.copyWith(
                fontSize: 12,
                color: error.isNotEmpty ? RapidColors.danger : null),
          ),
          if (limits.presets.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                for (final (i, amount) in limits.presets.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _PresetChip(
                      label: controller.money(amount,
                          decimals: amount % 1 == 0 ? 0 : null),
                      selected: controller.topUpAmount.value == amount,
                      onTap: () => controller.setAmount(amount),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 38,
          decoration: BoxDecoration(
            color: selected ? RapidColors.ink : RapidColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? RapidColors.ink : RapidColors.border),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 13.5,
                    color: selected ? RapidColors.surface : RapidColors.ink,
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

class _PayWithSection extends StatelessWidget {
  const _PayWithSection({required this.controller});

  final WalletController controller;

  // Its own Obx: values read here are outside the page's Obx.
  @override
  Widget build(BuildContext context) => Obx(() => _build(context));

  Widget _build(BuildContext context) {
    final l10n = context.l10n;
    final failure = controller.error.value.isNotEmpty
        ? controller.error.value
        : controller.methodsError.value;

    final Widget body;
    if (failure.isNotEmpty) {
      body = LoadErrorInline(
        onRetry: controller.error.value.isNotEmpty
            ? controller.load
            : controller.loadMethods,
      );
    } else if (controller.gateways.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(l10n.paymentNoMethods, style: RapidTextStyles.caption),
      );
    } else {
      // Same rows and real marks as checkout.
      body = PaymentMethodPicker(
        gateways: controller.gateways,
        showCash: false,
        selected: controller.selectedGateway.value == null
            ? null
            : GatewayPayment(controller.selectedGateway.value!),
        onSelected: (method) {
          if (method is GatewayPayment) controller.selectGateway(method.option);
        },
      );
    }

    return Container(
      color: RapidColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.walletPayWith,
              style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}

/// The balance this top-up leads to, and Add.
class _Dock extends GetView<WalletController> {
  const _Dock({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(top: BorderSide(color: RapidColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Obx(() {
            final amount = controller.topUpAmount.value;
            final ready = !controller.isLoading.value && amount > 0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ready)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(l10n.walletNewBalance,
                              style: RapidTextStyles.caption
                                  .weight(FontWeight.w600)
                                  .copyWith(fontSize: 12.5)),
                        ),
                        Text(
                          controller.money(controller.balance.value + amount),
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w800)
                              .copyWith(fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                RapidButton(
                  label: amount <= 0
                      ? l10n.walletAddFunds
                      : l10n.walletAddAmount(controller.money(amount)),
                  loading: controller.isPaying.value,
                  onPressed: controller.canTopUp ? onAdd : null,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
