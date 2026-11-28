import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/my_consultations_controller.dart';
import '../models/consultation.dart';
import '../widgets/consultation_list_shimmer.dart';
import 'doctor_booking_sheet.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class MyConsultationsScreen extends GetView<MyConsultationsController> {
  const MyConsultationsScreen({super.key, required this.controllerTag});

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
            ModuleBackBar(title: l10n.consultListTitle),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.consultations.isEmpty) {
                  return const ConsultationListShimmer();
                }
                if (controller.loadError.value.isNotEmpty &&
                    controller.consultations.isEmpty) {
                  return LoadErrorPage(onRetry: controller.load);
                }
                if (controller.consultations.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 60),
                        const Center(
                          child: PhosphorIcon(PhosphorIconsDuotone.stethoscope,
                              size: 48, color: _pharmacyBlue),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.consultListEmptyTitle,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.sectionTitle),
                        const SizedBox(height: 6),
                        Text(l10n.consultListEmptyBody,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.caption),
                        const SizedBox(height: 18),
                        RapidButton(
                          label: l10n.doctorListTitle,
                          onPressed: () =>
                              AppNav.offNamed(AppRoutes.doctorList),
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
                      itemCount: controller.consultations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _ConsultationCard(
                          controllerTag: controllerTag,
                          consultation: controller.consultations[index]),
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

class _ConsultationCard extends GetView<MyConsultationsController> {
  const _ConsultationCard(
      {required this.controllerTag, required this.consultation});

  final String controllerTag;
  final Consultation consultation;

  @override
  String? get tag => controllerTag;

  String _statusLabel(AppLocalizations l10n) => switch (consultation.status) {
        'pending_payment' => l10n.consultStatusPending,
        'paid' => l10n.consultStatusPaid,
        'in_progress' => l10n.consultStatusInProgress,
        'completed' => l10n.consultStatusCompleted,
        'cancelled' => l10n.consultStatusCancelled,
        _ => consultation.statusLabel,
      };

  Future<void> _chat() async {
    final chatId = await controller.openChat(consultation);
    if (chatId != null) AppNav.toChat(chatId);
  }

  Future<void> _pay() async {
    final doctor = consultation.doctor;
    if (doctor == null) return;
    await DoctorBookingSheet.show(doctor);
    await controller.load();
  }

  Future<void> _cancel(BuildContext context) async {
    final error = await controller.cancel(consultation);
    if (error != null && context.mounted) {
      RapidToast.error(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final doctor = consultation.doctor;
    final fee = Money.format(consultation.fee,
        currency: consultation.currency == null
            ? null
            : CurrencyFormat.resolve(consultation.currency));
    final (Color fg, Color bg) = switch (consultation.status) {
      'pending_payment' => (RapidColors.warning, RapidColors.warningSoft),
      'completed' || 'paid' || 'in_progress' => (
          RapidColors.success,
          RapidColors.successSoft
        ),
      _ => (RapidColors.inkMuted, RapidColors.surface2),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor?.displayName ?? l10n.doctorListTitle,
                        style:
                            RapidTextStyles.bodyMedium.copyWith(fontSize: 15)),
                    Text(
                      [
                        if (consultation.patient != null)
                          l10n.rxForPatient(consultation.patient!.name),
                        fee,
                        if (consultation.createdAt != null)
                          MaterialLocalizations.of(context)
                              .formatMediumDate(consultation.createdAt!),
                      ].join(' · '),
                      style: RapidTextStyles.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                    color: bg, borderRadius: BorderRadius.circular(999)),
                child: Text(_statusLabel(l10n),
                    style: RapidTextStyles.captionBold
                        .copyWith(fontSize: 11.5, color: fg)),
              ),
            ],
          ),
          if (consultation.doctorNotes != null &&
              consultation.doctorNotes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: RapidColors.surface2, borderRadius: RapidRadius.brMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.consultDoctorNotes,
                      style: RapidTextStyles.captionBold),
                  const SizedBox(height: 4),
                  Text(consultation.doctorNotes!,
                      style: RapidTextStyles.caption.copyWith(height: 1.4)),
                ],
              ),
            ),
          ],
          Obx(() {
            final busy = controller.busyId.value == consultation.id;
            if (consultation.awaitingPayment) {
              return Padding(
                padding: const EdgeInsetsDirectional.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: RapidButton(
                        label: l10n.consultPayNow(fee),
                        onPressed: busy ? null : _pay,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: busy ? null : () => _cancel(context),
                      child: Text(l10n.consultCancelBooking),
                    ),
                  ],
                ),
              );
            }
            if (consultation.canChat) {
              return Padding(
                padding: const EdgeInsetsDirectional.only(top: 12),
                child: RapidButton(
                  label: l10n.consultOpenChat,
                  variant: RapidButtonVariant.ghost,
                  loading: busy,
                  onPressed: busy ? null : _chat,
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}
