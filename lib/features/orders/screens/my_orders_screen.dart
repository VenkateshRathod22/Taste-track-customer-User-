import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../widgets/inline_rate_prompt.dart';
import '../../../core/auth/auth_gate.dart';
import '../../account/widgets/guest_sign_in_card.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/orders/models/order_models.dart';
import '../controllers/my_orders_controller.dart';
import '../widgets/order_module_style.dart';
import '../widgets/cancel_reason_sheet.dart';
import '../widgets/order_gateway_picker.dart';
import '../widgets/order_payment_chip.dart';
import '../widgets/order_status_indicators.dart';
import '../../home/widgets/page_shimmers.dart';

/// Current locale for intl formatting — Arabic month names, its own clock.
String? get _locale => Get.locale?.toLanguageTag();

/// Matches the tracking screen's clock format — 7:45 PM in English.
String _formatClock(DateTime at) => DateFormat.jm(_locale).format(at.toLocal());

/// "Aug 8" — the past row's date.
String _formatDay(DateTime at) => DateFormat.MMMd(_locale).format(at.toLocal());

/// Fallback when an order carries no store name: the operator's own brand.
String get _fallbackStoreName => AppConfigController.currentSiteTitle;

/// Status palette from the design: amber while unconfirmed, blue once the
/// store has it, green once it is moving.
const _amber = Color(0xFFF59E0B);
const _amberInk = Color(0xFFB45309);
const _blue = Color(0xFF2563EB);
const _green = Color(0xFF16A34A);

class MyOrdersScreen extends GetView<MyOrdersController> {
  const MyOrdersScreen({super.key, this.controllerTag, this.embedded = false});

  /// [MyOrdersController.tabTag] for the shell's Orders tab; null for the
  /// "My orders" route.
  final String? controllerTag;

