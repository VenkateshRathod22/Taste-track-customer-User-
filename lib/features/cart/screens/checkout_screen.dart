import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/orders/delivery_instructions.dart';
import '../../../core/orders/delivery_slots.dart';
import '../../../core/orders/models/order_models.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/payments/models/wallet_charge.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../home/widgets/address_picker_sheet.dart';
import '../../prescriptions/widgets/checkout_rx_section.dart';
import '../browse_more.dart';
import '../controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';
import '../widgets/store_closed_notice.dart';
import '../../home/widgets/page_shimmers.dart';

/// Checkout (canvas "Checkout v2"): white sections on the grey canvas at the
/// compact scale — address, delivery time, rider instructions, receiver,
/// the order, how to pay, vouchers and the summary — with the tip panel and
/// the pay button docked at the bottom.
class CheckoutScreen extends GetView<CheckoutController> {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: 8);
    return Scaffold(
      backgroundColor: RapidColors.surface2,
      body: Column(
        children: [
          _Header(controller: controller),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                _Section(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
                  child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // docs/POS_PLAN.md §8: only when the store offers it.
                          if (controller.pickupAvailable ||
                              controller.pickup.value) ...[
                            _FulfillmentToggle(controller: controller),
                            const SizedBox(height: 12),
                          ],
                          if (controller.pickup.value)
                            _PickupBox(info: controller.quote.value?.pickup)
                          else
                            _AddressBox(
                                controller: controller,
                                onChange: _changeAddress),
                        ],
                      )),
                ),
                gap,
                Obx(() => _Section(
                      title: controller.pickup.value
                          ? l10n.checkoutPickupTimeTitle
                          : l10n.checkoutDeliveryTimeTitle,
                      child: _DeliveryTimeBox(controller: controller),
                    )),
                gap,
                // Doorstep notes and a receiver are for a rider.
                Obx(() => controller.pickup.value
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Section(
                            title: l10n.checkoutInstructionsTitle,
                            bleedEnd: true,
                            child: _InstructionRail(controller: controller),
                          ),
                          gap,
                          _Section(child: _Receiver(controller: controller)),
                          gap,
                        ],
                      )),
                Obx(() => _Section(
                      title: l10n.checkoutYourOrder,
                      titleBadge: controller.cart == null
                          ? null
                          : l10n.ordersItemCount(controller.cart!.itemCount),
                      action: _LinkButton(
                        label: l10n.checkoutAddMore,
                        // Close checkout first: coming back through the
                        // store's "View cart" then opens a fresh one instead
                        // of stacking a second on top of this controller.
                        onTap: () => closeAndBrowseMore(controller.cart),
                      ),
                      child: _OrderLines(controller: controller),
                    )),
                gap,
                _Section(
                  title: l10n.checkoutPayWith,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Obx(() {
                        if (controller.isPreparing.value) {
                          return const ListShimmer(
                            leadingSize: 32,
                            lines: 1,
                            cards: false,
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: 3,
                          );
                        }
                        return PaymentMethodPicker(
                          gateways: controller.gateways,
                          walletBalance: controller.walletBalance.value,
                          walletCurrency: controller.walletCurrency.value,
                          crossCurrencyEnabled:
                              controller.walletCrossCurrency.value,
                          orderTotal: controller.total,
                          orderCurrency: controller.quote.value?.currency,
                          walletCharge: controller.quote.value?.wallet,
                          platformPay: controller.platformPay.value,
                          showCash: controller.cashOffered,
                          selected: controller.selectedMethod.value,
                          onSelected: controller.selectMethod,
                        );
                      }),
                      Obx(() => controller.error.value.isEmpty
                          ? const SizedBox.shrink()
                          : Text(
                              controller.error.value,
                              style: RapidTextStyles.caption.copyWith(
                                  fontSize: 12, color: RapidColors.danger),
                            )),
                    ],
                  ),
                ),
                gap,
                _Section(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _VoucherRow(controller: controller),
                ),
                gap,
                _Summary(controller: controller),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _Dock(controller: controller),
    );
  }

  Future<void> _changeAddress() async {
    await AddressPickerSheet.show();
    // The picker may have opened the add-address flow on top of checkout;
    // this refreshes now and again once checkout is visible.
    await controller.refreshAddressWhenVisible();
  }
}

// ── layout pieces ───────────────────────────────────────────────────────────

