import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/patient_controller.dart';
import 'add_patient_sheet.dart';

/// "Who is this for?" pill row — Myself / [family member] / + Add member.
/// Shared verbatim between the Rx-upload screen and doctor booking.
class PatientPickerRow extends StatelessWidget {
  const PatientPickerRow(
      {super.key, this.accentColor = const Color(0xFF2563EB)});

  final Color accentColor;

  PatientController get _controller => Get.find<PatientController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final patients = _controller.patients;
      final selected = _controller.selected.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final patient in patients) ...[
              _PatientPill(
                label:
                    patient.isSelf ? context.l10n.patientMyself : patient.name,
                icon: patient.isSelf
                    ? PhosphorIconsFill.user
                    : PhosphorIconsRegular.user,
                isSelected: selected?.id == patient.id,
                accentColor: accentColor,
                onTap: () => _controller.select(patient),
                // Family members: long-press to rename or remove.
                onLongPress: patient.isSelf
                    ? null
                    : () => AddPatientSheet.show(patient: patient),
              ),
              const SizedBox(width: 8),
            ],
            _PatientPill(
              label: context.l10n.patientAddMember,
              icon: PhosphorIconsBold.plus,
              isSelected: false,
              accentColor: accentColor,
              onTap: () => AddPatientSheet.show(),
            ),
          ],
        ),
      );
    });
  }
}

class _PatientPill extends StatelessWidget {
  const _PatientPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
    this.onLongPress,
  });

  final VoidCallback? onLongPress;
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.08)
              : RapidColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? accentColor : RapidColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon,
                size: 16,
                color: isSelected ? accentColor : RapidColors.inkMuted),
            const SizedBox(width: 7),
            Text(
              label,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontSize: 14,
                color: isSelected ? accentColor : RapidColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
