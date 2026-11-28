import 'package:flutter/material.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../models/support_ticket.dart';

/// Ticket status pill; the server's label when it sent one.
class SupportStatusChip extends StatelessWidget {
  const SupportStatusChip({super.key, required this.status, this.label});

  final SupportTicketStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (text, color) = switch (status) {
      SupportTicketStatus.open => (l10n.supportStatusOpen, RapidColors.warning),
      SupportTicketStatus.pending => (
          l10n.supportStatusPending,
          RapidColors.primary
        ),
      SupportTicketStatus.resolved => (
          l10n.supportStatusResolved,
          RapidColors.success
        ),
      SupportTicketStatus.closed => (
          l10n.supportStatusClosed,
          RapidColors.inkMuted
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label ?? text,
          style: RapidTextStyles.captionBold
              .copyWith(color: color, fontSize: 11.5)),
    );
  }
}
