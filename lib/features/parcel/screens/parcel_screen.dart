import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/payments/models/wallet_charge.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../../orders/widgets/order_gateway_picker.dart';
import '../../../core/theme/module_palette.dart';
import '../../home/widgets/module_back_bar.dart';
import '../controllers/parcel_controller.dart';
import '../models/parcel_vehicle.dart';
import '../widgets/parcel_address_sheet.dart';
import '../widgets/parcel_package_details_sheet.dart';
import '../widgets/parcel_route_map.dart';
import 'parcel_history_screen.dart';
import 'parcel_requested_screen.dart';

class ParcelScreen extends GetView<ParcelController> {
  const ParcelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      // Not a SliverAppBar, so the status-bar icon colour is set by hand.
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Column(
          children: [
            // The tint band owns the top inset so it runs behind the status
            // bar, matching the sliver headers on the other modules.
            Container(
              color: ModulePalette.parcel.header,
              padding: const EdgeInsets.only(bottom: 12),
              child: SafeArea(
                bottom: false,
                child: ModuleBackBar(
                  title: l10n.homeModuleParcel,
                  subtitle: l10n.parcelSubtitle,
                  onColor: true,
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLastRequest(context),
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                              child: ParcelRouteMap(),
                            ),
                            _buildRouteCard(context),
                            _railHead(l10n.parcelChooseVehicle),
                            _buildVehicleOptions(),
                            _railHead(l10n.parcelPackageDetails),
                            _buildContentsRow(context),
                            const SizedBox(height: 10),
                            _buildReceiverRow(context),
                            _railHead(l10n.parcelPayment),
                            _buildPaymentOptions(context),
                            Obx(() {
                              if (controller.pickup.value == null ||
                                  controller.dropoff.value == null) {
                                return const SizedBox.shrink();
                              }
                              return _buildQuote(context);
                            }),
                            Obx(() {
                              final error = controller.errorMessage.value;
                              if (error.isEmpty) return const SizedBox.shrink();
                              return Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                child: Text(
                                  error,
                                  style: RapidTextStyles.caption
                                      .copyWith(color: RapidColors.danger),
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    _buildCta(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shortcut to "My parcels" (history + live tracking), shown once the
  /// customer has sent one.
  Widget _buildLastRequest(BuildContext context) {
    return Obx(() {
      final id = controller.lastRequestId.value;
      if (id == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Get.to(() => const ParcelHistoryScreen()),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: RapidRadius.brLg,
            ),
            child: Row(
              children: [
                PhosphorIcon(PhosphorIconsRegular.package,
                    size: 20, color: RapidColors.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.parcelMyParcels,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                PhosphorIcon(context.forwardCaret,
                    size: 16, color: RapidColors.inkMuted),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _railHead(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Text(title, style: RapidTextStyles.sectionTitle),
    );
  }

  Widget _buildRouteCard(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: RapidColors.border),
          borderRadius: RapidRadius.brXl,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Obx(() {
                final place = controller.pickup.value;
                final locating = controller.isLocatingPickup.value;
                return _RouteStop(
                  dotColor: RapidColors.success,
                  label: l10n.parcelPickupFrom,
                  value: place?.formattedAddress ??
                      (locating
                          ? l10n.parcelLocatingPickup
                          : l10n.parcelAddPickup),
                  placeholder: place == null,
                  trailingIcon: place == null
                      ? PhosphorIconsBold.plus
                      : PhosphorIconsRegular.pencilSimple,
                  onTap: () async {
                    final picked = await ParcelAddressSheet.show(
                      title: l10n.parcelPickupFromTitle,
                    );
                    if (picked != null) controller.setPickup(picked);
                  },
                );
              }),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 34),
              child: Divider(height: 1, color: RapidColors.border),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Obx(() {
                final place = controller.dropoff.value;
                return _RouteStop(
                  dotColor: RapidColors.primary,
                  label: l10n.parcelDropOffAt,
                  value: place?.formattedAddress ?? l10n.parcelAddDestination,
                  placeholder: place == null,
                  trailingIcon: place == null
                      ? PhosphorIconsBold.plus
                      : PhosphorIconsRegular.pencilSimple,
                  onTap: () async {
                    final picked = await ParcelAddressSheet.show(
                      title: l10n.parcelDropOffTitle,
                    );
                    if (picked != null) controller.setDropoff(picked);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleOptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(
        () => Row(
          children: [
            for (final v in ParcelVehicle.values) ...[
              Expanded(
                child: _VehicleOption(
                  vehicle: v,
                  selected: controller.vehicle.value == v,
                  onTap: () => controller.selectVehicle(v),
                ),
              ),
              if (v != ParcelVehicle.values.last) const SizedBox(width: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContentsRow(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: RapidColors.border),
          borderRadius: RapidRadius.brXl,
        ),
        child: Obx(() {
          final summary = controller.packageSummary(l10n);
          return _RouteStop(
            dotColor: Colors.transparent,
            icon: PhosphorIconsRegular.package,
            label: l10n.parcelContents,
            value: summary ?? l10n.parcelContentsHint,
            placeholder: summary == null,
            trailingIcon: context.forwardCaret,
            onTap: ParcelPackageDetailsSheet.show,
          );
        }),
      ),
    );
  }

  /// Receiver name and phone — the phone is required when they pay cash.
  Widget _buildReceiverRow(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {
        final name = controller.receiverName.value;
        final phone = controller.receiverPhone.value;
        final summary = [name, phone].whereType<String>().join(' · ');
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
                color: controller.needsReceiverPhone
                    ? RapidColors.danger
                    : RapidColors.border),
            borderRadius: RapidRadius.brXl,
          ),
          child: _RouteStop(
            dotColor: Colors.transparent,
            icon: PhosphorIconsRegular.user,
            label: l10n.parcelReceiver,
            value: summary.isEmpty
                ? (controller.needsReceiverPhone
                    ? l10n.parcelReceiverPhoneRequired
                    : l10n.parcelReceiverAdd)
                : summary,
            placeholder: summary.isEmpty,
            trailingIcon: context.forwardCaret,
            onTap: () => _editReceiver(context),
          ),
        );
      }),
    );
  }

  Future<void> _editReceiver(BuildContext context) async {
    final l10n = context.l10n;
    final name = TextEditingController(text: controller.receiverName.value);
    final phone = TextEditingController(text: controller.receiverPhone.value);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 18, 20, 20 + MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.parcelReceiver, style: RapidTextStyles.sectionTitle),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              maxLength: 120,
              decoration: InputDecoration(labelText: l10n.parcelReceiverName),
            ),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              maxLength: 32,
              decoration: InputDecoration(labelText: l10n.parcelReceiverPhone),
            ),
            const SizedBox(height: 8),
            RapidButton(
              label: l10n.parcelReceiverSave,
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      controller.setReceiver(name: name.text, phone: phone.text);
    }
    name.dispose();
    phone.dispose();
  }

  Widget _buildPaymentOptions(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {
        final selected = controller.paymentMethod.value;
        return Column(
          children: [
            for (final method in controller.paymentMethods)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PaymentOption(
                  icon: switch (method) {
                    'wallet' => PhosphorIconsRegular.wallet,
                    'card' => PhosphorIconsRegular.creditCard,
                    _ => PhosphorIconsRegular.money,
                  },
                  title: switch (method) {
                    'cash_sender' => l10n.parcelPayCashPickup,
                    'cash_receiver' => l10n.parcelPayCashDropoff,
                    'wallet' => l10n.parcelPayWallet,
                    _ => l10n.parcelPayCard,
                  },
                  subtitle: switch (method) {
                    'cash_sender' => l10n.parcelPayCashPickupHint,
                    'cash_receiver' => l10n.parcelPayCashDropoffHint,
                    'wallet' => _walletHint(l10n),
                    _ => l10n.parcelPayCardHint,
                  },
                  selected: selected == method,
                  onTap: method == 'wallet' && !controller.walletUsable
                      ? () {}
                      : () => controller.selectPaymentMethod(method),
                ),
              ),
          ],
        );
      }),
    );
  }

  /// The wallet line: what it will pay (converted when the wallet is in
  /// another currency) or why it can't.
  String _walletHint(AppLocalizations l10n) {
    final charge = controller.walletCharge.value;
    if (charge == null) return l10n.parcelPayWalletHint;
    if (!charge.available) {
      return charge.unavailableReason ?? l10n.paymentWalletOtherCurrency;
    }
    if (!charge.sufficient) {
      return l10n.paymentWalletBalanceShort(charge.balanceText);
    }
    final amount = charge.amountText;
    if (amount == null) return l10n.parcelPayWalletHint;
    return walletPaidLine(l10n, amount, controller.formattedFare(),
        charge.crossCurrency ? charge.rateLabel : null);
  }

  Widget _buildQuote(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: RapidRadius.brLg,
        ),
        child: Obx(
          () => Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: RapidTextStyles.caption.copyWith(fontSize: 13),
                    children: [
                      TextSpan(text: '${l10n.parcelEstFare} · '),
                      TextSpan(
                        text: ParcelController.formatDistance(
                            controller.distanceKm, l10n),
                        style:
                            RapidTextStyles.captionBold.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.isQuoting.value)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Text(
                  controller.formattedFare(),
                  style: RapidTextStyles.heading
                      .copyWith(fontSize: 23, fontWeight: FontWeight.w800),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Obx(
        () => SizedBox(
          height: 56,
          child: RapidButton(
            label: context.l10n.parcelFindCourier,
            variant: RapidButtonVariant.primary,
            icon:
                const PhosphorIcon(PhosphorIconsFill.paperPlaneRight, size: 20),
            loading: controller.isRequesting.value,
            onPressed: controller.canRequest
                ? () async {
                    final created = await controller.requestCourier();
                    // Only move on when the request actually exists.
                    if (created == null || !context.mounted) return;
                    var shown = created;
                    // Card: pay now; it's dispatched once the payment settles.
                    if (created.tracking.needsPayment) {
                      final option = await pickOrderGateway(context,
                          currency: created.currency);
                      if (option != null) {
                        final result = await settleOrWaitForPayment(
                            await Get.find<PaymentService>().payForParcel(
                                parcelId: created.id, option: option));
                        if (!result.succeeded &&
                            !result.cancelled &&
                            context.mounted) {
                          RapidToast.error(result.message ??
                              context.l10n.parcelPaymentFailed);
                        }
                      }
                    }
                    if (!context.mounted) return;
                    Get.to(() => ParcelRequestedScreen(
                          requestId: shown.id,
                          initial: shown,
                          justRequested: true,
                        ));
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? RapidColors.accentSoft : RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        child: InkWell(
          borderRadius: RapidRadius.brLg,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: RapidRadius.brLg,
              border: Border.all(
                  color: selected ? RapidColors.primary : RapidColors.border,
                  width: selected ? 1.5 : 1),
            ),
            child: Row(
              children: [
                PhosphorIcon(icon, size: 20, color: RapidColors.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: RapidTextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.w700)),
                      Text(subtitle, style: RapidTextStyles.caption),
                    ],
                  ),
                ),
                PhosphorIcon(
                  selected
                      ? PhosphorIconsFill.radioButton
                      : PhosphorIconsRegular.circle,
                  size: 20,
                  color: selected ? RapidColors.primary : RapidColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteStop extends StatelessWidget {
  const _RouteStop({
    required this.dotColor,
    required this.label,
    required this.value,
    required this.trailingIcon,
    required this.onTap,
    this.placeholder = false,
    this.icon,
  });

  final Color dotColor;
  final String label;
  final String value;
  final IconData trailingIcon;
  final VoidCallback onTap;
  final bool placeholder;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Center(
                child: icon != null
                    ? PhosphorIcon(icon!, size: 18, color: RapidColors.inkMuted)
                    : Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: dotColor, shape: BoxShape.circle),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: RapidTextStyles.micro
                        .copyWith(fontSize: 10.5, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color:
                          placeholder ? RapidColors.inkMuted : RapidColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            PhosphorIcon(
              trailingIcon,
              size: 16,
              color: placeholder ? RapidColors.primary : RapidColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleOption extends StatelessWidget {
  const _VehicleOption(
      {required this.vehicle, required this.selected, required this.onTap});

  final ParcelVehicle vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? RapidColors.accentSoft : RapidColors.surface,
          borderRadius: RapidRadius.brMd,
          border: Border.all(
              color: selected ? RapidColors.primary : RapidColors.border),
        ),
        child: Column(
          children: [
            PhosphorIcon(vehicle.icon,
                size: 22,
                color: selected ? RapidColors.primary : RapidColors.ink),
            const SizedBox(height: 6),
            Text(
              vehicle.label(context.l10n),
              style: RapidTextStyles.captionBold.copyWith(
                fontSize: 12.5,
                color: selected ? RapidColors.primary : RapidColors.ink,
              ),
            ),
            const SizedBox(height: 1),
            Text(vehicle.weightLimit(context.l10n),
                style: RapidTextStyles.caption.copyWith(fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}
