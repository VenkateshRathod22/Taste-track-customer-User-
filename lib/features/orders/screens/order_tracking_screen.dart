import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/inline_rate_prompt.dart';
import '../../../core/payments/models/wallet_charge.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/support/launch.dart';
import '../../../core/orders/models/order_models.dart';
import '../controllers/order_tracking_controller.dart';
import '../widgets/cancel_reason_sheet.dart';
import '../widgets/order_gateway_picker.dart';
import '../widgets/order_payment_chip.dart';
import '../widgets/star_rating_input.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

class OrderTrackingScreen extends GetView<OrderTrackingController> {
  const OrderTrackingScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see OrderTrackingBinding), so order A → order
  /// B → back still finds A's controller.
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  Future<void> _cancel(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await CancelReasonSheet.show(context);

    if (choice == null || !context.mounted) return;

    final failure = await controller.cancelOrder(
      reasonCode: choice.reason.code,
      note: choice.note,
    );

    if (!context.mounted) return;

    RapidToast.outcome(failure, success: l10n.trackingCancelled);
  }

  /// Pays the existing order again — one gateway goes straight through,
  /// several get a quick chooser.
  Future<void> _payNow(BuildContext context) async {
    final l10n = context.l10n;
    final option = await pickOrderGateway(context,
        currency: controller.order.value?.currencyCode);
    if (option == null) return;

    final failure = await controller.payNow(option);
    if (failure != null && failure.isEmpty) return; // dismissed by the user

    // Paid after the order had already auto-cancelled: the money went back.
    final current = controller.order.value;
    final success = current != null && current.isCancelled
        ? l10n.trackingPaymentRefundedNote(current.money(
            current.refundedAmount > 0
                ? current.refundedAmount
                : current.total))
        : l10n.trackingPaymentReceived;
    RapidToast.outcome(failure, success: success);
  }

  Future<void> _shareReceipt(BuildContext context) async {
    final failure = await controller.shareReceipt();
    if (failure != null) {
      RapidToast.error(failure);
    }
  }

  /// The customer's own pick, translated from its code; else the server's
  /// text (a store's rejection reason, "Payment was not completed.").
  String? _cancelReason(AppLocalizations l10n, CustomerOrder order) {
    final picked = CancelReason.fromCode(order.cancellationReasonCode);
    if (picked != null) {
      final note = order.cancellationNote;
      return note == null
          ? picked.label(l10n)
          : '${picked.label(l10n)} — $note';
    }
    return order.cancellationReason;
  }

  Widget _buildCancellation(AppLocalizations l10n, CustomerOrder order) {
    final locale = Get.locale?.toLanguageTag();
    final at = order.cancelledAt;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.dangerSoft,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.danger.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(PhosphorIconsFill.xCircle,
              size: 20, color: RapidColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.status == 'rejected'
                      ? l10n.trackingRejectionTitle
                      : l10n.trackingCancellationTitle,
                  style: RapidTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(_cancelReason(l10n, order) ?? '',
                    style: RapidTextStyles.caption),
                if (at != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat.yMMMd(locale).add_jm().format(at.toLocal()),
                      style: RapidTextStyles.caption
                          .copyWith(color: RapidColors.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnpaidBanner(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.warningSoft,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(PhosphorIconsFill.warningCircle,
                  size: 20, color: RapidColors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.trackingUnpaidTitle,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.trackingUnpaidBody, style: RapidTextStyles.caption),
          const SizedBox(height: 10),
          Obx(
            () => RapidButton(
              label: l10n.trackingPayNow,
              expand: false,
              loading: controller.isPaying.value,
              onPressed:
                  controller.isPaying.value ? null : () => _payNow(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Prescription check and doorstep states that the tracker steps alone
  /// don't explain (docs/RIDER_DISPATCH.md, docs/PRESCRIPTIONS.md).
  _Notice? _noticeFor(AppLocalizations l10n, CustomerOrder order) {
    switch (order.doorstep) {
      case OrderDoorstep.atDoor:
        return _Notice(PhosphorIconsFill.doorOpen, l10n.trackingRiderAtDoor,
            l10n.trackingRiderAtDoorBody, _NoticeTone.info);
      case OrderDoorstep.returning:
        return _Notice(
          PhosphorIconsFill.arrowUUpLeft,
          l10n.trackingDeliveryFailed,
          order.deliveryFailureReasonLabel == null
              ? l10n.trackingReturningBody
              : l10n.trackingReturningReason(order.deliveryFailureReasonLabel!),
          _NoticeTone.warning,
        );
      case OrderDoorstep.returned:
        return _Notice(
          PhosphorIconsFill.storefront,
          l10n.trackingReturnedTitle,
          order.deliveryFailureReasonLabel == null
              ? l10n.trackingReturnedBody
              : l10n.trackingReturnedReason(order.deliveryFailureReasonLabel!),
          _NoticeTone.warning,
        );
      case OrderDoorstep.none:
        break;
    }
    if (order.awaitsRxCheck) {
      return _Notice(PhosphorIconsFill.prescription, l10n.trackingRxChecking,
          l10n.trackingRxCheckingBody, _NoticeTone.info);
    }
    if (order.rxCheck == OrderRxCheck.rejected) {
      return _Notice(
        PhosphorIconsFill.prescription,
        l10n.trackingRxRejected,
        order.rxReviewNote ?? l10n.trackingRxRejectedBody,
        _NoticeTone.danger,
      );
    }
    return null;
  }

  Future<void> _rate(CustomerOrder order, [int? stars]) async {
    final rated = await AppNav.toRate('${order.id}', stars: stars);
    if (rated == true) await controller.refresh();
  }

  bool _delivered(CustomerOrder order) => order.status == 'delivered';

  /// Delivered and not rated yet: the rating comes first (UI_UX §4.10).
  Widget _buildRateHero(BuildContext context, CustomerOrder order) {
    final store = order.storeName;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brCard,
      ),
      child: Column(
        children: [
          if (store != null && store.isNotEmpty) ...[
            Text(store, style: RapidTextStyles.caption),
            const SizedBox(height: 4),
          ],
          InlineRatePrompt(
            vertical: true,
            label: context.l10n.trackingRateHero,
            starSize: 40,
            onRate: (stars) => _rate(order, stars),
          ),
        ],
      ),
    );
  }

  /// Icon stepper for a finished order — the map has nothing left to show.
  Widget _buildDoneSteps(BuildContext context, CustomerOrder order) {
    final locale = Get.locale?.toLanguageTag() ?? 'en';
    final steps = order.tracker;
    final reached = steps.lastIndexWhere((s) => s.reached);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brCard,
      ),
      child: RapidIconStepper(
        current: reached < 0 ? 0 : reached + (_delivered(order) ? 1 : 0),
        failed: order.isCancelled,
        steps: [
          for (final step in steps)
            RapidStepperStep(
              label: step.label,
              icon: _stepIcon(step.status),
              time: _formatTime(step.at, locale),
            ),
        ],
      ),
    );
  }

  IconData _stepIcon(String status) => switch (status) {
        'pending' => PhosphorIconsFill.receipt,
        'accepted' => PhosphorIconsFill.storefront,
        'preparing' => PhosphorIconsFill.package,
        'on_the_way' => PhosphorIconsFill.moped,
        'delivered' => PhosphorIconsFill.mapPin,
        _ => PhosphorIconsFill.circle,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface2,
      appBar: PageBar(
        title: l10n.trackingOrderFallback,
        titleWidget: Obx(() {
          final number = controller.order.value?.number;
          final style = RapidTextStyles.heading
              .copyWith(fontSize: 19, letterSpacing: -0.2);
          if (number == null) {
            return Text(l10n.trackingOrderFallback, style: style);
          }
          // Copyable, for support chats and calls.
          return RapidCopyText(
            text: number,
            style: style,
            copyLabel: l10n.trackingCopyNumber,
            onCopied: () => RapidToast.success(l10n.screenCopied),
          );
        }),
        actions: [
          TextButton(
            onPressed: () => AppNav.toHelp(
                orderNumber: controller.order.value?.number,
                orderId: controller.order.value?.id),
            child: Text(
              context.l10n.trackingHelp,
              style: RapidTextStyles.captionBold
                  .copyWith(color: RapidColors.accentStrong),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.order.value == null) {
          return const OrderTrackingShimmer();
        }

        final order = controller.order.value;

        if (order == null) {
          if (controller.notFound.value) {
            return _NotFound(message: l10n.trackingNotFound);
          }
          return LoadErrorPage(onRetry: controller.refresh);
        }

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.awaitingPayment) _buildUnpaidBanner(context),
              if (_noticeFor(l10n, order) case final notice?) ...[
                _StatusNotice(notice: notice),
                const SizedBox(height: 16),
              ],
              if (_delivered(order)) ...[
                if (order.canRate) ...[
                  _buildRateHero(context, order),
                  const SizedBox(height: 12),
                ],
                _buildDoneSteps(context, order),
                const SizedBox(height: 12),
              ] else ...[
                _buildMap(l10n, order),
                const SizedBox(height: 16),
                if (order.isPickupOrder) ...[
                  _buildCollectCard(l10n, order),
                  const SizedBox(height: 16),
                ],
                if (order.rider != null) ...[
                  _buildRiderCard(l10n, order),
                  const SizedBox(height: 16),
                ],
                _buildTimeline(context, order),
                const SizedBox(height: 12),
              ],
              if (order.isCancelled && _cancelReason(l10n, order) != null) ...[
                _buildCancellation(l10n, order),
                const SizedBox(height: 12),
              ],
              if (order.deliveryProofUrl != null) ...[
                _DeliveryProofCard(url: order.deliveryProofUrl!),
                const SizedBox(height: 12),
              ],
              _buildItems(l10n, order),
              const SizedBox(height: 12),
              _buildTotals(l10n, order),
              if (order.statusChanges.length > 1) ...[
                const SizedBox(height: 12),
                _HistoryCard(order: order),
              ],
              // Only once, and only while the server allows it (delivered,
              // paid, inside the review window) — then the submitted rating.
              // The unrated case is the hero at the top; once rated, what
              // they submitted.
              if (order.isRated) ...[
                const SizedBox(height: 12),
                _YourRatingCard(order: order),
              ],
              const SizedBox(height: 12),
              // Help first, cancel last: the destructive action sits apart
              // in red at the bottom instead of matching the others.
              _ActionsCard(
                children: [
                  _ActionRow(
                    icon: PhosphorIconsRegular.lifebuoy,
                    label: l10n.trackingGetHelp,
                    hint: l10n.trackingGetHelpHint,
                    onTap: () => AppNav.toHelp(
                        orderNumber: order.number, orderId: order.id),
                  ),
                  if (order.isTerminal)
                    Obx(() => _ActionRow(
                          icon: PhosphorIconsRegular.filePdf,
                          label: l10n.ordersDownloadReceipt,
                          busy: controller.isBuildingReceipt.value,
                          onTap: () => _shareReceipt(context),
                        )),
                  if (order.offersGenericCancel)
                    _ActionRow(
                      icon: PhosphorIconsRegular.xCircle,
                      label: l10n.trackingCancelOrder,
                      danger: true,
                      busy: controller.isCancelling.value,
                      onTap: () => _cancel(context),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      }),
    );
  }

  /// Live route map: the store, the delivery address, and the rider's position
  /// as it comes in over the order channel.
  ///
  /// Falls back to a status panel when the order has no coordinates at all —
  /// an empty map centred on nothing is worse than plain text.
  Widget _buildMap(AppLocalizations l10n, CustomerOrder order) {
    if (!order.isMappable) return _buildMapFallback(l10n, order);

    return ClipRRect(
      borderRadius: RapidRadius.brLg,
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            Obx(() {
              final riderLat = controller.riderLat.value;
              final riderLng = controller.riderLng.value;

              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: controller.mapPoints.first,
                  zoom: 14,
                ),
                onMapCreated: controller.onMapCreated,
                onCameraMoveStarted: controller.onCameraMoveStarted,
                markers: _buildMarkers(l10n, order, riderLat, riderLng),
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: false,
                mapToolbarEnabled: false,
                tiltGesturesEnabled: false,
                rotateGesturesEnabled: false,
              );
            }),
            PositionedDirectional(
                top: 10, end: 10, child: _buildLiveBadge(l10n)),
            PositionedDirectional(
              bottom: 10,
              end: 10,
              child: _MapButton(
                icon: PhosphorIconsRegular.crosshair,
                onTap: controller.recenter,
              ),
            ),
            if (order.arrivesAt != null && !order.isTerminal)
              PositionedDirectional(
                  bottom: 10, start: 10, child: _buildEtaChip(l10n, order)),
          ],
        ),
      ),
    );
  }

  Set<Marker> _buildMarkers(AppLocalizations l10n, CustomerOrder order,
      double? riderLat, double? riderLng) {
    final markers = <Marker>{};

    final pickup = order.pickup;
    if (pickup != null) {
      markers.add(Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(pickup.lat, pickup.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
            title: order.pickupName ?? order.storeName ?? l10n.trackingStore),
      ));
    }

    final destination = order.destination;
    if (destination != null) {
      markers.add(Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(destination.lat, destination.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(title: l10n.trackingDeliveryAddress),
      ));
    }

    // Only while the order is live — a delivered order shouldn't keep showing
    // where the rider happened to be when it completed.
    if (riderLat != null && riderLng != null && !order.isTerminal) {
      markers.add(Marker(
        markerId: const MarkerId('rider'),
        position: LatLng(riderLat, riderLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: order.rider?.name ?? l10n.trackingRider),
        zIndexInt: 2,
      ));
    }

    return markers;
  }

  Widget _buildEtaChip(AppLocalizations l10n, CustomerOrder order) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brSm,
        border: Border.all(color: RapidColors.border),
      ),
      child: Obx(() {
        final now = controller.now;
        if (order.isScheduledAhead(now) && order.scheduledLabel != null) {
          return Text(l10n.ordersScheduledFor(order.scheduledLabel!),
              style: RapidTextStyles.captionBold);
        }
        final left = order.minutesLeft(now) ?? 0;
        return Text(
          left > 0 ? l10n.trackingAboutMin(left) : l10n.trackingArrivingSoon,
          style: RapidTextStyles.captionBold,
        );
      }),
    );
  }

  /// Shown when the order carries no coordinates — older addresses saved
  /// before geocoding, or a store with no pin.
  Widget _buildMapFallback(AppLocalizations l10n, CustomerOrder order) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(PhosphorIconsRegular.mapTrifold,
                    size: 48, color: RapidColors.border),
                const SizedBox(height: 8),
                Obx(() {
                  final left = order.isTerminal
                      ? null
                      : order.minutesLeft(controller.now);
                  return Text(
                    left == null
                        ? (order.isScheduledAhead(controller.now) &&
                                order.scheduledLabel != null
                            ? l10n.ordersScheduledFor(order.scheduledLabel!)
                            : order.statusLabel)
                        : left > 0
                            ? l10n.trackingArrivingIn(left)
                            : l10n.trackingArrivingSoon,
                    style: RapidTextStyles.caption,
                  );
                }),
              ],
            ),
          ),
          PositionedDirectional(top: 10, end: 10, child: _buildLiveBadge(l10n)),
        ],
      ),
    );
  }

  /// Shown only while the socket is actually connected, so it never claims to
  /// be live when the screen has quietly fallen back to polling.
  Widget _buildLiveBadge(AppLocalizations l10n) {
    return Obx(() {
      if (!controller.isLive) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: RapidRadius.brSm,
          border: Border.all(color: RapidColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF22C55E),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(l10n.trackingLive, style: RapidTextStyles.caption),
          ],
        ),
      );
    });
  }

  /// A pickup order: where to collect it, and how to get there.
  Widget _buildCollectCard(AppLocalizations l10n, CustomerOrder order) {
    final ready = order.status == 'ready';
    final point = order.pickup;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ready ? RapidColors.successSoft : RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border:
            Border.all(color: ready ? RapidColors.success : RapidColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(PhosphorIconsFill.storefront,
              size: 22,
              color: ready ? RapidColors.success : RapidColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ready
                      ? l10n.trackingReadyToCollect
                      : l10n.trackingCollectFrom,
                  style: RapidTextStyles.bodyMedium
                      .weight(FontWeight.w800)
                      .copyWith(fontSize: 14.5, color: RapidColors.ink),
                ),
                if (order.pickupName?.isNotEmpty ?? false)
                  Text(order.pickupName!,
                      style: RapidTextStyles.caption
                          .copyWith(fontSize: 13, color: RapidColors.ink)),
                if (order.pickupAddress?.isNotEmpty ?? false)
                  Text(order.pickupAddress!,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12.5)),
                if (order.pickupInstructions?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(order.pickupInstructions!,
                      style: RapidTextStyles.caption
                          .copyWith(fontSize: 12.5, color: RapidColors.ink)),
                ],
                const SizedBox(height: 4),
                Text(l10n.trackingShowOrderNumber(order.number),
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (point != null)
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(
                    'https://www.google.com/maps/dir/?api=1&destination=${point.lat},${point.lng}'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(l10n.checkoutPickupDirections),
            ),
        ],
      ),
    );
  }

  Widget _buildRiderCard(AppLocalizations l10n, CustomerOrder order) {
    final rider = order.rider!;
    final left = order.isTerminal ? null : order.minutesLeft(controller.now);
    final subtitle = [
      if (left != null)
        left > 0 ? l10n.trackingMinAway(left) : l10n.trackingArrivingSoon,
      if (rider.statusLabel != null) rider.statusLabel!,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.primary,
        borderRadius: RapidRadius.brLg,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: RapidColors.accentSoft,
              shape: BoxShape.circle,
            ),
            child: PhosphorIcon(PhosphorIconsRegular.user,
                size: 24, color: RapidColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rider.name,
                  style:
                      RapidTextStyles.bodyMedium.copyWith(color: Colors.white),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style:
                        RapidTextStyles.caption.copyWith(color: Colors.white70),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => AppNav.toRiderChat(order.id),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RapidColors.accent,
                shape: BoxShape.circle,
              ),
              child: PhosphorIcon(
                PhosphorIconsRegular.chatCircle,
                size: 18,
                color: RapidColors.onAccent,
              ),
            ),
          ),
          if (rider.phone != null && rider.phone!.trim().isNotEmpty) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => launchContact(telUri(rider.phone!),
                  failureMessage: l10n.trackingCallFailed),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const PhosphorIcon(
                  PhosphorIconsRegular.phone,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, CustomerOrder order) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final steps = order.tracker;

    // The first not-yet-reached step is what the order is currently working
    // toward, so the one before it is the live step.
    final pendingIndex = steps.indexWhere((s) => !s.reached);
    final liveIndex = pendingIndex == -1 ? steps.length - 1 : pendingIndex - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingOrderStatus, style: RapidTextStyles.sectionTitle),
          const SizedBox(height: 16),
          for (var i = 0; i < steps.length; i++)
            _Step(
              label: _labelFor(l10n, steps[i], order),
              time: _formatTime(steps[i].at, locale),
              done: steps[i].reached,
              active: i == liveIndex && !order.isTerminal,
              last: i == steps.length - 1,
            ),
          if (order.status == 'cancelled' || order.status == 'rejected')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                order.statusLabel,
                style: RapidTextStyles.captionBold
                    .copyWith(color: RapidColors.danger),
              ),
            ),
        ],
      ),
    );
  }

  /// Naming the vendor reads better than a bare "Confirmed".
  String _labelFor(
      AppLocalizations l10n, OrderTrackerStep step, CustomerOrder order) {
    if (step.status == 'accepted' && order.storeName != null) {
      return l10n.trackingConfirmedBy(order.storeName!);
    }
    return step.label;
  }

  /// "7:45 PM" in English, the locale's own clock elsewhere.
  String? _formatTime(DateTime? at, String locale) {
    if (at == null) return null;
    return DateFormat.jm(locale).format(at.toLocal());
  }

  Widget _buildItems(AppLocalizations l10n, CustomerOrder order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingItems(order.items.length),
              style: RapidTextStyles.sectionTitle),
          const SizedBox(height: 12),
          for (final item in order.items) ...[
            _OrderItemRow(
              item.title,
              'x${item.qty}',
              order.money(item.lineTotal),
              subtitle: item.optionsSummary,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildTotals(AppLocalizations l10n, CustomerOrder order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        children: [
          _TotalRow(l10n.commonSubtotal, order.subtotal, order: order),
          if (order.discount > 0)
            _TotalRow(l10n.trackingDiscount, -order.discount, order: order),
          _TotalRow(l10n.trackingDelivery, order.deliveryFee, order: order),
          _TotalRow(l10n.trackingServiceFee, order.serviceFee, order: order),
          // Busy-area / small-order fees and tax (docs/TAX_FEES_REPORTS.md).
          for (final fee in order.bill.extraFees)
            _TotalRow(fee.label, fee.amount, order: order),
          for (final tax in order.bill.addedTaxes)
            _TotalRow(tax.label, tax.amount, order: order),
          if (order.tip > 0)
            _TotalRow(l10n.trackingTip, order.tip, order: order),
          const Divider(height: 20),
          _TotalRow(l10n.commonTotal, order.total,
              emphasised: true, order: order),
          for (final tax in order.bill.includedTaxes)
            _TotalRow(l10n.checkoutTaxIncluded(tax.label), tax.amount,
                order: order),
          if (order.refundedAmount >= 0.005)
            _TotalRow(l10n.ordersBadgeRefunded, -order.refundedAmount,
                order: order),
          if (order.walletPayment != null) ...[
            const SizedBox(height: 6),
            Text(
              walletPaidLine(l10n, order.walletPayment!.amountLabel,
                  order.money(order.total), order.walletPayment!.rateLabel),
              style: RapidTextStyles.caption.copyWith(fontSize: 12),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OrderPaymentChip(order: order),
          ),
        ],
      ),
    );
  }
}

