import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/lab_bookings_controller.dart';
import '../models/lab_booking.dart';
import '../../home/widgets/page_shimmers.dart';

const _pharmacyBlue = Color(0xFF2563EB);

/// The covered tests, one per line, with the package each came from:
/// "Vitamin D (Full body checkup)".
String labIncludedTestsText(
        BuildContext context, List<LabIncludedTest> tests) =>
    tests
        .map((t) => t.packageName == null || t.packageName!.isEmpty
            ? t.name
            : '${t.name} (${t.packageName})')
        .join('\n');

/// A lab-local `yyyy-MM-dd` day as "Today", "Tomorrow" or "Mon, 3 Mar".
/// Parsed as a plain date, so it never shifts with the phone's timezone.
String labLocalDayLabel(BuildContext context, String localDate) {
  final l10n = context.l10n;
  final now = DateTime.now();
  final format = DateFormat('yyyy-MM-dd');
  if (localDate == format.format(now)) return l10n.commonToday;
  if (localDate == format.format(now.add(const Duration(days: 1)))) {
    return l10n.commonTomorrow;
  }
  final date = DateTime.tryParse(localDate);
  if (date == null) return localDate;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.MMMEd(locale).format(date);
}

/// The visit time as "Mon, 3 Mar · 08:00–09:00", in the device's clock.
String labSlotRange(BuildContext context, LabBooking booking) {
  final start = booking.slotStart?.toLocal();
  final end = booking.slotEnd?.toLocal();
  if (start == null) return '';
  final locale = Localizations.localeOf(context).toLanguageTag();
  final day = DateFormat.MMMEd(locale).format(start);
  final from = DateFormat.jm(locale).format(start);
  final to = end != null ? '–${DateFormat.jm(locale).format(end)}' : '';
  return '$day · $from$to';
}

class LabBookingsScreen extends GetView<LabBookingsController> {
  const LabBookingsScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see the route's binding in app_pages.dart).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(title: l10n.labBookingsTitle),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.bookings.isEmpty) {
                  return const ListShimmer(lines: 3, trailing: true);
                }
                if (controller.loadError.value.isNotEmpty &&
                    controller.bookings.isEmpty) {
                  return LoadErrorPage(onRetry: controller.load);
                }
                if (controller.bookings.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 60),
                        const Center(
                            child: PhosphorIcon(PhosphorIconsDuotone.flask,
                                size: 48, color: _pharmacyBlue)),
                        const SizedBox(height: 14),
                        Text(l10n.labBookingsEmptyTitle,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.sectionTitle),
                        const SizedBox(height: 6),
                        Text(l10n.labBookingsEmptyBody,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.caption),
                        const SizedBox(height: 18),
                        RapidButton(
                          label: l10n.labCatalogTitle,
                          onPressed: () =>
                              AppNav.offNamed(AppRoutes.labTestCatalog),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.extentAfter < 300) controller.loadMore();
                      return false;
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: controller.bookings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = controller.bookings[index];
                        return _BookingCard(
                          booking: booking,
                          onTap: () async {
                            await AppNav.toNamed(
                                AppRoutes.labBookingWithId('${booking.id}'));
                            controller.load();
                          },
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onTap});

  final LabBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      borderRadius: RapidRadius.brLg,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: RapidRadius.brLg,
          border: Border.all(color: RapidColors.border),
        ),
        child: Row(
          children: [
            const PhosphorIcon(PhosphorIconsRegular.flask,
                size: 22, color: _pharmacyBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(booking.tests.join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(labSlotRange(context, booking),
                      style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    booking.awaitingPayment
                        ? l10n.labAwaitingPayment
                        : booking.statusLabel,
                    style: RapidTextStyles.captionBold.copyWith(
                        fontSize: 12,
                        color: booking.awaitingPayment
                            ? RapidColors.warning
                            : RapidColors.inkMuted),
                  ),
                ],
              ),
            ),
            Text(
                Money.format(booking.total,
                    currency: CurrencyFormat.resolve(booking.currency)),
                style: RapidTextStyles.bodyMedium.copyWith(fontSize: 13.5)),
          ],
        ),
      ),
    );
  }
}

