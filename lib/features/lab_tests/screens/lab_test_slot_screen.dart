import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/lab_test_controller.dart';
import 'lab_bookings_screen.dart' show labIncludedTestsText;
import '../models/lab_booking.dart';
import '../../home/widgets/rapid_shimmer.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class LabTestSlotScreen extends StatefulWidget {
  const LabTestSlotScreen({super.key, required this.controllerTag});

  /// The catalog page's controller tag: the slot step reuses its controller
  /// so the selection carries over.
  final String controllerTag;

  @override
  State<LabTestSlotScreen> createState() => _LabTestSlotScreenState();
}

class _LabTestSlotScreenState extends State<LabTestSlotScreen> {
  LabTestController get controller =>
      Get.find<LabTestController>(tag: widget.controllerTag);

  @override
  void initState() {
    super.initState();
    // Once per visit — not on every rebuild.
    controller.loadSlotStepData();
  }

  /// Day + time as the lab sees it (its own timezone), so the visit time
  /// never shifts with the phone's timezone.
  String _label(BuildContext context, LabSlot slot) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final tomorrow =
        DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1)));
    final date = DateTime.tryParse(slot.localDate);
    final day = slot.localDate == today
        ? l10n.commonToday
        : slot.localDate == tomorrow
            ? l10n.commonTomorrow
            : (date != null
                ? DateFormat.MMMEd(locale).format(date)
                : slot.localDate);
    return l10n.labSlotLabel(day, slot.localStart);
  }

  Future<void> _addAddress() async {
    final saved = await AppNav.toAddressForm();
    if (saved == true) await controller.loadSlotStepData();
  }

  Future<void> _confirm() async {
    final outcome = await controller.confirmBooking();
    if (outcome == null || !mounted) return;
    final l10n = context.l10n;
    final result = outcome.result;

    if (result.succeeded) {
      RapidToast.success(l10n.labBooked);
      AppNav.offNamed(AppRoutes.labBookings);
      return;
    }

    final orderId = outcome.orderId;
    if (orderId != null) {
      // The booking exists but isn't settled. Booking again would duplicate
      // it, so take the customer to the booking (pay from there).
      AppNav.offNamed(AppRoutes.labBookingWithId('$orderId'));
      (result.isUnsettled ? RapidToast.info : RapidToast.error)(
        result.isUnsettled
            ? l10n.payProcessingBody
            : result.cancelled
                ? l10n.checkoutPaymentCancelledUnpaid(outcome.orderNumber ?? '')
                : l10n.checkoutPaymentFailedUnpaid(
                    result.message ?? l10n.paymentFailed,
                    outcome.orderNumber ?? '',
                  ),
        title: result.isUnsettled
            ? l10n.payProcessingTitle
            : l10n.checkoutOrderUnpaidTitle,
        duration: const Duration(seconds: 6),
      );
      return;
    }

    if (result.cancelled) return;

    RapidToast.error(result.message ?? l10n.labBookFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(
                title: l10n.labSlotTitle, subtitle: l10n.labCatalogSubtitle),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.labAvailableSlots,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 16)),
                    const SizedBox(height: 12),
                    Obx(() {
                      final availability = controller.availability.value;
                      if (availability == null) {
                        if (controller.slotsError.value.isNotEmpty) {
                          return LoadErrorInline(onRetry: controller.loadSlots);
                        }
                        return RapidShimmer(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < 8; i++)
                                const ShimmerBlock(
                                    width: 84, height: 38, radius: 10),
                            ],
                          ),
                        );
                      }
                      final slots = availability.slots;
                      if (!slots.any((s) => s.available)) {
                        return Text(l10n.labNoSlots,
                            style: RapidTextStyles.caption);
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: slots.map((slot) {
                              final isSelected =
                                  controller.selectedSlot.value?.start ==
                                      slot.start;
                              return GestureDetector(
                                onTap: slot.available
                                    ? () => controller.selectSlot(slot)
                                    : null,
                                child: Opacity(
                                  opacity: slot.available ? 1 : 0.45,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? _pharmacyBlue
                                          : RapidColors.surface,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                          color: isSelected
                                              ? _pharmacyBlue
                                              : RapidColors.border),
                                    ),
                                    child: Text(
                                      slot.available
                                          ? _label(context, slot)
                                          : '${_label(context, slot)} · ${l10n.labSlotFull}',
                                      style:
                                          RapidTextStyles.bodyMedium.copyWith(
                                        fontSize: 13,
                                        color: isSelected
                                            ? Colors.white
                                            : RapidColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (slots.any((s) => s.differsFromDeviceTime)) ...[
                            const SizedBox(height: 8),
                            Text(l10n.labTimezoneNote(availability.timezone),
                                style: RapidTextStyles.caption
                                    .copyWith(fontSize: 12)),
                          ],
                        ],
                      );
                    }),
                    const SizedBox(height: 24),
                    Obx(() {
                      if (controller.isLoadingSlotStep.value &&
                          controller.addresses.isEmpty &&
                          controller.gateways.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      }
                      if (controller.slotStepError.value.isNotEmpty) {
                        return LoadErrorInline(
                            onRetry: controller.loadSlotStepData);
                      }
                      return _buildAddressAndPayment(context);
                    }),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
                child: Obx(() => RapidButton(
                      label: l10n.labConfirmBooking(Money.format(
                          controller.total,
                          currency: controller.currency)),
                      loading: controller.isBooking.value,
                      onPressed: controller.canConfirm ? _confirm : null,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressAndPayment(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.labCollectionAddress,
            style: RapidTextStyles.sectionTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 12),
        if (controller.addresses.isEmpty)
          Row(
            children: [
              Expanded(
                child:
                    Text(l10n.labNoAddresses, style: RapidTextStyles.caption),
              ),
              TextButton.icon(
                onPressed: _addAddress,
                icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 14),
                label: Text(l10n.labAddAddress),
              ),
            ],
          )
        else
          Column(
            children: controller.addresses.map((address) {
              final isSelected =
                  controller.selectedAddressId.value == address.id;
              return GestureDetector(
                onTap: () => controller.selectAddress(address.id),
                child: Container(
                  margin: const EdgeInsetsDirectional.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: RapidColors.surface,
                    borderRadius: RapidRadius.brMd,
                    border: Border.all(
                        color: isSelected ? _pharmacyBlue : RapidColors.border),
                  ),
                  child: Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIconsRegular.mapPin,
                        size: 18,
                        color:
                            isSelected ? _pharmacyBlue : RapidColors.inkMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(address.display,
                            style: RapidTextStyles.body.copyWith(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 24),
        Text(l10n.labInstructionsLabel,
            style: RapidTextStyles.sectionTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 10),
        TextField(
          onChanged: (value) => controller.instructions.value = value,
          maxLength: 500,
          maxLines: 3,
          minLines: 2,
          decoration: InputDecoration(
            hintText: l10n.labInstructionsHint,
            border: const OutlineInputBorder(borderRadius: RapidRadius.brLg),
          ),
        ),
        // What the selection covers, packages expanded (the quote's
        // `included_tests`).
        if ((controller.serverQuote.value?.includedTests ?? const [])
            .isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.labIncludedTests,
              style: RapidTextStyles.sectionTitle.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            labIncludedTestsText(
                context, controller.serverQuote.value!.includedTests),
            style: RapidTextStyles.caption.copyWith(height: 1.5),
          ),
        ],
        const SizedBox(height: 16),
        Text(l10n.payWith,
            style: RapidTextStyles.sectionTitle.copyWith(fontSize: 16)),
        const SizedBox(height: 12),
        PaymentMethodPicker(
          gateways: controller.gateways,
          selected: controller.selectedMethod.value,
          walletBalance: controller.walletBalance.value,
          walletCurrency: controller.walletCurrency.value,
          crossCurrencyEnabled: controller.walletCrossCurrency.value,
          orderTotal: controller.total,
          orderCurrency: controller.currency,
          walletCharge: controller.serverQuote.value?.wallet,
          onSelected: controller.selectMethod,
          showCash: false,
        ),
      ],
    );
  }
}
