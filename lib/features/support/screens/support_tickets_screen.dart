import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../data/support_repository.dart';
import '../models/support_ticket.dart';
import '../widgets/support_status_chip.dart';
import 'new_ticket_screen.dart';
import 'ticket_detail_screen.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// "My support requests": the user's tickets, newest activity first, with
/// an unread dot when support replied.
class SupportTicketsScreen extends StatefulWidget {
  const SupportTicketsScreen({super.key, this.repository});

  final SupportRepository? repository;

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen> {
  late final SupportRepository _repo = widget.repository ?? SupportRepository();
  final _tickets = <SupportTicket>[];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final page = reset ? 1 : _page + 1;
      final result = await _repo.tickets(page: page);
      if (!mounted) return;
      setState(() {
        if (reset) _tickets.clear();
        _tickets.addAll(result.tickets);
        _page = result.page;
        _hasMore = result.hasMore;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(SupportTicket ticket) async {
    await Get.to(
        () => TicketDetailScreen(ticketId: ticket.id, repository: _repo));
    if (mounted) _load(reset: true);
  }

  Future<void> _new() async {
    final created =
        await Get.to<SupportTicket>(() => NewTicketScreen(repository: _repo));
    if (!mounted) return;
    await _load(reset: true);
    if (created != null) _open(created);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.supportTicketsTitle),
      floatingActionButton: _tickets.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _new,
              backgroundColor: RapidColors.primary,
              icon: const PhosphorIcon(PhosphorIconsBold.plus,
                  color: Colors.white),
              label: Text(l10n.supportNewTicket,
                  style:
                      RapidTextStyles.bodyMedium.copyWith(color: Colors.white)),
            ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _load(reset: true),
          child: _body(l10n),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_tickets.isEmpty && _loading) {
      return const ListShimmer(
          leading: ShimmerLeading.none, lines: 3, trailing: true);
    }
    if (_tickets.isEmpty && _failed) {
      return ListView(
        children: [
          const SizedBox(height: 48),
          LoadErrorPage(onRetry: () => _load(reset: true)),
        ],
      );
    }
    if (_tickets.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          PhosphorIcon(PhosphorIconsRegular.lifebuoy,
              size: 48, color: RapidColors.inkMuted),
          const SizedBox(height: 12),
          Text(l10n.supportTicketsEmptyTitle,
              textAlign: TextAlign.center, style: RapidTextStyles.heading),
          const SizedBox(height: 6),
          Text(l10n.supportTicketsEmptyBody,
              textAlign: TextAlign.center,
              style:
                  RapidTextStyles.body.copyWith(color: RapidColors.inkMuted)),
          const SizedBox(height: 16),
          RapidButton(label: l10n.supportNewTicket, onPressed: _new),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: _tickets.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= _tickets.length) {
          if (!_loading) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _load());
          }
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final ticket = _tickets[index];
        return _TicketTile(ticket: ticket, onTap: () => _open(ticket));
      },
    );
  }
}

class _TicketTile extends StatelessWidget {
  const _TicketTile({required this.ticket, required this.onTap});

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = ticket.lastMessageAt ?? ticket.createdAt;
    return Material(
      color: RapidColors.surface2,
      borderRadius: RapidRadius.brLg,
      child: InkWell(
        borderRadius: RapidRadius.brLg,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (ticket.unread) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: RapidColors.danger,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(ticket.subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RapidTextStyles.bodyMedium.copyWith(
                                  fontWeight: ticket.unread
                                      ? FontWeight.w800
                                      : FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        ticket.number,
                        if (ticket.context.isNotEmpty) ticket.context,
                        if (at != null)
                          MaterialLocalizations.of(context).formatShortDate(at),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SupportStatusChip(
                  status: ticket.status, label: ticket.statusLabel),
            ],
          ),
        ),
      ),
    );
  }
}