  /// Shown as a shell tab: no back button.
  final bool embedded;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The header paints behind the status bar, so match its icons to it.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: RapidColors.surface2,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            Expanded(
              child: SafeArea(
                top: false,
                child: Obx(() {
                  final loading = controller.isLoading.value;
                  // Guest mode: orders need an account. Signing in reloads
                  // the list, which rebuilds this.
                  if (!AuthGate.signedIn) {
                    return ListView(
                      padding: const EdgeInsets.only(top: 16),
                      children: [
                        GuestSignInCard(
                          icon: PhosphorIconsRegular.receipt,
                          title: l10n.guestOrdersTitle,
                          body: l10n.guestOrdersBody,
                        ),
                      ],
                    );
                  }
                  if (loading && controller.orders.isEmpty) {
                    return const ListShimmer(
                        lines: 3, trailing: true, footer: true);
                  }

                  if (controller.error.value.isNotEmpty &&
                      controller.orders.isEmpty) {
                    return LoadErrorPage(onRetry: controller.load);
                  }

                  final loadingMore = controller.isLoadingMore.value;
                  // Read so the cards re-render as the countdown ticks and
                  // while a payment / receipt runs.
                  controller.clock.value;
                  final now = DateTime.now();
                  final payingId = controller.payingOrderId.value;
                  final receiptId = controller.receiptOrderId.value;
                  return NotificationListener<ScrollNotification>(
                    // Either tab nearing its end pulls the next page; both
                    // tabs are views of the same paged history.
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.vertical &&
                          notification.metrics.extentAfter < 300) {
                        controller.loadMore();
                      }
                      return false;
                    },
                    child: TabBarView(
                      controller: controller.tabController,
                      children: [
                        _ActiveList(
                          orders: controller.active,
                          onRefresh: controller.load,
                          loadingMore: loadingMore,
                          emptyTitle: l10n.ordersEmptyActiveTitle,
                          emptySubtitle: l10n.ordersEmptyActiveBody,
                          onRated: controller.load,
                          now: now,
                          payingId: payingId,
                          onPayNow: (order) =>
                              _payNow(context, controller, order),
                        ),
                        _CompletedList(
                          orders: controller.completed,
                          onRefresh: controller.load,
                          onReorder: controller.reorder,
                          loadingMore: loadingMore,
                          onRated: controller.load,
                          receiptId: receiptId,
                          receiptOrderId: controller.receiptOrderId,
                          onShareReceipt: (order) =>
                              _shareReceipt(context, controller, order),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // White runs to the very top: the SafeArea sits inside the coloured box,
    // so the status bar area is painted rather than left as page background.
    return Container(
      color: RapidColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 14),
                child: Row(
                  children: [
                    if (!embedded) ...[
                      GestureDetector(
                        onTap: AppNav.back,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: RapidColors.surface,
                            border: Border.all(color: RapidColors.border),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              context.isRtl
                                  ? PhosphorIconsBold.arrowRight
                                  : PhosphorIconsBold.arrowLeft,
                              size: 20,
                              color: RapidColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                    ],
                    Text(
                      context.l10n.profileMyOrders,
                      style: RapidTextStyles.heading.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.44,
                      ),
                    ),
                  ],
                ),
              ),
              _buildTabs(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final activeCount = controller.active.length;

      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: RapidColors.border)),
        ),
        child: Row(
          children: [
            for (final tab in OrderTab.values) ...[
              if (tab.index > 0) const SizedBox(width: 26),
              _OrdersTab(
                // "Past", not "Completed": cancelled orders live here too.
                label: switch (tab) {
                  OrderTab.active => l10n.ordersTabActive,
                  OrderTab.past => l10n.ordersTabPast,
                },
                count: tab == OrderTab.active ? activeCount : null,
                selected: controller.tabIndex.value == tab.index,
                onTap: () => controller.selectTab(tab.index),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(2, 0, 2, 13),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? RapidColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontSize: 15.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                color: selected ? RapidColors.ink : RapidColors.inkMuted,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? RapidColors.primary : RapidColors.surface2,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: RapidTextStyles.micro.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                    color:
                        selected ? RapidColors.onPrimary : RapidColors.inkMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActiveList extends StatelessWidget {
  const _ActiveList({
    required this.orders,
    required this.onRefresh,
    required this.loadingMore,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRated,
    required this.now,
    required this.payingId,
    required this.onPayNow,
  });

  final List<CustomerOrder> orders;
  final Future<void> Function() onRefresh;
  final bool loadingMore;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function() onRated;
  final DateTime now;
  final int? payingId;
  final void Function(CustomerOrder) onPayNow;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return _EmptyState(
        onRefresh: onRefresh,
        icon: PhosphorIconsRegular.package,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        itemCount: orders.length + (loadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) => i >= orders.length
            ? const _LoadingMore()
            : _ActiveOrderCard(
                order: orders[i],
                now: now,
                paying: payingId == orders[i].id,
                onPayNow: () => onPayNow(orders[i]),
              ),
      ),
    );
  }
}

class _LoadingMore extends StatelessWidget {
  const _LoadingMore();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
}

class _CompletedList extends StatelessWidget {
  const _CompletedList({
    required this.orders,
    required this.onRefresh,
    required this.onReorder,
    required this.loadingMore,
    required this.onRated,
    required this.receiptId,
    required this.receiptOrderId,
    required this.onShareReceipt,
  });

  final RxnInt receiptOrderId;
  final List<CustomerOrder> orders;
  final Future<void> Function() onRefresh;
  final void Function(CustomerOrder) onReorder;
  final bool loadingMore;
  final Future<void> Function() onRated;
  final int? receiptId;
  final void Function(CustomerOrder) onShareReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (orders.isEmpty) {
      return _EmptyState(
        onRefresh: onRefresh,
        icon: PhosphorIconsRegular.receipt,
        title: l10n.ordersEmptyPastTitle,
        subtitle: l10n.ordersEmptyPastBody,
      );
    }

    // "This week" / "Earlier" grouping, in the order the API returned.
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final recent = <CustomerOrder>[];
    final earlier = <CustomerOrder>[];
    for (final order in orders) {
      final at = order.deliveredAt ?? order.placedAt;
      (at != null && at.isAfter(cutoff) ? recent : earlier).add(order);
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          if (recent.isNotEmpty) ...[
            _DayLabel(l10n.ordersThisWeek),
            for (final order in recent) ...[
              _CompletedOrderCard(
                  order: order,
                  onReorder: () => onReorder(order),
                  onRated: onRated,
                  receiptBusy: receiptId == order.id,
                  receiptOrderId: receiptOrderId,
                  onShareReceipt: () => onShareReceipt(order)),
              const SizedBox(height: 14),
            ],
          ],
          if (earlier.isNotEmpty) ...[
            _DayLabel(l10n.ordersEarlier),
            for (final order in earlier) ...[
              _CompletedOrderCard(
                  order: order,
                  onReorder: () => onReorder(order),
                  onRated: onRated,
                  receiptBusy: receiptId == order.id,
                  receiptOrderId: receiptOrderId,
                  onShareReceipt: () => onShareReceipt(order)),
              const SizedBox(height: 14),
            ],
          ],
          if (loadingMore) const _LoadingMore(),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 12),
      child: Text(
        label.toUpperCase(),
        style: RapidTextStyles.micro.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.48,
        ),
      ),
    );
  }
}

/// Shared card shell: module thumbnail, store + amount, order number line.
class _OrderCardBody extends StatelessWidget {
  const _OrderCardBody(
      {required this.order, required this.metaLine, this.status});

  final CustomerOrder order;
  final String metaLine;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final module = OrderModuleStyle.of(order.module);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OrderThumbnail(order: order, module: module),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.storeName ?? _fallbackStoreName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.sectionTitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      order.money(order.total),
                      style: RapidTextStyles.price.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        order.number,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: RapidColors.border,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      metaLine,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
                if (status != null) ...[
                  const SizedBox(height: 4),
                  status!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderThumbnail extends StatelessWidget {
  const _OrderThumbnail({required this.order, required this.module});

  final CustomerOrder order;
  final OrderModuleStyle module;

  /// The store's logo, else the first item's photo — whichever the API gave us.
  String? get _imageUrl {
    final logo = order.storeLogoUrl;
    if (logo != null && logo.isNotEmpty) return logo;

    for (final item in order.items) {
      final url = item.imageUrl;
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final url = _imageUrl;

    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: module.soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: url == null
                ? Center(
                    child: PhosphorIcon(module.icon,
                        size: 22, color: module.color))
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    width: 52,
                    height: 52,
                    errorBuilder: (_, __, ___) => Center(
                      child: PhosphorIcon(module.icon,
                          size: 22, color: module.color),
                    ),
                    loadingBuilder: (_, child, progress) =>
                        progress == null ? child : const SizedBox.shrink(),
                  ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: module.color,
                shape: BoxShape.circle,
                border: Border.all(color: RapidColors.surface, width: 2.5),
              ),
              child: Center(
                child: PhosphorIcon(module.icon, size: 11, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({
    required this.order,
    required this.now,
    required this.paying,
    required this.onPayNow,
  });

  final CustomerOrder order;
  final DateTime now;
  final bool paying;
  final VoidCallback onPayNow;

  bool get _isMoving =>
      order.status == 'on_the_way' || order.status == 'picked_up';

  bool get _isUnconfirmed => order.status == 'pending';

  /// Unpaid card/wallet order: the store can't see it until it is paid.
  bool get _needsPayment => order.awaitingPayment;

  Color get _statusColor {
    if (_needsPayment) return _amberInk;
    if (_isMoving) return _green;
    return _isUnconfirmed ? _amberInk : _blue;
  }

  Color get _dotColor {
    if (_needsPayment) return _amber;
    if (_isMoving) return _green;
    return _isUnconfirmed ? _amber : _blue;
  }

  /// How far the tracker has come — the same steps the tracking screen draws.
  double get _progress {
    if (_needsPayment) return 0.08;
    if (order.tracker.isEmpty) return _isUnconfirmed ? 0.15 : 0.5;

    final reached = order.tracker.where((step) => step.reached).length;
    final fraction = reached / order.tracker.length;
    return fraction < 0.15 ? 0.15 : fraction;
  }

  /// "Confirmed · preparing" reads better than "Confirmed" alone; the later
  /// statuses already say what is happening.
  String _statusText(AppLocalizations l10n) {
    if (_needsPayment) return l10n.ordersPaymentPending;
    return order.status == 'accepted'
        ? l10n.ordersStatusPreparing(order.statusLabel)
        : order.statusLabel;
  }

  /// The line under the bar: who has it, and when it lands. The minutes
  /// count down from the promised arrival rather than repeating the number
  /// quoted at placement.
  String _etaText(AppLocalizations l10n) {
    if (_needsPayment) return l10n.ordersPaymentPendingHint;
    // Doorstep and prescription states say more than an ETA.
    switch (order.doorstep) {
      case OrderDoorstep.atDoor:
        return l10n.trackingRiderAtDoor;
      case OrderDoorstep.returning:
      case OrderDoorstep.returned:
        return l10n.ordersDeliveryFailed;
      case OrderDoorstep.none:
        break;
    }
    if (order.awaitsRxCheck) return l10n.trackingRxChecking;

    // Booked for later: the slot, not a countdown.
    if (order.isScheduledAhead(now) && order.scheduledLabel != null) {
      return l10n.ordersScheduledFor(order.scheduledLabel!);
    }

    final eta = order.minutesLeft(now);
    final riderName = order.rider?.name;

    if (_isMoving) {
      final arriving = eta == null || eta <= 0
          ? l10n.ordersArrivingSoon
          : l10n.ordersArrivingIn(eta);
      return riderName == null || riderName.isEmpty
          ? arriving
          : l10n.ordersRiderNearby(arriving, riderName);
    }

    if (_isUnconfirmed) {
      return switch (OrderModuleStyle.of(order.module).storeNoun) {
        'restaurant' => l10n.ordersWaitingRestaurant,
        'pharmacist' => l10n.ordersWaitingPharmacist,
        'courier' => l10n.ordersWaitingCourier,
        _ => l10n.ordersWaitingStore,
      };
    }

    final at = order.arrivesAt;
    if (eta == null || at == null) return l10n.ordersPreparing;
    if (eta <= 0) return l10n.ordersArrivingSoon;

    return l10n.ordersEstimatedDelivery(_formatClock(at));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itemCount = order.items.fold<int>(0, (sum, item) => sum + item.qty);

    return GestureDetector(
      onTap: () => AppNav.toOrderScreen(id: order.id, module: order.module),
      behavior: HitTestBehavior.opaque,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: RapidColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderCardBody(
              order: order,
              metaLine: l10n.ordersItemCount(itemCount),
              status: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PulsingStatusDot(color: _dotColor, pulsing: _isMoving),
                  SizedBox(width: _isMoving ? 0 : 6),
                  Flexible(
                    child: Text(
                      _statusText(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.micro.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                        color: _statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OrderProgressBar(
                    value: _progress,
                    color: _dotColor,
                    trackColor: RapidColors.surface2,
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _etaText(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              RapidTextStyles.caption.copyWith(fontSize: 12.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_needsPayment)
                        _PayNowButton(paying: paying, onTap: onPayNow)
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.ordersTrack,
                              style: RapidTextStyles.captionBold.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: RapidColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            PhosphorIcon(
                              context.isRtl
                                  ? PhosphorIconsFill.caretLeft
                                  : PhosphorIconsFill.caretRight,
                              size: 14,
                              color: RapidColors.primary,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedOrderCard extends StatelessWidget {
  const _CompletedOrderCard({
    required this.order,
    required this.onReorder,
    required this.onRated,
    required this.receiptBusy,
    required this.receiptOrderId,
    required this.onShareReceipt,
  });

  final RxnInt receiptOrderId;
  final CustomerOrder order;
  final VoidCallback onReorder;
  final Future<void> Function() onRated;
  final bool receiptBusy;
  final VoidCallback onShareReceipt;

  /// Refund chip and/or why it was cancelled — only when there's news.
  Widget? _status(AppLocalizations l10n) {
    final badge = order.paymentBadge;
    final showChip = badge == OrderPaymentBadge.refunded ||
        badge == OrderPaymentBadge.partiallyRefunded;
    final reason = order.isCancelled ? _cancelReasonText(l10n, order) : null;
    if (!showChip && reason == null) return null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showChip)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: OrderPaymentChip(order: order),
          ),
        if (reason != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.ordersCancelledBecause(reason),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: RapidTextStyles.caption
                  .copyWith(fontSize: 12, color: RapidColors.inkMuted),
            ),
          ),
      ],
    );
  }

  bool get _delivered => order.status == 'delivered';

  String _metaLine(AppLocalizations l10n) {
    final at = order.deliveredAt ?? order.placedAt;
    final verb = _delivered ? l10n.ordersDelivered : order.statusLabel;
    if (at == null) return verb;

    return '$verb ${_formatDay(at)}';
  }

  Future<void> _rate([int? stars]) async {
    final rated = await AppNav.toRate('${order.id}', stars: stars);
    if (rated == true) await onRated();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: () => AppNav.toOrderScreen(id: order.id, module: order.module),
      behavior: HitTestBehavior.opaque,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: RapidColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderCardBody(
              order: order,
              metaLine: _metaLine(l10n),
              status: _status(l10n),
            ),
            // Rate in place: a star opens the rating with it chosen.
            if (_delivered && order.canRate) ...[
              const RapidDashedDivider(
                  padding: EdgeInsets.symmetric(horizontal: 16)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                child: InlineRatePrompt(onRate: _rate, starSize: 26),
              ),
            ],
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: RapidColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _CardAction(
                      label: l10n.ordersReorder,
                      icon: PhosphorIconsFill.arrowCounterClockwise,
                      primary: true,
                      onTap: onReorder,
                    ),
                  ),
                  Container(width: 1, height: 46, color: RapidColors.border),
                  Expanded(
                    child: _CardAction(
                      label: l10n.ordersReceipt,
                      icon: PhosphorIconsFill.receipt,
                      onTap: () => _ReceiptSheet.show(context, order,
                          receiptOrderId: receiptOrderId,
                          onShareReceipt: onShareReceipt),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final color = primary ? RapidColors.primary : RapidColors.ink;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(
              icon,
              size: 17,
              color: primary ? RapidColors.primary : RapidColors.inkMuted,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: RapidTextStyles.captionBold.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onRefresh,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final Future<void> Function() onRefresh;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    // Needs a scrollable child so pull-to-refresh still works when empty.
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 90, 40, 24),
        children: [
          PhosphorIcon(icon, size: 38, color: RapidColors.inkMuted),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: RapidTextStyles.sectionTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: RapidTextStyles.caption.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// The order's receipt: what was bought, what it cost, and whether it was
/// paid — built from the order itself, so it works offline from the list.
class _ReceiptSheet extends StatelessWidget {
  const _ReceiptSheet(
      {required this.order,
      required this.receiptOrderId,
      required this.onShareReceipt});

  final CustomerOrder order;

  /// The order whose receipt PDF is being built (the list's controller).
  final RxnInt receiptOrderId;
  final VoidCallback onShareReceipt;

  static Future<void> show(BuildContext context, CustomerOrder order,
      {required RxnInt receiptOrderId, required VoidCallback onShareReceipt}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RapidColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ReceiptSheet(
          order: order,
          receiptOrderId: receiptOrderId,
          onShareReceipt: onShareReceipt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final placed = order.placedAt;

    Widget row(String label, double amount, {bool strong = false}) {
      final style = strong ? RapidTextStyles.price : RapidTextStyles.caption;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: strong ? RapidTextStyles.bodyMedium : style),
            ),
            Text(
              '${amount < 0 ? '−' : ''}${order.money(amount.abs())}',
              style: style,
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            Text(l10n.ordersReceipt, style: RapidTextStyles.heading),
            const SizedBox(height: 4),
            Text(
              [
                order.storeName ?? _fallbackStoreName,
                order.number,
                if (placed != null)
                  l10n.ordersPlacedOn(
                    DateFormat.yMMMd(_locale).add_jm().format(placed.toLocal()),
                  ),
              ].join(' · '),
              style: RapidTextStyles.caption,
            ),
            const SizedBox(height: 16),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.qty}×', style: RapidTextStyles.caption),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: RapidTextStyles.callout),
                          if (item.optionsSummary != null &&
                              item.optionsSummary!.isNotEmpty)
                            Text(item.optionsSummary!,
                                style: RapidTextStyles.caption),
                        ],
                      ),
                    ),
                    Text(order.money(item.lineTotal),
                        style: RapidTextStyles.price),
                  ],
                ),
              ),
            Divider(height: 24, color: RapidColors.border),
            row(l10n.commonSubtotal, order.subtotal),
            if (order.discount > 0) row(l10n.trackingDiscount, -order.discount),
            row(l10n.trackingDelivery, order.deliveryFee),
            row(l10n.trackingServiceFee, order.serviceFee),
            for (final fee in order.bill.extraFees) row(fee.label, fee.amount),
            for (final tax in order.bill.addedTaxes) row(tax.label, tax.amount),
            if (order.tip > 0) row(l10n.trackingTip, order.tip),
            Divider(height: 20, color: RapidColors.border),
            row(l10n.commonTotal, order.total, strong: true),
            for (final tax in order.bill.includedTaxes)
              row(l10n.checkoutTaxIncluded(tax.label), tax.amount),
            if (order.refundedAmount >= 0.005)
              row(l10n.ordersBadgeRefunded, -order.refundedAmount),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OrderPaymentChip(order: order),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final busy = receiptOrderId.value == order.id;
              return RapidButton(
                label: l10n.ordersDownloadReceipt,
                variant: RapidButtonVariant.ghost,
                icon: const PhosphorIcon(PhosphorIconsRegular.filePdf),
                loading: busy,
                onPressed: busy ? null : onShareReceipt,
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// The cancellation reason in the customer's language: their own pick when
/// they cancelled (translated from the code), else the server's text.
String? _cancelReasonText(AppLocalizations l10n, CustomerOrder order) {
  final picked = CancelReason.fromCode(order.cancellationReasonCode);
  if (picked != null) {
    final note = order.cancellationNote;
    return note == null ? picked.label(l10n) : '${picked.label(l10n)} — $note';
  }
  return order.cancellationReason;
}

/// "Pay now" retries the existing order's payment from the list.
Future<void> _payNow(BuildContext context, MyOrdersController controller,
    CustomerOrder order) async {
  final option = await pickOrderGateway(context, currency: order.currencyCode);
  if (option == null) return;

  final failure = await controller.payNow(order, option);
  if (failure != null && failure.isEmpty) return; // dismissed by the user

  // Paid after the order had already auto-cancelled: the money went back.
  final current =
      controller.orders.firstWhereOrNull((o) => o.id == order.id) ?? order;
  final success = current.isCancelled
      ? l10n.trackingPaymentRefundedNote(current.money(
          current.refundedAmount > 0 ? current.refundedAmount : current.total))
      : l10n.trackingPaymentReceived;
  RapidToast.outcome(failure, success: success);
}

Future<void> _shareReceipt(BuildContext context, MyOrdersController controller,
    CustomerOrder order) async {
  final failure = await controller.shareReceipt(order);
  if (failure != null) {
    RapidToast.error(failure);
  }
}

class _PayNowButton extends StatelessWidget {
  const _PayNowButton({required this.paying, required this.onTap});

  final bool paying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: paying ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: RapidColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: paying
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: RapidColors.onPrimary,
                  ),
                )
              : Text(
                  context.l10n.trackingPayNow,
                  style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: RapidColors.onPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
