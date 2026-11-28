import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../controllers/prescription_list_controller.dart';
import '../models/prescription.dart';
import '../../../core/widgets/load_error.dart';
import '../widgets/prescription_status_chip.dart';
import '../widgets/prescription_status_shimmer.dart';

const _pharmacyBlue = Color(0xFF2563EB);

/// Every prescription the customer has sent, newest first. Tapping one opens
/// its status timeline (quote, approve & pay).
class PrescriptionListScreen extends GetView<PrescriptionListController> {
  const PrescriptionListScreen({super.key});

  Future<void> _upload() async {
    await AppNav.toNamed<void>(AppRoutes.prescriptionUpload);
    await controller.load();
  }

  Future<void> _open(Prescription prescription) async {
    await AppNav.toNamed<void>(
        AppRoutes.prescriptionStatusWithId('${prescription.id}'));
    // The status may have moved on (approved, paid) while it was open.
    await controller.load();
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
              title: l10n.rxListTitle,
              trailingIcon: PhosphorIconsBold.plus,
              onTrailingTap: _upload,
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.prescriptions.isEmpty) {
                  return const PrescriptionStatusShimmer();
                }

                if (controller.loadError.value.isNotEmpty &&
                    controller.prescriptions.isEmpty) {
                  return LoadErrorPage(onRetry: controller.load);
                }

                if (controller.prescriptions.isEmpty) {
                  return _EmptyState(onUpload: _upload);
                }

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 24),
                    itemCount: controller.prescriptions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final prescription = controller.prescriptions[i];
                      return _PrescriptionCard(
                        prescription: prescription,
                        onTap: () => _open(prescription),
                      );
                    },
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

class _PrescriptionCard extends StatelessWidget {
  const _PrescriptionCard({required this.prescription, required this.onTap});

  final Prescription prescription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final created = prescription.createdAt;
    final patient = prescription.patient;
    final details = [
      if (created != null) DateFormat.yMMMd(locale).format(created),
      if (patient != null && !patient.isSelf && patient.name.isNotEmpty)
        l10n.rxForPatient(patient.name),
      if (prescription.files.isNotEmpty)
        l10n.rxFilesCount(prescription.files.length),
    ].join(' · ');

    return Material(
      color: RapidColors.surface,
      borderRadius: RapidRadius.brLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: RapidRadius.brLg,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: RapidRadius.brLg,
            border: Border.all(color: RapidColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _pharmacyBlue.withValues(alpha: 0.1),
                  borderRadius: RapidRadius.brMd,
                ),
                child: const Center(
                  child: PhosphorIcon(PhosphorIconsFill.fileText,
                      size: 20, color: _pharmacyBlue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.rxListItemTitle('${prescription.id}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.bodyMedium
                                .copyWith(fontSize: 14.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PrescriptionStatusChip(
                          status: prescription.status,
                          fallbackLabel: prescription.statusLabel,
                        ),
                      ],
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(details,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              RapidTextStyles.caption.copyWith(fontSize: 12)),
                    ],
                    if (prescription.hasOpenQuote) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.rxQuoteAmount(Money.format(
                          prescription.quote!.subtotal,
                          currency: CurrencyFormat.resolve(
                              prescription.quote!.currency),
                        )),
                        style: RapidTextStyles.captionBold
                            .copyWith(fontSize: 12.5, color: _pharmacyBlue),
                      ),
                    ] else if (prescription.isRejected ||
                        prescription.isExpired) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.rxUploadAgain,
                        style: RapidTextStyles.captionBold.copyWith(
                            fontSize: 12.5, color: RapidColors.danger),
                      ),
                    ] else if (prescription.isApproved &&
                        prescription.validUntil != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.rxValidUntil(MaterialLocalizations.of(context)
                            .formatMediumDate(prescription.validUntil!)),
                        style: RapidTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PhosphorIcon(context.forwardCaret,
                  size: 16, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _pharmacyBlue.withValues(alpha: 0.1),
                borderRadius: RapidRadius.brLg,
              ),
              child: const Center(
                child: PhosphorIcon(PhosphorIconsFill.fileText,
                    size: 30, color: _pharmacyBlue),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.rxListEmptyTitle,
              textAlign: TextAlign.center,
              style: RapidTextStyles.heading.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.rxListEmptyBody,
              textAlign: TextAlign.center,
              style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
            ),
            const SizedBox(height: 20),
            RapidButton(
              label: l10n.rxUploadCta,
              expand: false,
              icon: const PhosphorIcon(PhosphorIconsRegular.uploadSimple),
              onPressed: onUpload,
            ),
          ],
        ),
      ),
    );
  }
}