enum _NoticeTone { info, warning, danger }

class _Notice {
  const _Notice(this.icon, this.title, this.body, this.tone);

  final IconData icon;
  final String title;
  final String body;
  final _NoticeTone tone;
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({required this.notice});

  final _Notice notice;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (notice.tone) {
      _NoticeTone.info => (RapidColors.accentSoft, RapidColors.primary),
      _NoticeTone.warning => (RapidColors.warningSoft, RapidColors.warning),
      _NoticeTone.danger => (RapidColors.dangerSoft, RapidColors.danger),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: RapidRadius.brLg,
          border: Border.all(color: foreground.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhosphorIcon(notice.icon, size: 22, color: foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notice.title,
                      style: RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(notice.body, style: RapidTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(PhosphorIconsRegular.warningCircle,
                size: 44, color: RapidColors.border),
            const SizedBox(height: 12),
            Text(message,
                style: RapidTextStyles.body, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.amount,
      {required this.order, this.emphasised = false});

  final String label;
  final double amount;
  final CustomerOrder order;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: emphasised
                ? RapidTextStyles.bodyMedium
                : RapidTextStyles.caption,
          ),
          Text(
            '${amount < 0 ? '−' : ''}${order.money(amount.abs())}',
            style: emphasised ? RapidTextStyles.price : RapidTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    this.time,
    required this.done,
    this.active = false,
    this.last = false,
  });

  final String label;
  final String? time;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? RapidColors.accent
        : done
            ? RapidColors.success
            : RapidColors.border;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: done || active
                  ? Center(
                      child: PhosphorIcon(
                        done && !active
                            ? PhosphorIconsBold.check
                            : PhosphorIconsFill.circle,
                        size: active ? 8 : 12,
                        color: active ? RapidColors.onAccent : Colors.white,
                      ),
                    )
                  : null,
            ),
            if (!last)
              Container(width: 2, height: 32, color: RapidColors.border),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: active
                        ? RapidTextStyles.captionBold
                        : done
                            ? RapidTextStyles.captionBold
                                .copyWith(color: RapidColors.success)
                            : RapidTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (time != null) Text(time!, style: RapidTextStyles.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow(this.name, this.qty, this.price, {this.subtitle});

  final String name;
  final String qty;
  final String price;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(qty, style: RapidTextStyles.caption),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: RapidTextStyles.callout,
                    overflow: TextOverflow.ellipsis),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!, style: RapidTextStyles.caption),
              ],
            ),
          ),
          Text(price, style: RapidTextStyles.price),
        ],
      );
}

