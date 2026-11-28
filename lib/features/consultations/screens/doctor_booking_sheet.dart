import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../patients/widgets/patient_picker_row.dart';
import '../controllers/consultation_booking_controller.dart';
import '../models/doctor_profile.dart';
import '../widgets/doctor_rating.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class DoctorBookingSheet extends StatefulWidget {
  const DoctorBookingSheet({required this.controller, super.key});

  final ConsultationBookingController controller;

  static Future<void> show(DoctorProfile doctor) async {
    final controller = ConsultationBookingController(doctor: doctor);
    // Load while the sheet is already up, so a slow or failed request shows
    // a spinner / Retry instead of a tap that seems to do nothing.
    controller.loadPaymentMethods();

    await Get.bottomSheet(
      DoctorBookingSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<DoctorBookingSheet> createState() => _DoctorBookingSheetState();
}

class _DoctorBookingSheetState extends State<DoctorBookingSheet> {
  Future<void> _confirm() async {
    final outcome = await widget.controller.bookAndPay();

    if (!mounted) return;

    if (outcome.chatId != null) {
      Get.back();
      AppNav.toChat(outcome.chatId!);
      return;
    }

    if (outcome.processing) {
      Get.back();
      RapidToast.info(
        context.l10n.consultPaymentProcessing,
        title: context.l10n.consultBookTitle,
        duration: const Duration(seconds: 6),
      );
      AppNav.toNamed(AppRoutes.consultations);
      return;
    }

    if (outcome.errorMessage != null) {
      RapidToast.error(
        outcome.errorMessage!,
        title: context.l10n.consultBookTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.controller.doctor;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsetsDirectional.only(bottom: 16),
                  decoration: BoxDecoration(
                      color: RapidColors.border,
                      borderRadius: BorderRadius.circular(999)),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.consultBookTitle,
                            style:
                                RapidTextStyles.heading.copyWith(fontSize: 19)),
                        const SizedBox(height: 2),
                        Text(doctor.displayName,
                            style: RapidTextStyles.caption),
                        // Short reviews summary; opens the full list.
                        if (doctor.reviewCount > 0 || doctor.rating > 0)
                          DoctorRating(doctor: doctor, expanded: true),
                      ],
                    ),
                  ),
                  RapidIconButton(
                      subtle: true,
                      icon: const PhosphorIcon(PhosphorIconsRegular.x),
                      onTap: Get.back),
                ],
              ),
              const SizedBox(height: 18),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.patientWhoFor,
                          style: RapidTextStyles.captionBold),
                      const SizedBox(height: 10),
                      const PatientPickerRow(accentColor: _pharmacyBlue),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: RapidColors.surface2,
                            borderRadius: RapidRadius.brMd),
                        child: Row(
                          children: [
                            PhosphorIcon(PhosphorIconsFill.chatCircleText,
                                size: 18, color: RapidColors.inkMuted),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.consultChatOnlyNote,
                                style: RapidTextStyles.caption
                                    .copyWith(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(l10n.payWith, style: RapidTextStyles.captionBold),
                      const SizedBox(height: 10),
                      Obx(() {
                        if (widget.controller.isLoadingMethods.value) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
                          );
                        }
                        if (widget.controller.methodsError.value.isNotEmpty &&
                            widget.controller.gateways.isEmpty) {
                          return LoadErrorInline(
                            title: l10n.consultMethodsError,
                            onRetry: widget.controller.loadPaymentMethods,
                          );
                        }
                        return PaymentMethodPicker(
                          gateways: widget.controller.gateways,
                          selected:
                              widget.controller.selectedGateway.value == null
                                  ? null
                                  : GatewayPayment(
                                      widget.controller.selectedGateway.value!),
                          onSelected: (method) {
                            if (method is GatewayPayment) {
                              widget.controller.selectGateway(method.option);
                            }
                          },
                          showCash: false,
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => RapidButton(
                    label: widget.controller.hasUnpaidBooking
                        ? l10n.consultRetryPayment(doctor.feeLabel)
                        : l10n.consultButton(doctor.feeLabel),
                    loading: widget.controller.isBooking.value,
                    onPressed:
                        widget.controller.selectedGateway.value == null ||
                                widget.controller.isBooking.value
                            ? null
                            : _confirm,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