/// White bar that owns the top inset: back, then "Checkout" and the store
/// centred.
class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: RapidColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 8),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: l10n.commonBack,
                child: InkWell(
                  onTap: AppNav.back,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: RapidColors.surface2,
                    ),
                    child: Center(
                      child: PhosphorIcon(context.backArrow,
                          size: 16, color: RapidColors.ink),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      l10n.checkoutTitle,
                      style: RapidTextStyles.bodyMedium
                          .weight(FontWeight.w800)
                          .copyWith(
                            fontSize: 16,
                            color: RapidColors.ink,
                          ),
                    ),
                    Obx(() {
                      final name = controller.shopName;
                      if (name.isEmpty) return const SizedBox.shrink();
                      return Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(width: 36),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white, full-width block with an optional 16 px title row.
class _Section extends StatelessWidget {
  const _Section({
    required this.child,
    this.title,
    this.titleBadge,
    this.action,
    this.bleedEnd = false,
    this.padding,
  });

  final Widget child;
  final String? title;
  final String? titleBadge;
  final Widget? action;

  /// Rails run to the screen edge on the end side.
  final bool bleedEnd;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    return Container(
      color: RapidColors.surface,
      padding: padding ??
          EdgeInsetsDirectional.fromSTEB(16, 16, bleedEnd ? 0 : 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading != null) ...[
            Padding(
              padding: EdgeInsetsDirectional.only(end: bleedEnd ? 16 : 0),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              heading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RapidTextStyles.bodyMedium
                                  .weight(FontWeight.w800)
                                  .copyWith(
                                    fontSize: 16,
                                    letterSpacing: -0.2,
                                    color: RapidColors.ink,
                                  ),
                            ),
                          ),
                        ),
                        if (titleBadge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: RapidColors.surface2,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              titleBadge!,
                              style: RapidTextStyles.captionBold
                                  .copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (action != null) action!,
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Underlined text action ("Change", "Add more").
class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: RapidColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(44, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: RapidTextStyles.captionBold.copyWith(
          fontSize: 13,
          color: RapidColors.ink,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

/// The 20 px radio used in the bordered boxes.
class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? RapidColors.ink : RapidColors.border,
          width: selected ? 6 : 1.5,
        ),
      ),
    );
  }
}

BoxDecoration _boxDecoration() => BoxDecoration(
      color: RapidColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: RapidColors.border),
    );

// ── address ────────────────────────────────────────────────────────────────

/// Where the order goes: a bordered box with the pin, the label and the
/// address, "Change", and the far-away warning when it applies.
class _AddressBox extends StatelessWidget {
  const _AddressBox({required this.controller, required this.onChange});

  final CheckoutController controller;
  final Future<void> Function() onChange;

  IconData _icon(String? label) => switch (label?.trim().toLowerCase()) {
        'home' => PhosphorIconsFill.house,
        'work' => PhosphorIconsFill.briefcase,
        _ => PhosphorIconsFill.mapPin,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      if (controller.addressError.value.isNotEmpty) {
        return LoadErrorInline(
          title: l10n.checkoutAddressLoadError,
          onRetry: controller.refreshAddress,
        );
      }
      final saved = controller.address.value;
      final label = saved?.label;
      final hasLabel = label != null && label.isNotEmpty;
      final missing = saved == null && !controller.isPreparing.value;
      return InkWell(
        onTap: onChange,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
          decoration: _boxDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PhosphorIcon(_icon(label),
                      size: 20, color: RapidColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasLabel
                              ? addressLabelDisplay(l10n, label)
                              : controller.deliveryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w700)
                              .copyWith(
                                fontSize: 14,
                                color: RapidColors.ink,
                              ),
                        ),
                        if (missing)
                          Text(
                            l10n.checkoutNoAddress,
                            style: RapidTextStyles.caption.copyWith(
                                fontSize: 12.5, color: RapidColors.danger),
                          )
                        else if (hasLabel)
                          Text(
                            controller.deliveryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.caption
                                .copyWith(fontSize: 12.5),
                          ),
                      ],
                    ),
                  ),
                  _LinkButton(label: l10n.checkoutChange, onTap: onChange),
                ],
              ),
              if (controller.farFromAddress.value)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _FarFromAddressChip(
                    label: l10n.checkoutFarFromAddress,
                    dismissLabel: l10n.commonClose,
                    onDismiss: controller.dismissFarFromAddress,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

/// Delivery or collect at the store: two halves of one pill.
class _FulfillmentToggle extends StatelessWidget {
  const _FulfillmentToggle({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget half(String label, IconData icon, bool pickup) {
      final selected = controller.pickup.value == pickup;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: GestureDetector(
            onTap: () => controller.setPickup(pickup),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: selected ? RapidColors.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 6,
                            offset: Offset(0, 1))
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PhosphorIcon(icon,
                      size: 16,
                      color: selected ? RapidColors.ink : RapidColors.inkMuted),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: RapidTextStyles.bodyMedium
                        .weight(FontWeight.w700)
                        .copyWith(
                          fontSize: 13.5,
                          color:
                              selected ? RapidColors.ink : RapidColors.inkMuted,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          half(l10n.checkoutDelivery, PhosphorIconsRegular.moped, false),
          half(l10n.checkoutPickup, PhosphorIconsRegular.storefront, true),
        ],
      ),
    );
  }
}

/// Where to collect: the store, its address, any instructions, and directions.
class _PickupBox extends StatelessWidget {
  const _PickupBox({required this.info});

  final PickupInfo? info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pickup = info;
    final canNavigate = pickup?.lat != null && pickup?.lng != null;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
      decoration: _boxDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(PhosphorIconsFill.storefront,
              size: 20, color: RapidColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.checkoutPickupFrom,
                  style: RapidTextStyles.bodyMedium
                      .weight(FontWeight.w700)
                      .copyWith(fontSize: 14, color: RapidColors.ink),
                ),
                if (pickup?.address?.isNotEmpty ?? false)
                  Text(pickup!.address!,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12.5)),
                if (pickup?.instructions?.isNotEmpty ?? false)
                  Text(pickup!.instructions!,
                      style: RapidTextStyles.caption
                          .copyWith(fontSize: 12.5, color: RapidColors.ink)),
                const SizedBox(height: 2),
                Text(l10n.checkoutPickupNoFee,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (canNavigate)
            _LinkButton(
              label: l10n.checkoutPickupDirections,
              onTap: () => launchUrl(
                Uri.parse(
                    'https://www.google.com/maps/dir/?api=1&destination=${pickup!.lat},${pickup.lng}'),
                mode: LaunchMode.externalApplication,
              ),
            ),
        ],
      ),
    );
  }
}

