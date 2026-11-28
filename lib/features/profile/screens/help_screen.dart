import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/config/legal_links.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/support/launch.dart';
import '../../support/data/support_repository.dart';
import '../../support/models/support_ticket.dart';
import '../../support/screens/new_ticket_screen.dart';
import '../../support/screens/support_tickets_screen.dart';
import '../../support/screens/ticket_detail_screen.dart';
import '../../home/widgets/module_back_bar.dart';

/// Support contacts come from the operator's site config via `/api/bootstrap`;
/// a contact that isn't configured is simply not offered. Opened from an
/// order (`arguments: {'orderNumber': …}`), every contact carries that order
/// number so support knows what it's about.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key, String? orderNumber, int? orderId})
      : _orderNumber = orderNumber,
        _orderId = orderId;

  /// Reads the route's arguments once, when the route is built —
  /// `Get.arguments` follows whatever route is on top, so a rebuild under a
  /// ticket screen must not re-read it.
  factory HelpScreen.fromRoute() {
    final args = Get.arguments;
    String? number;
    if (args is Map && args['orderNumber'] is String) {
      final trimmed = (args['orderNumber'] as String).trim();
      number = trimmed.isEmpty ? null : trimmed;
    }
    return HelpScreen(
      orderNumber: number,
      orderId:
          args is Map && args['orderId'] is int ? args['orderId'] as int : null,
    );
  }

  final String? _orderNumber;
  final int? _orderId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final branding = Get.find<AppConfigController>().branding;
    final phone = branding.supportPhone;
    final email = branding.supportEmail;
    final whatsapp = branding.supportWhatsapp;
    final orderNumber = _orderNumber;

    final topics = [
      (l10n.helpQWhere, l10n.helpAWhere),
      (l10n.helpQCancel, l10n.helpACancel),
      (l10n.helpQRefund, l10n.helpARefund),
      (l10n.helpQSnap, l10n.helpASnap),
      (l10n.helpQWallet, l10n.helpAWallet),
    ];

    final contacts = <Widget>[
      if (phone != null)
        _Tile(
          icon: PhosphorIconsFill.phone,
          label: l10n.helpCallUs,
          subtitle: phone,
          accent: true,
          onTap: () => launchContact(telUri(phone),
              failureMessage: l10n.helpCannotOpen(phone)),
        ),
      if (email != null)
        _Tile(
          icon: PhosphorIconsFill.envelopeSimple,
          label: l10n.helpEmailUs,
          subtitle: email,
          accent: phone == null,
          onTap: () => launchContact(
              mailUri(email,
                  subject: orderNumber == null
                      ? branding.siteTitle
                      : '${branding.siteTitle} — ${l10n.helpOrderSubject(orderNumber)}'),
              failureMessage: l10n.helpCannotOpen(email)),
        ),
      if (whatsapp != null)
        _Tile(
          icon: PhosphorIconsFill.whatsappLogo,
          label: l10n.helpWhatsApp,
          subtitle: l10n.helpWhatsAppSubtitle,
          accent: phone == null && email == null,
          onTap: () => _openWhatsApp(
            whatsappUri(whatsapp,
                text: orderNumber == null
                    ? null
                    : l10n.helpOrderMessage(orderNumber)),
            l10n.helpCannotOpen(whatsapp),
          ),
        ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          children: [
            ModuleBackBar(title: l10n.helpTitle, padding: EdgeInsets.zero),
            const SizedBox(height: 16),
            if (orderNumber != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: RapidColors.accentSoft,
                  borderRadius: RapidRadius.brLg,
                ),
                child: Row(
                  children: [
                    PhosphorIcon(PhosphorIconsRegular.package,
                        size: 22, color: RapidColors.ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.helpOrderContextTitle(orderNumber),
                              style: RapidTextStyles.bodyMedium
                                  .copyWith(fontWeight: FontWeight.w700)),
                          Text(l10n.helpOrderContextBody,
                              style: RapidTextStyles.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            // In-app support tickets (docs/DISPATCH_PARCELS_SUPPORT.md).
            _TicketsCard(orderId: _orderId, orderNumber: orderNumber),
            const SizedBox(height: 14),
            if (contacts.isEmpty)
              Text(l10n.helpNoContacts,
                  style: RapidTextStyles.body
                      .copyWith(color: RapidColors.inkMuted))
            else ...[
              Row(
                children: [
                  for (var i = 0; i < contacts.length && i < 2; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: contacts[i]),
                  ],
                ],
              ),
              if (contacts.length > 2) ...[
                const SizedBox(height: 10),
                contacts[2],
              ],
            ],
            const SizedBox(height: 20),
            Text(l10n.helpTopicsTitle,
                style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
            const SizedBox(height: 6),
            for (final (question, answer) in topics)
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: Container(
                  decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: RapidColors.border))),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding:
                        const EdgeInsetsDirectional.only(start: 30, bottom: 14),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    leading: PhosphorIcon(PhosphorIconsRegular.question,
                        size: 18, color: RapidColors.ink),
                    title: Text(question, style: RapidTextStyles.body),
                    iconColor: RapidColors.inkMuted,
                    collapsedIconColor: RapidColors.inkMuted,
                    children: [
                      Text(answer,
                          style: RapidTextStyles.body
                              .copyWith(color: RapidColors.inkMuted)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Text(l10n.helpPoliciesTitle,
                style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
            const SizedBox(height: 4),
            for (final (icon, label, slug) in [
              (
                PhosphorIconsRegular.arrowCounterClockwise,
                l10n.helpRefundPolicy,
                LegalLinks.refunds
              ),
              (
                PhosphorIconsRegular.fileText,
                l10n.settingsTerms,
                LegalLinks.terms
              ),
              (
                PhosphorIconsRegular.shieldCheck,
                l10n.settingsPrivacy,
                LegalLinks.privacy
              ),
              (
                PhosphorIconsRegular.cookie,
                l10n.helpCookiePolicy,
                LegalLinks.cookies
              ),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PhosphorIcon(icon, size: 18, color: RapidColors.ink),
                title: Text(label, style: RapidTextStyles.body),
                trailing: PhosphorIcon(context.forwardCaret,
                    size: 14, color: RapidColors.inkMuted),
                onTap: () => LegalLinks.open(slug),
              ),
            if (orderNumber == null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: RapidColors.surface, borderRadius: RapidRadius.brLg),
                child: Column(
                  children: [
                    Text(l10n.helpOrderTitle,
                        style: RapidTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(l10n.helpOrderBody,
                        textAlign: TextAlign.center,
                        style: RapidTextStyles.body
                            .copyWith(color: RapidColors.inkMuted)),
                    const SizedBox(height: 10),
                    RapidButton(
                      label: l10n.helpOrderButton,
                      expand: false,
                      icon: const PhosphorIcon(PhosphorIconsRegular.package),
                      onPressed: () => AppNav.toNamed(AppRoutes.profileOrders),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// WhatsApp opens outside the app (its own app, else the browser).
  Future<void> _openWhatsApp(Uri uri, String failureMessage) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened) {
      RapidToast.error(failureMessage);
    }
  }
}

/// "Write to us" (opens a ticket, about this order when there is one) and
/// "My support requests" with an unread hint.
class _TicketsCard extends StatefulWidget {
  const _TicketsCard({this.orderId, this.orderNumber});

  final int? orderId;
  final String? orderNumber;

  @override
  State<_TicketsCard> createState() => _TicketsCardState();
}

class _TicketsCardState extends State<_TicketsCard> {
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _loadUnread();
  }

  Future<void> _loadUnread() async {
    try {
      final count = await SupportRepository().unreadCount();
      if (mounted) setState(() => _unread = count);
    } catch (_) {
      // The badge is a nicety; the list shows the truth.
    }
  }

  Future<void> _write() async {
    final created = await Get.to<SupportTicket>(() => NewTicketScreen(
          orderId: widget.orderId,
          orderNumber: widget.orderNumber,
        ));
    if (created != null) {
      await Get.to(() => TicketDetailScreen(ticketId: created.id));
    }
    _loadUnread();
  }

  Future<void> _list() async {
    await Get.to(() => const SupportTicketsScreen());
    _loadUnread();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        children: [
          ListTile(
            leading: PhosphorIcon(PhosphorIconsRegular.chatCircleText,
                color: RapidColors.ink),
            title: Text(l10n.helpWriteToUs,
                style: RapidTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w700)),
            subtitle:
                Text(l10n.helpWriteToUsBody, style: RapidTextStyles.caption),
            trailing: PhosphorIcon(context.forwardCaret,
                size: 14, color: RapidColors.inkMuted),
            onTap: _write,
          ),
          Divider(height: 1, color: RapidColors.border),
          ListTile(
            leading: PhosphorIcon(PhosphorIconsRegular.lifebuoy,
                color: RapidColors.ink),
            title: Text(l10n.helpMyTickets, style: RapidTextStyles.bodyMedium),
            subtitle: Text(
                _unread > 0
                    ? l10n.helpUnreadReplies(_unread)
                    : l10n.helpMyTicketsBody,
                style: RapidTextStyles.caption
                    .copyWith(color: _unread > 0 ? RapidColors.danger : null)),
            trailing: PhosphorIcon(context.forwardCaret,
                size: 14, color: RapidColors.inkMuted),
            onTap: _list,
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent ? RapidColors.primary : RapidColors.surface,
      borderRadius: RapidRadius.brLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: RapidRadius.brLg,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: RapidRadius.brLg,
            border: accent ? null : Border.all(color: RapidColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent ? RapidColors.accent : RapidColors.accentSoft,
                  borderRadius: RapidRadius.brMd,
                ),
                child: PhosphorIcon(icon,
                    size: 18,
                    color: accent ? RapidColors.onAccent : RapidColors.ink),
              ),
              const SizedBox(height: 8),
              Text(label,
                  style: RapidTextStyles.captionBold.copyWith(
                      color: accent ? Colors.white : RapidColors.ink)),
              Text(subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.caption.copyWith(
                      color: accent ? Colors.white70 : RapidColors.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