class LabBookingDetailScreen extends GetView<LabBookingDetailController> {
  const LabBookingDetailScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see the route's binding in app_pages.dart).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  Future<void> _cancel(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.labCancelConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonNo)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.labCancelBooking)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await controller.cancel();
    if (!context.mounted) return;
    RapidToast.outcome(error, success: l10n.labCancelled);
  }

  Future<void> _reschedule(BuildContext context) async {
    final l10n = context.l10n;
    final availability = await controller.availableSlots();
    if (!context.mounted) return;
    if (availability == null) {
      RapidToast.error(l10n.labSlotsLoadError);
      return;
    }
    final slot = await showModalBottomSheet<LabSlot>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(l10n.labReschedule, style: RapidTextStyles.sectionTitle),
            const SizedBox(height: 12),
            for (final day in availability.days)
              for (final s in day.slots.where((s) => s.available))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      '${labLocalDayLabel(context, day.date)} · ${s.localStart}–${s.localEnd}'),
                  onTap: () => Navigator.pop(context, s),
                ),
            if (!availability.slots.any((s) => s.available))
              Text(l10n.labNoSlots, style: RapidTextStyles.caption),
          ],
        ),
      ),
    );
    if (slot == null || !context.mounted) return;
    final error = await controller.reschedule(slot);
    if (!context.mounted) return;
    RapidToast.outcome(error,
        success: l10n.labRescheduled('${slot.localDate} ${slot.localStart}'));
  }

  Future<void> _pay(BuildContext context, PaymentGatewayOption option) async {
    final l10n = context.l10n;
    final result = await controller.pay(option);
    if (result == null || !context.mounted) return;
    final message = result.succeeded
        ? l10n.labPaid
        : result.isUnsettled
            ? l10n.payProcessingBody
            : (result.message ?? l10n.paymentNotCompleted);
    (result.succeeded
        ? RapidToast.success
        : result.isUnsettled
            ? RapidToast.info
            : RapidToast.error)(message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(title: l10n.labBookingDetailTitle),
            Expanded(
              child: Obx(() {
                final booking = controller.booking.value;
                if (controller.isLoading.value && booking == null) {
                  return const DetailShimmer();
                }
                if (booking == null) {
                  return LoadErrorPage(onRetry: controller.load);
                }
                final busy = controller.isBusy.value;
                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(booking.labName ?? l10n.labCatalogTitle,
                          style: RapidTextStyles.sectionTitle
                              .copyWith(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text(
                          booking.awaitingPayment
                              ? l10n.labAwaitingPayment
                              : booking.statusLabel,
                          style: RapidTextStyles.captionBold),
                      const SizedBox(height: 16),
                      _Row(l10n.labSlotTitle, labSlotRange(context, booking)),
                      if (booking.address != null)
                        _Row(l10n.labCollectionAddress, booking.address!),
                      _Row(
                          l10n.labTests,
                          booking.includedTests.isEmpty
                              ? booking.tests.join(', ')
                              : labIncludedTestsText(
                                  context, booking.includedTests)),
                      if (booking.instructions != null)
                        _Row(l10n.labInstructions, booking.instructions!),
                      if (booking.cancellationReason != null)
                        _Row(l10n.labCancelReason, booking.cancellationReason!),
                      _Row(
                          l10n.commonTotal,
                          Money.format(booking.total,
                              currency:
                                  CurrencyFormat.resolve(booking.currency))),
                      const SizedBox(height: 16),
                      if (booking.awaitingPayment)
                        for (final gateway in controller.gateways)
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(bottom: 8),
                            child: RapidButton(
                              label: l10n.labPayWith(gateway.label),
                              loading: busy,
                              onPressed:
                                  busy ? null : () => _pay(context, gateway),
                            ),
                          ),
                      if (booking.canReschedule)
                        RapidButton(
                          label: l10n.labReschedule,
                          variant: RapidButtonVariant.ghost,
                          onPressed: busy ? null : () => _reschedule(context),
                        ),
                      if (booking.canCancel) ...[
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: busy ? null : () => _cancel(context),
                          child: Text(l10n.labCancelBooking,
                              style: TextStyle(color: RapidColors.danger)),
                        ),
                      ],
                      if (!booking.isFinished && !booking.canCancel)
                        Text(l10n.labChangeCutoff,
                            style:
                                RapidTextStyles.caption.copyWith(fontSize: 12)),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RapidTextStyles.caption.copyWith(fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: RapidTextStyles.body.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
