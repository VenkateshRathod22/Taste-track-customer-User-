import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/notifications/notification_service.dart';
import '../data/inbox_controller.dart';
import '../data/inbox_models.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// Customer inbox: every order update the backend pushed, kept after the
/// system tray is cleared. Tapping one opens what it is about (see
/// [NotificationTarget]): order updates → tracking, prescriptions → the
/// prescription.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  InboxController get _inbox => Get.find<InboxController>();

  @override
  void initState() {
    super.initState();
    _inbox.load();
  }

  void _open(InboxNotification item) {
    _inbox.markRead(item);
    item.toTarget().open();
  }

  /// Pull-to-refresh. A failed refresh keeps the rows already shown but
  /// says so, rather than silently pretending the list is current.
  Future<void> _refresh() async {
    await _inbox.load();
    if (!mounted || !_inbox.loadFailed.value || _inbox.items.isEmpty) return;
    RapidToast.error(context.l10n.notificationsRefreshFailed);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 300) _inbox.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(
        title: l10n.notificationsTitle,
        actions: [
          Obx(() => _inbox.unreadNotifications.value == 0
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: _inbox.markAllRead,
                  child: Text(
                    l10n.notificationsMarkAllRead,
                    style: RapidTextStyles.captionBold
                        .copyWith(color: RapidColors.accentStrong),
                  ),
                )),
        ],
      ),
      body: Obx(() {
        final items = _inbox.items;
        if (_inbox.isLoading.value && items.isEmpty) {
          return const ListShimmer(
              leading: ShimmerLeading.circle,
              leadingSize: 40,
              lines: 3,
              cards: false,
              itemCount: 8);
        }
        if (items.isEmpty) {
          return _Empty(
            title: l10n.notificationsEmptyTitle,
            body: l10n.notificationsEmptyBody,
            onRetry: _inbox.loadFailed.value ? _inbox.load : null,
            onRefresh: _inbox.load,
          );
        }
        final loadingMore = _inbox.isLoadingMore.value;
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length + (loadingMore ? 1 : 0),
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: RapidColors.border),
              itemBuilder: (context, i) {
                if (i >= items.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  );
                }
                return _Row(item: items[i], onTap: () => _open(items[i]));
              },
            ),
          ),
        );
      }),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.onTap});

  final InboxNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = item.createdAt == null
        ? ''
        : DateFormat.MMMd(locale).add_jm().format(item.createdAt!.toLocal());

    return InkWell(
      onTap: onTap,
      child: Container(
        color:
            item.isRead ? null : RapidColors.accentSoft.withValues(alpha: 0.4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(notificationIconFor(item.kind),
                    size: 18, color: RapidColors.ink),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontWeight:
                          item.isRead ? FontWeight.w600 : FontWeight.w800,
                    ),
                  ),
                  if (item.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(item.body, style: RapidTextStyles.caption),
                  ],
                  // Campaign picture; a broken link just leaves it out.
                  if (item.imageUrl != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 2,
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                  if (when.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      [if (item.orderNumber != null) item.orderNumber!, when]
                          .join(' · '),
                      style: RapidTextStyles.micro
                          .copyWith(color: RapidColors.inkMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (!item.isRead)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 6),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: RapidColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Icon for an inbox row by its `kind` (order_status, prescription_quoted,
/// chat_message, wallet_*…). Unknown kinds get the bell.
@visibleForTesting
IconData notificationIconFor(String kind) {
  final k = kind.toLowerCase();
  if (k.startsWith('prescription')) return PhosphorIconsRegular.pill;
  if (k.startsWith('consultation') || k.contains('doctor')) {
    return PhosphorIconsRegular.stethoscope;
  }
  if (k.startsWith('lab')) return PhosphorIconsRegular.flask;
  if (k.startsWith('chat') || (k.contains('message') && k != 'admin_message')) {
    return PhosphorIconsRegular.chatCircle;
  }
  if (k.startsWith('wallet') || k.contains('refund') || k.contains('payment')) {
    return PhosphorIconsRegular.wallet;
  }
  if (k.startsWith('promo') || k.contains('offer') || k.contains('coupon')) {
    return PhosphorIconsRegular.tag;
  }
  if (k.startsWith('parcel')) return PhosphorIconsRegular.truck;
  if (k.contains('rider')) return PhosphorIconsRegular.moped;
  if (k.startsWith('order')) return PhosphorIconsRegular.package;
  if (k == 'admin_message' || k.contains('announcement')) {
    return PhosphorIconsRegular.megaphone;
  }
  return PhosphorIconsRegular.bellSimple;
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.title,
    required this.body,
    required this.onRefresh,
    this.onRetry,
  });

  final String title;
  final String body;
  final Future<void> Function() onRefresh;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    // Scrollable so the empty and failed states can be pulled to refresh.
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: _content(context)),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final retry = onRetry;
    if (retry != null) return LoadErrorPage(onRetry: retry);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(PhosphorIconsRegular.bellSimple,
                size: 44, color: RapidColors.inkMuted),
            const SizedBox(height: 12),
            Text(title,
                style: RapidTextStyles.heading, textAlign: TextAlign.center),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(body,
                  style: RapidTextStyles.body
                      .copyWith(color: RapidColors.inkMuted),
                  textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
