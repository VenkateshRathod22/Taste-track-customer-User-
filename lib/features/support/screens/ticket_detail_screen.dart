import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/network/api_exception.dart';
import '../data/support_repository.dart';
import '../models/support_ticket.dart';
import '../widgets/support_status_chip.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// One ticket as a chat: the user's messages and support's replies, a reply
/// box with an optional photo, and close / reopen. Refreshes every
/// [pollInterval] while open (opening it marks replies read).
class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen(
      {super.key, required this.ticketId, this.repository});

  final int ticketId;
  final SupportRepository? repository;

  static const pollInterval = Duration(seconds: 20);

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late final SupportRepository _repo = widget.repository ?? SupportRepository();
  final _reply = TextEditingController();
  final _scroll = ScrollController();
  SupportTicket? _ticket;
  Uint8List? _photo;
  bool _loading = false;
  bool _failed = false;
  bool _sending = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(TicketDetailScreen.pollInterval, (_) => _refresh());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _reply.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final ticket = await _repo.ticket(widget.ticketId);
      if (!mounted) return;
      final grew = (ticket.messages.length) != (_ticket?.messages.length ?? -1);
      setState(() {
        _ticket = ticket;
        _failed = false;
      });
      if (grew) _toBottom();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final text = _reply.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final paths = <String>[];
      if (_photo != null) paths.add(await _repo.uploadPhoto(_photo!));
      final ticket =
          await _repo.reply(widget.ticketId, text, attachments: paths);
      if (!mounted) return;
      _reply.clear();
      setState(() {
        _ticket = ticket;
        _photo = null;
      });
      _toBottom();
    } on ApiException catch (e) {
      RapidToast.error(
          e.message.isNotEmpty ? e.message : l10n.supportSendFailed);
    } catch (_) {
      RapidToast.error(l10n.supportSendFailed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _close() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.supportCloseConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.supportClose)),
        ],
      ),
    );
    if (confirmed != true) return;
    await _act(() => _repo.close(widget.ticketId));
  }

  Future<void> _act(Future<SupportTicket> Function() action) async {
    final l10n = context.l10n;
    try {
      final ticket = await action();
      if (mounted) setState(() => _ticket = ticket);
    } on ApiException catch (e) {
      RapidToast.error(
          e.message.isNotEmpty ? e.message : l10n.supportSendFailed);
    } catch (_) {
      RapidToast.error(l10n.supportSendFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticket = _ticket;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(
        title: ticket?.number ?? l10n.supportTicketsTitle,
        actions: [
          if (ticket != null && ticket.canClose)
            TextButton(onPressed: _close, child: Text(l10n.supportClose)),
          if (ticket != null && ticket.canReopen)
            TextButton(
                onPressed: () => _act(() => _repo.reopen(widget.ticketId)),
                child: Text(l10n.supportReopen)),
        ],
      ),
      body: SafeArea(
        child: ticket == null
            ? Center(
                child: _failed
                    ? LoadErrorPage(onRetry: _refresh)
                    : const ChatShimmer(),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ticket.subject,
                                  style: RapidTextStyles.bodyMedium
                                      .copyWith(fontWeight: FontWeight.w800)),
                              if (ticket.context.isNotEmpty)
                                Text(ticket.context,
                                    style: RapidTextStyles.caption),
                            ],
                          ),
                        ),
                        SupportStatusChip(
                            status: ticket.status, label: ticket.statusLabel),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: RapidColors.border),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: ticket.messages.length,
                        itemBuilder: (context, index) =>
                            _Bubble(message: ticket.messages[index]),
                      ),
                    ),
                  ),
                  if (ticket.canReply)
                    _Composer(
                      controller: _reply,
                      photo: _photo,
                      sending: _sending,
                      onPickPhoto: _pickPhoto,
                      onRemovePhoto: () => setState(() => _photo = null),
                      onSend: _send,
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      color: RapidColors.surface2,
                      child: Text(l10n.supportClosedNote,
                          textAlign: TextAlign.center,
                          style: RapidTextStyles.caption),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = message.fromMe;
    final at = message.createdAt;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mine ? RapidColors.primary : RapidColors.surface2,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(16),
            topEnd: const Radius.circular(16),
            bottomStart: Radius.circular(mine ? 16 : 4),
            bottomEnd: Radius.circular(mine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                mine
                    ? l10n.supportYou
                    : (message.authorName ?? l10n.supportAgent),
                style: RapidTextStyles.captionBold.copyWith(
                    color: mine ? Colors.white70 : RapidColors.inkMuted,
                    fontSize: 11.5)),
            const SizedBox(height: 2),
            Text(message.body,
                style: RapidTextStyles.body
                    .copyWith(color: mine ? Colors.white : RapidColors.ink)),
            for (final url in message.attachments) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: RapidRadius.brMd,
                child: Image.network(url,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
            ],
            if (at != null) ...[
              const SizedBox(height: 4),
              Text(
                '${MaterialLocalizations.of(context).formatShortDate(at)} '
                '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(at))}',
                style: RapidTextStyles.caption.copyWith(
                    fontSize: 10.5,
                    color: mine ? Colors.white60 : RapidColors.inkMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.photo,
    required this.sending,
    required this.onPickPhoto,
    required this.onRemovePhoto,
    required this.onSend,
  });

  final TextEditingController controller;
  final Uint8List? photo;
  final bool sending;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
          color: RapidColors.surface,
          border: Border(top: BorderSide(color: RapidColors.border))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photo != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: RapidRadius.brMd,
                      child: Image.memory(photo!,
                          width: 64, height: 64, fit: BoxFit.cover),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Semantics(
                        button: true,
                        label: l10n.supportRemovePhoto,
                        child: GestureDetector(
                          onTap: onRemovePhoto,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                                color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Icons.close,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              IconButton(
                tooltip: l10n.supportAddPhoto,
                onPressed: sending ? null : onPickPhoto,
                icon: PhosphorIcon(PhosphorIconsRegular.camera,
                    color: RapidColors.ink),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 4000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.supportReplyHint,
                    counterText: '',
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22)),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: l10n.supportSend,
                onPressed: sending ? null : onSend,
                icon: sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : PhosphorIcon(PhosphorIconsFill.paperPlaneRight,
                        color: RapidColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
