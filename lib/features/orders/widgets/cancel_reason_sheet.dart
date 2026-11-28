import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

/// Why the customer is cancelling — the codes match the backend's
/// `App\Enums\CustomerCancelReason`, labels are translated here.
enum CancelReason {
  changedMind('changed_mind'),
  orderedByMistake('ordered_by_mistake'),
  wrongAddress('wrong_address'),
  takingTooLong('taking_too_long'),
  paymentIssue('payment_issue'),
  foundElsewhere('found_elsewhere'),
  other('other');

  const CancelReason(this.code);

  final String code;

  static CancelReason? fromCode(String? code) {
    for (final reason in values) {
      if (reason.code == code) return reason;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
        CancelReason.changedMind => l10n.cancelReasonChangedMind,
        CancelReason.orderedByMistake => l10n.cancelReasonOrderedByMistake,
        CancelReason.wrongAddress => l10n.cancelReasonWrongAddress,
        CancelReason.takingTooLong => l10n.cancelReasonTakingTooLong,
        CancelReason.paymentIssue => l10n.cancelReasonPaymentIssue,
        CancelReason.foundElsewhere => l10n.cancelReasonFoundElsewhere,
        CancelReason.other => l10n.cancelReasonOther,
      };
}

/// What the customer chose in [CancelReasonSheet].
class CancelChoice {
  const CancelChoice(this.reason, this.note);

  final CancelReason reason;
  final String? note;
}

/// Bottom sheet: pick a reason, optionally add a note, confirm. Returns null
/// when the customer keeps the order.
class CancelReasonSheet extends StatefulWidget {
  const CancelReasonSheet({super.key});

  static Future<CancelChoice?> show(BuildContext context) {
    return showModalBottomSheet<CancelChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CancelReasonSheet(),
    );
  }

  @override
  State<CancelReasonSheet> createState() => _CancelReasonSheetState();
}

class _CancelReasonSheetState extends State<CancelReasonSheet> {
  CancelReason? _selected;
  final _note = TextEditingController();
  bool _showNoteError = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final reason = _selected;
    if (reason == null) return;
    final note = _note.text.trim();
    // "Other" on its own says nothing — ask for a few words.
    if (reason == CancelReason.other && note.isEmpty) {
      setState(() => _showNoteError = true);
      return;
    }
    Navigator.of(context).pop(CancelChoice(reason, note.isEmpty ? null : note));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            children: [
              Text(l10n.cancelReasonTitle, style: RapidTextStyles.heading),
              const SizedBox(height: 4),
              Text(l10n.cancelReasonSubtitle, style: RapidTextStyles.caption),
              const SizedBox(height: 14),
              for (final reason in CancelReason.values)
                _ReasonRow(
                  label: reason.label(l10n),
                  selected: _selected == reason,
                  onTap: () => setState(() {
                    _selected = reason;
                    _showNoteError = false;
                  }),
                ),
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                maxLength: 300,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_showNoteError) setState(() => _showNoteError = false);
                },
                decoration: InputDecoration(
                  hintText: l10n.cancelReasonNoteHint,
                  errorText:
                      _showNoteError ? l10n.cancelReasonNoteRequired : null,
                  border:
                      const OutlineInputBorder(borderRadius: RapidRadius.brMd),
                ),
              ),
              const SizedBox(height: 10),
              RapidButton(
                label: l10n.trackingCancelOrder,
                variant: RapidButtonVariant.danger,
                onPressed: _selected == null ? null : _confirm,
              ),
              const SizedBox(height: 6),
              RapidButton(
                label: l10n.trackingKeepIt,
                variant: RapidButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: RapidRadius.brMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          child: Row(
            children: [
              PhosphorIcon(
                selected
                    ? PhosphorIconsFill.radioButton
                    : PhosphorIconsRegular.circle,
                size: 22,
                color: selected ? RapidColors.primary : RapidColors.inkMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: selected
                      ? RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w700)
                      : RapidTextStyles.body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