/// Small round map overlay control.
class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RapidColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: PhosphorIcon(icon, size: 18, color: RapidColors.ink),
        ),
      ),
    );
  }
}

/// What the customer submitted for a rated order.
class _YourRatingCard extends StatelessWidget {
  const _YourRatingCard({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comment = order.ratingComment?.trim() ?? '';

    Widget row(String label, int stars) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(child: Text(label, style: RapidTextStyles.body)),
              StarRatingInput(rating: stars, size: 18, spacing: 1),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.orderYourRating, style: RapidTextStyles.sectionTitle),
          if ((order.sellerRating ?? 0) > 0)
            row(l10n.orderRatingStore, order.sellerRating!),
          if ((order.riderRating ?? 0) > 0)
            row(l10n.orderRatingDelivery, order.riderRating!),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(comment, style: RapidTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

/// The photo the rider took at the door. Tap to view full screen.
class _DeliveryProofCard extends StatelessWidget {
  const _DeliveryProofCard({required this.url});

  final String url;

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () => Navigator.of(dialogContext).pop(),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingDeliveryProofTitle,
              style: RapidTextStyles.sectionTitle),
          const SizedBox(height: 2),
          Text(l10n.trackingDeliveryProofBody, style: RapidTextStyles.caption),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label: l10n.trackingDeliveryProofTitle,
            child: GestureDetector(
              onTap: () => _open(context),
              child: ClipRRect(
                borderRadius: RapidRadius.brMd,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : Container(
                            color: RapidColors.surface2,
                            alignment: Alignment.center,
                            child:
                                const CircularProgressIndicator(strokeWidth: 2),
                          ),
                    errorBuilder: (_, __, ___) => Container(
                      color: RapidColors.surface2,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.trackingDeliveryProofFailed,
                          textAlign: TextAlign.center,
                          style: RapidTextStyles.caption),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every status change with its time, oldest first —
/// collapsed by default so it doesn't crowd the live tracker.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Container(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Text(l10n.trackingHistoryTitle,
              style: RapidTextStyles.sectionTitle),
          iconColor: RapidColors.inkMuted,
          collapsedIconColor: RapidColors.inkMuted,
          children: [
            for (final event in order.statusChanges)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              event.to == 'cancelled' || event.to == 'rejected'
                                  ? RapidColors.danger
                                  : RapidColors.success,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(event.label, style: RapidTextStyles.captionBold),
                        ],
                      ),
                    ),
                    if (event.at != null)
                      Text(
                        DateFormat.MMMd(locale)
                            .add_jm()
                            .format(event.at!.toLocal()),
                        style: RapidTextStyles.caption,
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

/// The order's actions as one bordered card of rows (the Profile list's
/// style), split by hairlines.
class _ActionsCard extends StatelessWidget {
  const _ActionsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(height: 1, indent: 60, color: RapidColors.border),
            child,
          ],
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
    this.danger = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final bool danger;

  /// Spinner in place of the chevron; taps are ignored meanwhile.
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? RapidColors.danger : RapidColors.ink;
    final hint = this.hint;
    return Semantics(
      button: true,
      enabled: !busy,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: danger ? RapidColors.dangerSoft : RapidColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    Center(child: PhosphorIcon(icon, size: 17, color: color)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: RapidTextStyles.bodyMedium
                          .weight(FontWeight.w600)
                          .copyWith(fontSize: 14, color: color),
                    ),
                    if (hint != null)
                      Text(
                        hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (busy)
                SizedBox(
                  width: 16,
                  height: 16,
                  child:
                      CircularProgressIndicator(strokeWidth: 2, color: color),
                )
              else if (!danger)
                PhosphorIcon(context.forwardCaret,
                    size: 16, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
