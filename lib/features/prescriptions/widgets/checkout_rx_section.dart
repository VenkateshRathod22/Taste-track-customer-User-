import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/checkout_rx_selection.dart';
import '../models/prescription.dart';

const _pharmacyBlue = Color(0xFF2563EB);

/// Checkout banner for carts with prescription-only items: says what is
/// attached and opens [CheckoutRxSheet] to pick or add a prescription.
class CheckoutRxSection extends StatelessWidget {
  const CheckoutRxSection({super.key, required this.selection});

  final CheckoutRxSelection selection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final covered = selection.isCovered;
      final count = selection.pickedIds.length;
      final photos = selection.photos.length;
      final summary = [
        if (count > 0) l10n.rxCheckoutSelected(count),
        if (photos > 0) l10n.rxFilesAdded(photos),
      ].join(' · ');

      return GestureDetector(
        onTap: () => CheckoutRxSheet.show(selection),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsetsDirectional.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: covered ? RapidColors.successSoft : RapidColors.dangerSoft,
            borderRadius: RapidRadius.brLg,
          ),
          child: Row(
            children: [
              PhosphorIcon(
                covered
                    ? PhosphorIconsFill.checkCircle
                    : PhosphorIconsFill.warningCircle,
                size: 18,
                color: covered ? RapidColors.success : RapidColors.danger,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  covered ? summary : l10n.rxCheckoutNeeded,
                  style: RapidTextStyles.caption.copyWith(
                    color: covered ? RapidColors.ink : RapidColors.danger,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ),
              Text(covered ? l10n.checkoutChange : l10n.rxCheckoutAdd,
                  style: RapidTextStyles.captionBold.copyWith(
                      color: covered ? _pharmacyBlue : RapidColors.danger)),
            ],
          ),
        ),
      );
    });
  }
}

class CheckoutRxSheet extends StatelessWidget {
  const CheckoutRxSheet({super.key, required this.selection});

  final CheckoutRxSelection selection;

  static Future<void> show(CheckoutRxSelection selection) {
    if (selection.usable.isEmpty && !selection.isLoading.value) {
      selection.load();
    }
    return Get.bottomSheet<void>(
      CheckoutRxSheet(selection: selection),
      isScrollControlled: true,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    );
  }

  String _subtitle(BuildContext context, Prescription prescription) {
    final l10n = context.l10n;
    final status = prescription.isPendingReview
        ? l10n.rxPickerAwaitingReview
        : prescription.validUntil != null
            ? l10n.rxValidUntil(MaterialLocalizations.of(context)
                .formatMediumDate(prescription.validUntil!))
            : l10n.rxStatusApprovedReusable;
    return [
      prescription.patient != null
          ? l10n.rxForPatient(prescription.patient!.name)
          : l10n.patientMyself,
      status,
      if (prescription.createdAt != null)
        MaterialLocalizations.of(context)
            .formatShortDate(prescription.createdAt!),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.rxCheckoutPickerTitle,
                  style: RapidTextStyles.sectionTitle.copyWith(fontSize: 18)),
              const SizedBox(height: 4),
              Text(l10n.rxCheckoutNeededBody,
                  style: RapidTextStyles.caption.copyWith(height: 1.4)),
              const SizedBox(height: 14),
              Flexible(
                child: Obx(() {
                  if (selection.isLoading.value && selection.usable.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    children: [
                      if (selection.usable.isEmpty &&
                          selection.loadFailed.value)
                        LoadErrorInline(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          onRetry: selection.load,
                        )
                      else if (selection.usable.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            l10n.rxCheckoutPickerEmpty,
                            style: RapidTextStyles.caption,
                          ),
                        ),
                      for (final prescription in selection.usable)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: selection.pickedIds.contains(prescription.id),
                          // At the limit only already-picked ones toggle.
                          onChanged: selection.canPickMore ||
                                  selection.pickedIds.contains(prescription.id)
                              ? (_) => selection.toggle(prescription.id)
                              : null,
                          activeColor: _pharmacyBlue,
                          title: Text(
                              l10n.rxListItemTitle('${prescription.id}'),
                              style: RapidTextStyles.bodyMedium
                                  .copyWith(fontSize: 14)),
                          subtitle: Text(_subtitle(context, prescription),
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12)),
                        ),
                      const Divider(height: 24),
                      Text(l10n.rxCheckoutAddPhotos,
                          style: RapidTextStyles.bodyMedium),
                      if (!selection.canPickMore || !selection.canAddFile)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l10n.rxCheckoutLimits(
                                CheckoutRxSelection.maxPrescriptions,
                                CheckoutRxSelection.maxFiles),
                            style:
                                RapidTextStyles.caption.copyWith(fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 8),
                      for (var i = 0; i < selection.photos.length; i++)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const PhosphorIcon(
                              PhosphorIconsRegular.fileImage,
                              color: _pharmacyBlue),
                          title: Text(selection.photos[i].filename,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: IconButton(
                            tooltip: l10n.commonRemove,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => selection.removePhoto(i),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: selection.canAddFile
                                ? selection.addFromCamera
                                : null,
                            icon: const PhosphorIcon(
                                PhosphorIconsRegular.camera,
                                size: 16),
                            label: Text(l10n.rxTakePhoto),
                          ),
                          OutlinedButton.icon(
                            onPressed: selection.canAddFile
                                ? selection.addFromGallery
                                : null,
                            icon: const PhosphorIcon(
                                PhosphorIconsRegular.imageSquare,
                                size: 16),
                            label: Text(l10n.rxGallery),
                          ),
                          OutlinedButton.icon(
                            onPressed:
                                selection.canAddFile ? selection.addFile : null,
                            icon: const PhosphorIcon(
                                PhosphorIconsRegular.filePdf,
                                size: 16),
                            label: Text(l10n.rxFiles),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 14),
              RapidButton(label: l10n.commonDone, onPressed: Get.back),
            ],
          ),
        ),
      ),
    );
  }
}
