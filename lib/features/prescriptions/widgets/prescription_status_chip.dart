import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

/// Localised name for a prescription status key. The server's own
/// `status_label` is English-only, so it is used only for unknown keys.
String prescriptionStatusLabel(
  AppLocalizations l10n,
  String status, {
  String fallback = '',
}) {
  return switch (status) {
    'pending_review' ||
    'submitted' ||
    'under_review' =>
      l10n.rxStatusPendingReview,
    'quoted' => l10n.rxStatusQuoted,
    'approved' => l10n.rxStatusApprovedReusable,
    'rejected' => l10n.rxStatusRejected,
    'expired' => l10n.rxStatusExpired,
    _ => fallback.isNotEmpty ? fallback : status,
  };
}

/// Small coloured pill showing where a prescription is.
class PrescriptionStatusChip extends StatelessWidget {
  const PrescriptionStatusChip({
    super.key,
    required this.status,
    this.fallbackLabel = '',
  });

  final String status;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      'quoted' => (RapidColors.warning, RapidColors.warningSoft),
      'approved' => (RapidColors.success, RapidColors.successSoft),
      'rejected' || 'expired' => (RapidColors.danger, RapidColors.dangerSoft),
      _ => (RapidColors.inkMuted, RapidColors.surface2),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        prescriptionStatusLabel(context.l10n, status, fallback: fallbackLabel),
        style: RapidTextStyles.captionBold.copyWith(fontSize: 11.5, color: fg),
      ),
    );
  }
}
