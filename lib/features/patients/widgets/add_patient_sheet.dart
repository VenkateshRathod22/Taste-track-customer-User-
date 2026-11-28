import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/patient_controller.dart';
import '../models/patient.dart';

/// Adds a family member, or edits one ([patient]) — rename, change the
/// relation or remove them.
class AddPatientSheet extends StatefulWidget {
  const AddPatientSheet({super.key, this.patient});

  /// The member being edited; null adds a new one.
  final Patient? patient;

  static Future<void> show({Patient? patient}) {
    return Get.bottomSheet(
      AddPatientSheet(patient: patient),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<AddPatientSheet> createState() => _AddPatientSheetState();
}

class _AddPatientSheetState extends State<AddPatientSheet> {
  late final _nameController =
      TextEditingController(text: widget.patient?.name ?? '');
  late String _relation = _relations.contains(widget.patient?.relation)
      ? widget.patient!.relation!
      : (widget.patient == null ? 'spouse' : 'other');

  bool get _editing => widget.patient != null;
  bool _isSaving = false;
  String? _error;

  static const _relations = ['spouse', 'child', 'parent', 'other'];

  static String _relationLabel(AppLocalizations l10n, String key) =>
      switch (key) {
        'spouse' => l10n.patientRelationSpouse,
        'child' => l10n.patientRelationChild,
        'parent' => l10n.patientRelationParent,
        _ => l10n.patientRelationOther,
      };

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _isSaving) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });
    final controller = Get.find<PatientController>();
    final String? error;
    if (_editing) {
      error = await controller.updateMember(widget.patient!,
          name: name, relation: _relation);
    } else {
      error =
          (await controller.addMember(name: name, relation: _relation)).error;
    }
    // The sheet may have been dismissed while the request was in flight.
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }

  Future<void> _remove() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final error =
        await Get.find<PatientController>().removeMember(widget.patient!);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = context.l10n;

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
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
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                        _editing ? l10n.patientEditTitle : l10n.patientAddTitle,
                        style: RapidTextStyles.heading.copyWith(fontSize: 20)),
                  ),
                  RapidIconButton(
                      subtle: true,
                      icon: const PhosphorIcon(PhosphorIconsRegular.x),
                      onTap: Get.back),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.patientName, style: RapidTextStyles.captionBold),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: l10n.patientNameHint,
                  counterText: '',
                ),
                maxLength: 120,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 16),
              Text(l10n.patientRelation, style: RapidTextStyles.captionBold),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _relations.map((entry) {
                  final isSelected = _relation == entry;
                  return GestureDetector(
                    onTap: () => setState(() => _relation = entry),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? RapidColors.primary.withValues(alpha: 0.08)
                            : RapidColors.surface2,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: isSelected
                                ? RapidColors.primary
                                : Colors.transparent),
                      ),
                      child: Text(
                        _relationLabel(l10n, entry),
                        style: RapidTextStyles.bodyMedium.copyWith(
                          fontSize: 13,
                          color: isSelected
                              ? RapidColors.primary
                              : RapidColors.ink,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger),
                ),
              ],
              const SizedBox(height: 20),
              RapidButton(
                label: _isSaving
                    ? l10n.commonSaving
                    : (_editing ? l10n.patientSave : l10n.patientAddMember),
                loading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
              if (_editing) ...[
                const SizedBox(height: 8),
                RapidButton(
                  label: l10n.patientRemove,
                  variant: RapidButtonVariant.ghost,
                  onPressed: _isSaving ? null : _remove,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