// ── delivery time ──────────────────────────────────────────────────────────

/// "Now · About 25 min" and, when the store takes scheduled orders,
/// "Schedule" — radio rows in one bordered box.
class _DeliveryTimeBox extends StatelessWidget {
  const _DeliveryTimeBox({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final slot = controller.scheduledSlot.value;
      final closed = controller.mustSchedule;
      final eta = controller.quote.value?.etaMinutes;
      final canSchedule = controller.slotDays.isNotEmpty;
      return Container(
        decoration: _boxDecoration(),
        child: Column(
          children: [
            _TimeRow(
              icon: PhosphorIconsRegular.clock,
              title: l10n.checkoutDeliverNow,
              subtitle: closed
                  ? l10n.checkoutDeliverNowClosed
                  : (eta != null
                      ? l10n.checkoutDeliverNowEta(eta)
                      : l10n.checkoutSingleStoreNote),
              selected: slot == null && !closed,
              enabled: !closed,
              onTap: controller.chooseAsap,
            ),
            if (canSchedule) ...[
              Divider(
                  height: 1,
                  indent: 12,
                  endIndent: 12,
                  color: RapidColors.surface2),
              _TimeRow(
                icon: PhosphorIconsRegular.calendarCheck,
                title: l10n.checkoutSchedule,
                subtitle: slot?.fullLabel ?? l10n.checkoutSchedulePick,
                selected: slot != null,
                onTap: () async {
                  final picked = await showModalBottomSheet<DeliverySlot>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    backgroundColor: RapidColors.surface,
                    builder: (_) => _SlotSheet(
                      days: controller.slotDays.toList(),
                      selected: slot,
                    ),
                  );
                  if (picked != null) controller.chooseSlot(picked);
                },
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                PhosphorIcon(icon,
                    size: 20,
                    color: selected ? RapidColors.ink : RapidColors.inkMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              RapidTextStyles.caption.copyWith(fontSize: 12.5),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _Radio(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── instructions ───────────────────────────────────────────────────────────

/// Doorstep preferences as small tiles in a row, then "Add a note" (the
/// rider note opens in a sheet). Sent with the order as
/// `delivery_instructions`.
class _InstructionRail extends StatelessWidget {
  const _InstructionRail({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    return SizedBox(
      height: 66 * scale,
      child: Obx(() {
        final selected = controller.instructions.toSet();
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(end: 16),
          children: [
            for (final code in DeliveryInstructionCode.values)
              _InstructionTile(
                icon: code.icon,
                label: code.label(l10n),
                selected: selected.contains(code),
                onTap: () => controller.toggleInstruction(code),
              ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller.deliveryNotes,
              builder: (context, note, _) => _InstructionTile(
                icon: PhosphorIconsRegular.notePencil,
                label: note.text.trim().isEmpty
                    ? l10n.checkoutAddNote
                    : l10n.checkoutNoteAdded,
                selected: note.text.trim().isNotEmpty,
                onTap: () => _editNote(context),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _editNote(BuildContext context) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: RapidColors.surface,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.viewInsetsOf(sheet).bottom),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.checkoutRiderNoteTitle,
                style: RapidTextStyles.bodyMedium
                    .weight(FontWeight.w800)
                    .copyWith(fontSize: 16),
              ),
              const SizedBox(height: 12),
              _RiderNoteField(controller: controller.deliveryNotes),
              const SizedBox(height: 12),
              RapidButton(
                label: l10n.commonDone,
                onPressed: () => Navigator.of(sheet).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionTile extends StatelessWidget {
  const _InstructionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        checked: selected,
        label: label,
        child: ExcludeSemantics(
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
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 100,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          PhosphorIcon(icon, size: 18, color: RapidColors.ink),
                          const Spacer(),
                          if (selected)
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: RapidColors.ink,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: PhosphorIcon(PhosphorIconsBold.check,
                                    size: 9, color: RapidColors.surface),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.captionBold
                            .weight(FontWeight.w600)
                            .copyWith(
                              fontSize: 12,
                              height: 1.2,
                              color: selected
                                  ? RapidColors.ink
                                  : RapidColors.ink.withValues(alpha: 0.8),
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

// ── receiver ───────────────────────────────────────────────────────────────

/// Who receives the order: one row with the customer's name and phone, or
/// someone else's (the rider calls them).
class _Receiver extends StatelessWidget {
  const _Receiver({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = Get.find<AuthRepository>().user;
    return Obx(() {
      if (!controller.forSomeoneElse.value) {
        final name = (user?.name.isNotEmpty ?? false)
            ? user!.name
            : l10n.profileYourAccount;
        final phone = user?.phone ?? '';
        return Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: PhosphorIcon(PhosphorIconsFill.phone,
                    size: 17, color: RapidColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.checkoutReceiver,
                      style: RapidTextStyles.caption.copyWith(fontSize: 11.5)),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: name),
                      if (phone.isNotEmpty)
                        TextSpan(
                          text: ' · $phone',
                          style: RapidTextStyles.caption
                              .weight(FontWeight.w500)
                              .copyWith(fontSize: 13),
                        ),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium
                        .weight(FontWeight.w700)
                        .copyWith(
                          fontSize: 14,
                          color: RapidColors.ink,
                        ),
                  ),
                ],
              ),
            ),
            _LinkButton(
              label: l10n.checkoutChange,
              onTap: () => controller.forSomeoneElse.value = true,
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.checkoutReceiverTitle,
            style: RapidTextStyles.bodyMedium
                .weight(FontWeight.w800)
                .copyWith(fontSize: 16),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller.receiverName,
            textCapitalization: TextCapitalization.words,
            maxLength: 120,
            decoration: InputDecoration(
              labelText: l10n.checkoutReceiverName,
              counterText: '',
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller.receiverPhone,
            keyboardType: TextInputType.phone,
            maxLength: 32,
            decoration: InputDecoration(
              labelText: l10n.checkoutReceiverPhone,
              counterText: '',
              isDense: true,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _LinkButton(
              label: l10n.checkoutUseMyDetails,
              onTap: () {
                controller.forSomeoneElse.value = false;
                controller.receiverName.clear();
                controller.receiverPhone.clear();
              },
            ),
          ),
        ],
      );
    });
  }
}

// ── order ──────────────────────────────────────────────────────────────────

class _OrderLines extends StatelessWidget {
  const _OrderLines({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.cart?.items ?? const <CartItem>[];
      if (items.isEmpty) {
        return Text(
          context.l10n.checkoutBasketEmpty,
          style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
        );
      }
      final currency = controller.quote.value?.currency;
      return Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 20, color: RapidColors.surface2),
            _OrderLine(item: items[i], currency: currency),
          ],
        ],
      );
    });
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine({required this.item, this.currency});

  final CartItem item;

  /// The store's currency (from the quote); the market's until it arrives.
  final CurrencyFormat? currency;

  @override
  Widget build(BuildContext context) {
    // Grocery variants and food options land in different fields; whichever
    // this line has is what describes it.
    final detail = item.variantLabel ?? (item.unit.isEmpty ? null : item.unit);
    final subtitle = [
      if (detail != null && detail.isNotEmpty) detail,
      if (item.notes != null && item.notes!.isNotEmpty) item.notes!,
      '×${item.qty}',
    ].join(' · ');
    final url = item.imageUrl;
    final placeholder = PhosphorIcon(PhosphorIconsRegular.image,
        size: 16, color: RapidColors.border);
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: url == null || url.isEmpty
              ? Center(child: placeholder)
              : Image.network(url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(child: placeholder)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    RapidTextStyles.bodyMedium.weight(FontWeight.w600).copyWith(
                          fontSize: 13.5,
                          color: RapidColors.ink,
                        ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RapidTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          Money.format(item.total, currency: currency),
          style: RapidTextStyles.price.weight(FontWeight.w700).copyWith(
                fontSize: 13.5,
                color: RapidColors.ink,
              ),
        ),
      ],
    );
  }
}

// ── vouchers ───────────────────────────────────────────────────────────────

/// One compact row: "Add a voucher", "SAVE15 applied · You save Rs 54", or
/// the server's refusal. Opens [_VoucherSheet]. The server validates codes
/// as part of the quote; a refusal comes back as
/// [CheckoutController.promoError].
class _VoucherRow extends StatelessWidget {
  const _VoucherRow({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final applied = controller.promoCode;
      final quote = controller.quote.value;
      final error = controller.promoError.value;
      final upsell = quote?.upsell;
      final saving = controller.discount;

      final String title;
      final String subtitle;
      Color subtitleColor = RapidColors.inkMuted;
      if (error.isNotEmpty) {
        title = l10n.checkoutAddVoucher;
        subtitle = error;
        subtitleColor = RapidColors.danger;
      } else if (applied != null) {
        title = l10n.checkoutPromoApplied(applied);
        subtitle = quote != null && saving > 0
            ? l10n.checkoutYouSaveAmount(quote.money(saving))
            : (controller.promoSuccessMessage ?? '');
        subtitleColor = RapidMerchColors.savings;
      } else if (upsell != null && !controller.upsellDismissed.value) {
        title = l10n.checkoutAddVoucher;
        subtitle = upsell.label;
        subtitleColor = RapidMerchColors.savings;
      } else {
        title = l10n.checkoutAddVoucher;
        subtitle = l10n.checkoutVoucherHint;
      }

      return Semantics(
        button: true,
        label: '$title. $subtitle',
        child: ExcludeSemantics(
          child: InkWell(
            onTap: () => _VoucherSheet.show(context, controller),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: applied != null && error.isEmpty
                          ? RapidColors.successSoft
                          : RapidColors.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        applied != null && error.isEmpty
                            ? PhosphorIconsFill.sealCheck
                            : PhosphorIconsFill.ticket,
                        size: 19,
                        color: applied != null && error.isEmpty
                            ? RapidColors.success
                            : RapidColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w700)
                              .copyWith(fontSize: 14, color: RapidColors.ink),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.caption
                                .copyWith(fontSize: 12.5, color: subtitleColor),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (controller.isQuoting.value && applied != null)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    PhosphorIcon(context.forwardCaret,
                        size: 16, color: RapidColors.inkMuted),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Vouchers in a sheet: type a code, see the applied one (remove it) and
/// the server's better offer (apply it).
class _VoucherSheet extends StatefulWidget {
  const _VoucherSheet({required this.controller});

  final CheckoutController controller;

  static Future<void> show(BuildContext context, CheckoutController c) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: RapidColors.surface,
        builder: (_) => _VoucherSheet(controller: c),
      );

  @override
  State<_VoucherSheet> createState() => _VoucherSheetState();
}

class _VoucherSheetState extends State<_VoucherSheet> {
  final _text = TextEditingController();

  CheckoutController get _c => widget.controller;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _apply(String code) {
    final value = code.trim();
    if (value.isEmpty) return;
    FocusScope.of(context).unfocus();
    _c.applyPromo(value);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final seal = Center(
      child: PhosphorIcon(PhosphorIconsFill.sealPercent,
          size: 24, color: RapidColors.primary),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final applied = _c.promoCode;
          final quote = _c.quote.value;
          final upsell = quote?.upsell;
          final showUpsell = upsell != null &&
              upsell.code.toUpperCase() != applied?.toUpperCase();
          final error = _c.promoError.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.checkoutVouchers,
                style: RapidTextStyles.bodyMedium
                    .weight(FontWeight.w800)
                    .copyWith(fontSize: 16, color: RapidColors.ink),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 64,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _apply,
                      decoration: InputDecoration(
                        hintText: l10n.checkoutPromoHint,
                        counterText: '',
                        isDense: true,
                        prefixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(
                              start: 12, end: 8),
                          child: PhosphorIcon(PhosphorIconsRegular.ticket,
                              size: 18, color: RapidColors.inkMuted),
                        ),
                        prefixIconConstraints:
                            const BoxConstraints(minWidth: 0, minHeight: 0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  RapidButton(
                    label: l10n.commonApply,
                    expand: false,
                    onPressed: () => _apply(_text.text),
                  ),
                ],
              ),
              if (error.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(error,
                    style: RapidTextStyles.caption
                        .copyWith(fontSize: 12, color: RapidColors.danger)),
              ],
              if (applied != null) ...[
                const SizedBox(height: 16),
                RapidVoucherTicket(
                  code: applied,
                  title: _c.promoSuccessMessage ??
                      l10n.checkoutPromoApplied(applied),
                  leading: seal,
                  facts: [
                    if (quote != null && _c.discount > 0)
                      RapidTicketFact(
                          l10n.checkoutYouSaveLabel, quote.money(_c.discount)),
                  ],
                  tag: RapidTicketTag(l10n.checkoutVoucherApplied,
                      background: RapidColors.success,
                      foreground: RapidColors.onPrimary),
                  highlight: RapidColors.success,
                  trailing: _TicketIconButton(
                    icon: PhosphorIconsBold.x,
                    label: l10n.commonRemove,
                    onTap: _c.removePromo,
                  ),
                ),
              ],
              if (showUpsell) ...[
                const SizedBox(height: 12),
                RapidVoucherTicket(
                  code: upsell.code,
                  // The label already says what it saves ("Save Rs 60 on
                  // this order with CODE"), so it gets both lines.
                  title: upsell.label,
                  leading: seal,
                  tag: RapidTicketTag(l10n.checkoutBestOffer,
                      background: RapidColors.accentSoft,
                      foreground: RapidColors.accentStrong),
                  trailing: TextButton(
                    onPressed: () => _apply(upsell.code),
                    style: TextButton.styleFrom(
                      foregroundColor: RapidColors.primary,
                      minimumSize: const Size(44, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.checkoutUpsellApply,
                      style: RapidTextStyles.captionBold
                          .weight(FontWeight.w800)
                          .copyWith(fontSize: 13, color: RapidColors.primary),
                    ),
                  ),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _TicketIconButton extends StatelessWidget {
  const _TicketIconButton(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child:
                    PhosphorIcon(icon, size: 13, color: RapidColors.inkMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── summary ────────────────────────────────────────────────────────────────

/// The server's numbers: fee lines, discounts, taxes; then a wave into the
/// green "Total savings" strip and the order total.
class _Summary extends StatelessWidget {
  const _Summary({required this.controller});

  final CheckoutController controller;

  /// Discounts on this quote (promotions, coupons) — what the customer
  /// saves. The server's total (sale prices + discounts); older servers
  /// without it: the discounts alone.
  static double savings(OrderQuote quote) {
    if (quote.savingsTotal > 0) return quote.savingsTotal;
    return quote.discountLines.isNotEmpty
        ? quote.discountLines.fold<double>(0, (sum, line) => sum + line.amount)
        : quote.discount;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final quote = controller.quote.value;
      if (quote == null) {
        return _Section(
          title: l10n.checkoutSummaryTitle,
          child: _pending(context),
        );
      }

      final promo = controller.appliedPromoLabel;
      final saved = savings(quote);
      const gap = SizedBox(height: 6);

      return AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: controller.isQuoting.value ? 0.5 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section(
              title: l10n.checkoutSummaryTitle,
              child: Column(
                children: [
                  _Row(
                    l10n.commonSubtotal,
                    quote.money(quote.subtotal),
                    // Sale items: the price before, struck through.
                    was: quote.originalSubtotal == null
                        ? null
                        : quote.money(quote.originalSubtotal!),
                  ),
                  gap,
                  _Row(
                    l10n.checkoutDeliveryFee,
                    quote.deliveryFee == 0
                        ? l10n.commonFree
                        : quote.money(quote.deliveryFee),
                    highlight: quote.deliveryFee == 0,
                  ),
                  if (quote.serviceFee > 0) ...[
                    gap,
                    _Row(
                        l10n.checkoutServiceFee, quote.money(quote.serviceFee)),
                  ],
                  // Busy-area and small-order fees (docs/TAX_FEES_REPORTS.md).
                  for (final fee in quote.bill.extraFees) ...[
                    gap,
                    _Row(fee.label, quote.money(fee.amount)),
                  ],
                  if (quote.tip > 0) ...[
                    gap,
                    _Row(l10n.checkoutRiderTip, quote.money(quote.tip)),
                  ],
                  if (quote.discountLines.isNotEmpty)
                    for (final line in quote.discountLines) ...[
                      gap,
                      _Row(
                        line.label.isEmpty ? l10n.checkoutDiscount : line.label,
                        quote.money(-line.amount),
                        highlight: true,
                      ),
                    ]
                  else if (quote.discount > 0) ...[
                    gap,
                    _Row(
                      promo == null
                          ? l10n.checkoutDiscount
                          : l10n.checkoutPromoDiscount(promo),
                      quote.money(-quote.discount),
                      highlight: true,
                    ),
                  ],
                  // Tax added on top of the prices.
                  for (final tax in quote.bill.addedTaxes) ...[
                    gap,
                    _Row(tax.label, quote.money(tax.amount)),
                  ],
                  // Tax already inside the prices.
                  for (final tax in quote.bill.includedTaxes) ...[
                    gap,
                    _Row(l10n.checkoutTaxIncluded(tax.label),
                        quote.money(tax.amount),
                        muted: true),
                  ],
                  // Wallet in another currency: what will actually leave it.
                  if (controller.selectedMethod.value is WalletPayment &&
                      quote.wallet != null &&
                      quote.wallet!.available &&
                      quote.wallet!.amountText != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        walletPaidLine(
                            l10n,
                            quote.wallet!.amountText!,
                            quote.money(quote.total),
                            quote.wallet!.crossCurrency
                                ? quote.wallet!.rateLabel
                                : null),
                        style: RapidTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (saved > 0)
              _SavingsStrip(
                  label: l10n.checkoutTotalSavings,
                  amount: quote.money(-saved)),
            Container(
              color: RapidColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.checkoutOrderTotal,
                      style: RapidTextStyles.bodyMedium
                          .weight(FontWeight.w800)
                          .copyWith(
                            fontSize: 16,
                            color: RapidColors.ink,
                          ),
                    ),
                  ),
                  Text(
                    quote.money(quote.total),
                    style:
                        RapidTextStyles.price.weight(FontWeight.w800).copyWith(
                              fontSize: 18,
                              color: RapidColors.ink,
                            ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _pending(BuildContext context) {
    final l10n = context.l10n;
    final store = controller.store.value;
    if (controller.storeUnavailable && store != null) {
      // Closed / paused store: say so plainly (and when it opens) rather
      // than the raw refusal. Place order stays disabled until a quote
      // succeeds.
      return StoreClosedNotice(
        status: store,
        storeName: controller.shopName,
        onCheckAgain: controller.recheckStore,
      );
    }
    if (controller.quoteError.value.isNotEmpty) {
      return _InlineError(
        message: controller.quoteError.value,
        onRetry: controller.retryQuote,
      );
    }
    return Row(
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 10),
        Text(l10n.checkoutCalculating,
            style: RapidTextStyles.caption.copyWith(fontSize: 12.5)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value,
      {this.highlight = false, this.was, this.muted = false});

  final String label;
  final String value;

  /// Free delivery and discounts read in savings green.
  final bool highlight;

  /// Included-tax lines: small and grey.
  final bool muted;

  /// The amount before (sale prices), shown struck through before [value].
  final String? was;

  @override
  Widget build(BuildContext context) {
    final green = RapidMerchColors.savings;
    final size = muted ? 12.0 : 13.5;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: RapidTextStyles.body.copyWith(
              fontSize: size,
              color: highlight
                  ? green
                  : (muted ? RapidColors.inkMuted : RapidColors.ink)
                      .withValues(alpha: muted ? 1 : 0.85),
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (was != null) ...[
          Text(
            was!,
            style: RapidTextStyles.caption.copyWith(
              fontSize: 12.5,
              decoration: TextDecoration.lineThrough,
              decorationColor: RapidColors.inkMuted,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          value,
          style: RapidTextStyles.bodyMedium
              .weight(muted ? FontWeight.w500 : FontWeight.w700)
              .copyWith(
                fontSize: size,
                color: highlight
                    ? green
                    : (muted ? RapidColors.inkMuted : RapidColors.ink),
              ),
        ),
      ],
    );
  }
}

/// White section edge waving into the green "Total savings" strip.
class _SavingsStrip extends StatelessWidget {
  const _SavingsStrip({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final green = RapidMerchColors.savings;
    final soft = RapidMerchColors.savingsSoft;
    final style = RapidTextStyles.bodyMedium
        .weight(FontWeight.w800)
        .copyWith(fontSize: 14, color: green);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomPaint(
          size: const Size(double.infinity, 12),
          painter: _WavePainter(top: RapidColors.surface, bottom: soft),
        ),
        Container(
          color: soft,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Row(
            children: [
              Expanded(child: Text(label, style: style)),
              Text(amount, style: style),
            ],
          ),
        ),
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.top, required this.bottom});

  final Color top;
  final Color bottom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bottom);
    const wave = 65.0;
    final mid = size.height / 2;
    final path = Path()..moveTo(0, 0);
    path.lineTo(0, mid);
    var x = 0.0;
    var up = false;
    while (x < size.width) {
      final next = x + wave;
      path.quadraticBezierTo(x + wave / 2, up ? 0 : size.height, next, mid);
      x = next;
      up = !up;
    }
    path
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = top);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.top != top || oldDelegate.bottom != bottom;
}

// ── dock ───────────────────────────────────────────────────────────────────

/// Docked at the bottom: the prescription step when needed, the tip panel
/// ("Make your rider's day") and the pay button — Apple / Google Pay's
/// black button when that's the method, else "Place order · total".
class _Dock extends StatelessWidget {
  const _Dock({required this.controller});

  final CheckoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final quote = controller.quote.value;
      final total = controller.total;
      final method = controller.selectedMethod.value;
      final platform = method is GatewayPayment ? method.platformPay : null;
      final itemCount = controller.cart?.itemCount ?? 0;
      return DecoratedBox(
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (controller.hasRxItems && !controller.isPreparing.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CheckoutRxSection(selection: controller.rx),
                  ),
                if (!controller.tipPanelHidden.value &&
                    !controller.pickup.value) ...[
                  _TipPanel(controller: controller),
                  const SizedBox(height: 12),
                ],
                if (platform != null)
                  RapidApplePayButton(
                    googlePay: platform == PlatformPayKind.googlePay,
                    semanticLabel: platform == PlatformPayKind.googlePay
                        ? l10n.checkoutPayWithGooglePay
                        : l10n.checkoutPayWithApplePay,
                    loading: controller.loading.value,
                    onPressed:
                        controller.canPlace ? controller.placeOrder : null,
                  )
                else
                  RapidButton(
                    label: total == null || quote == null
                        ? l10n.checkoutPlaceOrder
                        : l10n.checkoutPlaceOrderTotal(quote.money(total)),
                    variant: RapidButtonVariant.primary,
                    loading: controller.loading.value,
                    onPressed:
                        controller.canPlace ? controller.placeOrder : null,
                  ),
                if (platform != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.ordersItemCount(itemCount),
                            style:
                                RapidTextStyles.caption.copyWith(fontSize: 13)),
                      ),
                      Text(
                        total == null || quote == null
                            ? '—'
                            : quote.money(total),
                        style: RapidTextStyles.price
                            .weight(FontWeight.w800)
                            .copyWith(
                              fontSize: 13.5,
                              color: RapidColors.ink,
                            ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// "Make your rider's day": the preset tips and Custom. Tapping the chosen
/// chip again removes the tip; × hides the panel (the tip stays).
class _TipPanel extends StatelessWidget {
  const _TipPanel({required this.controller});

  final CheckoutController controller;

  static const _icons = [
    PhosphorIconsFill.coffee,
    PhosphorIconsFill.hamburger,
    PhosphorIconsFill.pizza,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tip = controller.tip;
    const presets = CartController.tipOptions;
    final isCustom = tip > 0 && !presets.contains(tip);
    final currency = controller.quote.value?.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: RapidColors.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(PhosphorIconsFill.moped,
                    size: 19, color: RapidColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.checkoutTipDockTitle,
                    style: RapidTextStyles.bodyMedium
                        .weight(FontWeight.w800)
                        .copyWith(
                          fontSize: 15,
                          color: RapidColors.ink,
                        ),
                  ),
                  Text(l10n.checkoutTipDockBody,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: l10n.checkoutHideTips,
              child: InkWell(
                onTap: () => controller.tipPanelHidden.value = true,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: RapidColors.border),
                      ),
                      child: Center(
                        child: PhosphorIcon(PhosphorIconsBold.x,
                            size: 12, color: RapidColors.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < presets.length; i++) ...[
              Expanded(
                child: _TipChip(
                  icon: _icons[i % _icons.length],
                  label:
                      Money.format(presets[i], decimals: 0, currency: currency),
                  selected: tip == presets[i],
                  onTap: () =>
                      controller.setTip(tip == presets[i] ? 0 : presets[i]),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: _TipChip(
                label: isCustom
                    ? Money.format(tip, currency: currency)
                    : l10n.checkoutTipCustom,
                selected: isCustom,
                onTap: () => _promptCustomTip(context, tip),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _promptCustomTip(BuildContext context, double current) async {
    final result = await showDialog<double>(
      context: context,
      builder: (_) => _CustomTipDialog(initial: current),
    );
    if (result != null) controller.setTip(result);
  }
}

class _TipChip extends StatelessWidget {
  const _TipChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? RapidColors.accentStrong : RapidColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: selected ? RapidColors.accentSoft : RapidColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? RapidColors.primary : RapidColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 44,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          PhosphorIcon(icon!,
                              size: 14,
                              color: selected
                                  ? RapidColors.primary
                                  : RapidColors.inkMuted),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          label,
                          maxLines: 1,
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w800)
                              .copyWith(
                                fontSize: 14,
                                color: fg,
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
      ),
    );
  }
}

// ── kept from the previous checkout ────────────────────────────────────────

/// Day chips above the day's slots; returns the picked slot.
class _SlotSheet extends StatefulWidget {
  const _SlotSheet({required this.days, this.selected});

  final List<DeliveryDay> days;
  final DeliverySlot? selected;

  @override
  State<_SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<_SlotSheet> {
  late int _day = () {
    final i = widget.days.indexWhere(
        (d) => d.slots.any((s) => s.start == widget.selected?.start));
    return i < 0 ? 0 : i;
  }();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = widget.days[_day];
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(l10n.checkoutScheduleTitle,
                  style: RapidTextStyles.cardTitle),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: widget.days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ChoiceChip(
                  label: Text(widget.days[i].label),
                  selected: i == _day,
                  onSelected: (_) => setState(() => _day = i),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: RadioGroup<String>(
                groupValue: widget.selected?.start,
                onChanged: (start) => Navigator.of(context)
                    .pop(day.slots.firstWhere((s) => s.start == start)),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                  children: [
                    for (final slot in day.slots)
                      RadioListTile<String>(
                        value: slot.start,
                        title: Text(slot.label, style: RapidTextStyles.body),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Note for the rider": gate code, landmark, where to leave it.
class _RiderNoteField extends StatelessWidget {
  const _RiderNoteField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: TextField(
        controller: controller,
        minLines: 1,
        maxLines: 3,
        maxLength: CheckoutController.maxDeliveryNotes,
        textCapitalization: TextCapitalization.sentences,
        style: RapidTextStyles.body.copyWith(fontSize: 14),
        decoration: InputDecoration(
          hintText: context.l10n.checkoutRiderNoteHint,
          counterText: '',
          isDense: true,
          prefixIcon: PhosphorIcon(PhosphorIconsRegular.notePencil,
              size: 18, color: RapidColors.inkMuted),
          filled: true,
          fillColor: RapidColors.surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: RapidColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: RapidColors.border),
          ),
        ),
      ),
    );
  }
}

/// Custom tip entry. Owns (and disposes) its text controller, caps the
/// amount at what the backend accepts, and puts the currency symbol on the
/// side the market writes it.
class _CustomTipDialog extends StatefulWidget {
  const _CustomTipDialog({required this.initial});

  final double initial;

  @override
  State<_CustomTipDialog> createState() => _CustomTipDialogState();
}

class _CustomTipDialogState extends State<_CustomTipDialog> {
  late final TextEditingController _text;
  String? _error;

  @override
  void initState() {
    super.initState();
    final decimals = Get.find<AppConfigController>().market.decimals;
    _text = TextEditingController(
      text: widget.initial > 0 ? widget.initial.toStringAsFixed(decimals) : '',
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final raw = _text.text.trim().replaceAll(',', '.');
    final value = raw.isEmpty ? 0.0 : double.tryParse(raw);
    if (value == null || value < 0) {
      setState(() => _error = l10n.checkoutCustomTipInvalid);
      return;
    }
    if (value > CartController.maxTip) {
      setState(() => _error =
          l10n.checkoutCustomTipMax(Money.format(CartController.maxTip)));
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final market = Get.find<AppConfigController>().market;
    return AlertDialog(
      title: Text(l10n.checkoutCustomTipTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType:
            TextInputType.numberWithOptions(decimal: market.decimals > 0),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          LengthLimitingTextInputFormatter(8),
        ],
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          prefixText: market.symbolSuffix ? null : '${Money.symbol} ',
          suffixText: market.symbolSuffix ? ' ${Money.symbol}' : null,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(l10n.checkoutCustomTipSet),
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(PhosphorIconsFill.warningCircle,
            size: 18, color: RapidColors.danger),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: RapidTextStyles.caption
                .copyWith(fontSize: 12.5, color: RapidColors.danger),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onRetry,
          child: Text(context.l10n.commonRetry),
        ),
      ],
    );
  }
}

/// "You seem far from this address" — a warning, never a block.
class _FarFromAddressChip extends StatelessWidget {
  const _FarFromAddressChip({
    required this.label,
    required this.dismissLabel,
    required this.onDismiss,
  });

  final String label;
  final String dismissLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: RapidMerchColors.offerSoft,
        borderRadius: BorderRadius.circular(999),
        border:
            Border.all(color: RapidMerchColors.offer.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(PhosphorIconsFill.mapPinLine,
              size: 15, color: RapidMerchColors.offer),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: RapidTextStyles.captionBold
                  .copyWith(fontSize: 12.5, color: RapidMerchColors.offer),
            ),
          ),
          IconButton(
            tooltip: dismissLabel,
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: PhosphorIcon(PhosphorIconsBold.x,
                size: 14, color: RapidMerchColors.offer),
          ),
        ],
      ),
    );
  }
}
