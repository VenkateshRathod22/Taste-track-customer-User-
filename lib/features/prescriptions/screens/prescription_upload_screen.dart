import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../patients/widgets/patient_picker_row.dart';
import '../controllers/prescription_controller.dart';
import '../models/prescription.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class PrescriptionUploadScreen extends GetView<PrescriptionController> {
  const PrescriptionUploadScreen({super.key, required this.controllerTag});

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
            // Trailing button opens "My prescriptions" — earlier uploads and
            // their quotes.
            ModuleBackBar(
              title: l10n.rxUploadTitle,
              subtitle: l10n.rxUploadSubtitle,
              trailingIcon: PhosphorIconsRegular.files,
              onTrailingTap: AppNav.toPrescriptions,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Obx(() => _UploadDropzone(
                        onRemove: controller.removeFile,
                        files: controller.pickedFiles.toList())),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SourceButton(
                            icon: PhosphorIconsFill.camera,
                            label: l10n.rxTakePhoto,
                            onTap: controller.pickFromCamera,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SourceButton(
                            icon: PhosphorIconsFill.imageSquare,
                            label: l10n.rxGallery,
                            onTap: controller.pickFromGallery,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SourceButton(
                            icon: PhosphorIconsFill.filePdf,
                            label: l10n.rxFiles,
                            onTap: controller.pickFile,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.patientWhoFor,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 17)),
                    const SizedBox(height: 12),
                    const PatientPickerRow(accentColor: _pharmacyBlue),
                    const SizedBox(height: 24),
                    Text(l10n.rxSendTo,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 17)),
                    const SizedBox(height: 12),
                    Obx(() => _PharmacyChoice(
                          pharmacies: controller.pharmacies.toList(),
                          selected: controller.selectedPharmacy.value,
                          onSelected: controller.selectPharmacy,
                        )),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) => controller.notes.value = value,
                      maxLength: 500,
                      maxLines: 3,
                      minLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.rxNotesLabel,
                        hintText: l10n.rxNotesHint,
                        border: const OutlineInputBorder(
                            borderRadius: RapidRadius.brLg),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.rxHowItWorks,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 17)),
                    const SizedBox(height: 14),
                    _HowItWorksStep(
                      number: 1,
                      title: l10n.rxUploadYourRx,
                      description: l10n.rxHow1Body,
                    ),
                    _HowItWorksStep(
                      number: 2,
                      title: l10n.rxHow2Title,
                      description: l10n.rxHow2Body,
                    ),
                    _HowItWorksStep(
                      number: 3,
                      title: l10n.rxHow3Title,
                      description: l10n.rxHow3BodyQuote,
                    ),
                    _HowItWorksStep(
                      number: 4,
                      title: l10n.rxHow4Title,
                      description: l10n.rxHow4Body,
                      isLast: true,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                          color: RapidColors.surface2,
                          borderRadius: RapidRadius.brLg),
                      child: Row(
                        children: [
                          const PhosphorIcon(PhosphorIconsFill.shieldCheck,
                              size: 20, color: _pharmacyBlue),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.rxPrivacyNote,
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12.5, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      if (controller.errorMessage.value.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(top: 12),
                        child: Text(
                          controller.errorMessage.value,
                          style: RapidTextStyles.caption
                              .copyWith(color: RapidColors.danger),
                        ),
                      );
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
                      label: l10n.rxSendToPharmacist,
                      loading: controller.isSubmitting.value,
                      onPressed:
                          controller.canSubmit ? controller.submit : null,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadDropzone extends StatelessWidget {
  const _UploadDropzone({required this.files, required this.onRemove});

  final List<PickedPrescriptionFile> files;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: BoxDecoration(
          color: _pharmacyBlue.withValues(alpha: 0.05),
          borderRadius: RapidRadius.brXl,
          border: Border.all(
              color: _pharmacyBlue.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                  color: _pharmacyBlue, borderRadius: RapidRadius.brMd),
              child: const Center(
                child: PhosphorIcon(PhosphorIconsFill.fileText,
                    size: 26, color: Colors.white),
              ),
            ),
            const SizedBox(height: 14),
            Text(context.l10n.rxUploadYourRx,
                style: RapidTextStyles.bodyMedium
                    .copyWith(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              context.l10n.rxDropzoneBody,
              textAlign: TextAlign.center,
              style: RapidTextStyles.caption,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: RapidRadius.brXl,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.rxFilesAdded(files.length),
                    style: RapidTextStyles.bodyMedium),
              ),
              PhosphorIcon(PhosphorIconsFill.checkCircle,
                  size: 18, color: RapidColors.success),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < files.length; i++) ...[
            _FileChip(file: files[i], onRemove: () => onRemove(i)),
            if (i < files.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.file, required this.onRemove});

  final PickedPrescriptionFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isPdf = file.mimeType == 'application/pdf';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
          color: RapidColors.surface, borderRadius: RapidRadius.brMd),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: _pharmacyBlue.withValues(alpha: 0.1),
                borderRadius: RapidRadius.brSm),
            child: isPdf
                ? const Center(
                    child: PhosphorIcon(PhosphorIconsFill.filePdf,
                        size: 16, color: _pharmacyBlue))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(file.bytes, fit: BoxFit.cover),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              file.filename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RapidTextStyles.caption.copyWith(color: RapidColors.ink),
            ),
          ),
          Semantics(
            button: true,
            label: context.l10n.commonRemove,
            child: GestureDetector(
              onTap: onRemove,
              child: PhosphorIcon(PhosphorIconsRegular.x,
                  size: 16, color: RapidColors.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: RapidRadius.brLg,
          border: Border.all(color: RapidColors.border),
        ),
        child: Column(
          children: [
            PhosphorIcon(icon, size: 22, color: _pharmacyBlue),
            const SizedBox(height: 8),
            Text(label,
                style: RapidTextStyles.captionBold.copyWith(fontSize: 12.5)),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.description,
    this.isLast = false,
  });

  final int number;
  final String title;
  final String description;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: isLast ? 20 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
                color: _pharmacyBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle),
            child: Center(
              child: Text(
                '$number',
                style: RapidTextStyles.captionBold
                    .copyWith(color: _pharmacyBlue, fontSize: 12.5),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(description,
                    style: RapidTextStyles.caption.copyWith(height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Any nearby pharmacy" or one of the pharmacies serving the customer.
class _PharmacyChoice extends StatelessWidget {
  const _PharmacyChoice({
    required this.pharmacies,
    required this.selected,
    required this.onSelected,
  });

  final List<PharmacyOption> pharmacies;
  final PharmacyOption? selected;
  final ValueChanged<PharmacyOption?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <PharmacyOption?>[null, ...pharmacies];
    if (selected != null && !pharmacies.any((p) => p.id == selected!.id)) {
      options.add(selected);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: InkWell(
              borderRadius: RapidRadius.brMd,
              onTap: () => onSelected(option),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: RapidRadius.brMd,
                  border: Border.all(
                    color: option?.id == selected?.id
                        ? _pharmacyBlue
                        : RapidColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    PhosphorIcon(
                      option == null
                          ? PhosphorIconsRegular.mapPinArea
                          : PhosphorIconsRegular.storefront,
                      size: 20,
                      color: option?.id == selected?.id
                          ? _pharmacyBlue
                          : RapidColors.inkMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(option?.name ?? l10n.rxAnyNearbyPharmacy,
                              style: RapidTextStyles.bodyMedium
                                  .copyWith(fontSize: 14)),
                          if (option == null)
                            Text(l10n.rxAnyNearbyBody,
                                style: RapidTextStyles.caption
                                    .copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                    if (option?.id == selected?.id)
                      const PhosphorIcon(PhosphorIconsFill.checkCircle,
                          size: 18, color: _pharmacyBlue),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
