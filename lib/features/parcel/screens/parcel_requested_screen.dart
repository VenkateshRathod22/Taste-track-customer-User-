import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_realtime/rapidmart_realtime.dart'
    show AdaptivePoller, RealtimeChannels, RealtimeEvent;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/support/launch.dart';
import '../../orders/widgets/order_gateway_picker.dart';
import '../../support/screens/new_ticket_screen.dart';
import '../data/parcel_repository.dart';
import '../models/parcel_quote.dart';
import '../models/parcel_vehicle.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// Live tracking for one parcel (`GET /api/parcel-requests/{id}`): the trip
/// steps, a map with the courier's last position, call the courier, pay a
/// card booking, cancel before pickup, and get help. Every step arrives over
/// realtime (`parcel.updated` on the parcel's channel); polls every
/// [pollInterval] while the socket is down, [livePollInterval] while it is up
/// (the courier's position), while the parcel is still moving.
class ParcelRequestedScreen extends StatefulWidget {
  const ParcelRequestedScreen({
    super.key,
    required this.requestId,
    this.initial,
    this.justRequested = false,
  });

  final int requestId;

  /// What the create / list call returned, so the first frame isn't empty.
  final ParcelQuote? initial;

  /// True straight after submitting — changes Done's target.
  final bool justRequested;

  static const pollInterval = Duration(seconds: 10);
  static const livePollInterval = Duration(seconds: 45);

  @override
  State<ParcelRequestedScreen> createState() => _ParcelRequestedScreenState();
}

class _ParcelRequestedScreenState extends State<ParcelRequestedScreen> {
  ParcelQuote? _request;
  bool _loading = false;
  bool _failed = false;
  bool _cancelling = false;
  bool _paying = false;
  AdaptivePoller? _poll;
  StreamSubscription<RealtimeEvent>? _events;
  GoogleMapController? _map;

  ParcelRepository get _repo => Get.find<ParcelRepository>();

  RealtimeService? get _realtime =>
      Get.isRegistered<RealtimeService>() ? Get.find<RealtimeService>() : null;

  String get _channel => RealtimeChannels.parcel(widget.requestId);

  @override
  void initState() {
    super.initState();
    _request = widget.initial;
    _refresh();
    final realtime = _realtime;
    _events = realtime?.subscribe(_channel).listen((_) => _refresh());
    _poll = AdaptivePoller(
      client: realtime?.client,
      interval: ParcelRequestedScreen.pollInterval,
      liveInterval: ParcelRequestedScreen.livePollInterval,
      onPoll: () async {
        if (_request != null && !_request!.tracking.shouldPoll) {
          _stopLive();
          return;
        }
        await _refresh();
      },
    )..start();
  }

  /// Finished (delivered, returned, cancelled): nothing more will change.
  void _stopLive() {
    _poll?.stop();
    _poll = null;
    final events = _events;
    _events = null;
    if (events != null) {
      events.cancel();
      unawaited(_realtime?.unsubscribe(_channel));
    }
  }

  @override
  void dispose() {
    _stopLive();
    _map?.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final next = await _repo.fetchRequest(widget.requestId);
      if (!mounted) return;
      setState(() {
        _request = next;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _statusLabel(AppLocalizations l10n, ParcelQuote request) {
    final tracking = request.tracking;
    if (tracking.isReturning) return l10n.parcelReturningTitle;
    if (tracking.courierAtDoor) return l10n.parcelCourierAtDoor;
    return switch (request.status) {
      'pending_payment' => l10n.parcelStatusAwaitingPayment,
      'searching' => l10n.parcelStatusSearching,
      'assigned' => l10n.parcelStatusAssigned,
      'picked_up' => l10n.parcelStatusPickedUp,
      'delivered' => l10n.parcelStatusDelivered,
      'returned' => l10n.parcelStatusReturned,
      'cancelled' => l10n.parcelStatusCancelled,
      _ => request.status,
    };
  }

  String _statusBody(AppLocalizations l10n, ParcelQuote request) {
    final tracking = request.tracking;
    if (tracking.needsPayment) return l10n.parcelAwaitingPaymentBody;
    if (tracking.isReturning || request.status == 'returned') {
      return request.deliveryFailureLabel == null
          ? l10n.parcelReturningBody
          : l10n.parcelFailedReason(request.deliveryFailureLabel!);
    }
    if (request.status == 'searching') return l10n.parcelSearchingBody;
    if (request.status == 'cancelled' && request.refundedAmount != null) {
      return l10n.parcelRefunded(request.money(request.refundedAmount!));
    }
    return l10n.parcelStatusPullToRefresh;
  }

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.parcelCancelConfirmTitle),
        content: Text(l10n.parcelCancelConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.parcelCancelKeep)),
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.parcelCancel,
                  style: TextStyle(color: RapidColors.danger))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      final updated = await _repo.cancel(widget.requestId);
      if (!mounted) return;
      setState(() => _request = updated);
      RapidToast.success(l10n.parcelCancelled);
    } on ApiException catch (e) {
      RapidToast.error(
          e.message.isNotEmpty ? e.message : l10n.parcelCancelFailed);
      unawaited(_refresh());
    } catch (_) {
      RapidToast.error(l10n.parcelCancelFailed);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Future<void> _pay() async {
    final l10n = context.l10n;
    final option =
        await pickOrderGateway(context, currency: _request?.currency);
    if (option == null || !mounted) return;
    setState(() => _paying = true);
    try {
      final result = await settleOrWaitForPayment(
          await Get.find<PaymentService>()
              .payForParcel(parcelId: widget.requestId, option: option));
      await _refresh();
      if (result.cancelled) return;
      RapidToast.outcome(
          result.succeeded
              ? null
              : (result.message ?? l10n.parcelPaymentFailed),
          success: l10n.trackingPaymentReceived);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  void _help(ParcelQuote request) => Get.to(() => NewTicketScreen(
        parcelId: request.id,
        parcelNumber: request.number,
        category: 'parcel',
      ));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final request = _request;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(
        title: request?.number ?? l10n.parcelHistoryTitle,
        onBack: widget.justRequested ? AppNav.toHome : null,
        actions: [
          if (request != null)
            TextButton(
              onPressed: () => _help(request),
              child: Text(l10n.parcelGetHelp,
                  style: RapidTextStyles.captionBold
                      .copyWith(color: RapidColors.accentStrong)),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: request == null
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 48),
                    if (_failed)
                      LoadErrorPage(onRetry: _refresh)
                    else
                      const DetailShimmer(hero: true, sections: 2),
                  ],
                )
              : _buildBody(context, l10n, request),
        ),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, AppLocalizations l10n, ParcelQuote request) {
    final tracking = request.tracking;
    final vehicle = ParcelVehicle.values
        .where((v) => v.name == request.vehicle)
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StatusHeader(
          title: _statusLabel(l10n, request),
          body: _statusBody(l10n, request),
          tone: switch (request.status) {
            'cancelled' || 'returned' => RapidColors.danger,
            'delivered' => RapidColors.success,
            _ => RapidColors.primary,
          },
          stale: _failed,
        ),
        if (tracking.needsPayment) ...[
          const SizedBox(height: 12),
          RapidButton(
            label: l10n.parcelPayNow,
            loading: _paying,
            onPressed: _paying ? null : _pay,
          ),
        ],
        const SizedBox(height: 16),
        if (_mappable(request)) ...[
          _buildMap(l10n, request),
          const SizedBox(height: 16),
        ],
        _Steps(tracking: tracking),
        if (request.riderName != null && tracking.isActive) ...[
          const SizedBox(height: 16),
          _CourierCard(
            request: request,
            onCall: tracking.canCallCourier
                ? () => launchContact(telUri(request.riderPhone!),
                    failureMessage: l10n.trackingCallFailed)
                : null,
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: RapidRadius.brLg,
          ),
          child: Column(
            children: [
              if (request.pickupLine != null)
                _SummaryRow(
                    icon: PhosphorIconsFill.circle,
                    label: l10n.parcelPickupFrom,
                    value: request.pickupLine!),
              if (request.dropoffLine != null)
                _SummaryRow(
                    icon: PhosphorIconsFill.mapPin,
                    label: l10n.parcelDropOff,
                    value: request.dropoffLine!),
              if (request.receiverName != null || request.receiverPhone != null)
                _SummaryRow(
                    icon: PhosphorIconsFill.user,
                    label: l10n.parcelReceiver,
                    value: [request.receiverName, request.receiverPhone]
                        .whereType<String>()
                        .join(' · ')),
              if (vehicle != null)
                _SummaryRow(
                    icon: vehicle.icon,
                    label: l10n.parcelVehicle,
                    value: vehicle.label(l10n)),
              if (request.paymentMethod != null)
                _SummaryRow(
                    icon: PhosphorIconsFill.wallet,
                    label: l10n.parcelPayment,
                    value: _paymentLabel(l10n, request.paymentMethod!)),
              _SummaryRow(
                  icon: PhosphorIconsFill.receipt,
                  label: l10n.parcelFare,
                  value: request.formattedFare),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (tracking.canCancel)
          RapidButton(
            label: l10n.parcelCancel,
            variant: RapidButtonVariant.ghost,
            icon: const PhosphorIcon(PhosphorIconsRegular.xCircle),
            loading: _cancelling,
            onPressed: _cancelling ? null : _cancel,
          ),
        RapidButton(
          label: l10n.parcelGetHelp,
          variant: RapidButtonVariant.ghost,
          icon: const PhosphorIcon(PhosphorIconsRegular.lifebuoy),
          onPressed: () => _help(request),
        ),
        const SizedBox(height: 8),
        RapidButton(
          label: l10n.commonDone,
          variant: RapidButtonVariant.primary,
          onPressed: widget.justRequested ? AppNav.toHome : AppNav.back,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  bool _mappable(ParcelQuote r) =>
      (r.pickupLat != null && r.pickupLng != null) ||
      (r.dropoffLat != null && r.dropoffLng != null);

  Widget _buildMap(AppLocalizations l10n, ParcelQuote request) {
    final markers = <Marker>{
      if (request.pickupLat != null && request.pickupLng != null)
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(request.pickupLat!, request.pickupLng!),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(title: l10n.parcelPickupFrom),
        ),
      if (request.dropoffLat != null && request.dropoffLng != null)
        Marker(
          markerId: const MarkerId('dropoff'),
          position: LatLng(request.dropoffLat!, request.dropoffLng!),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          infoWindow: InfoWindow(title: l10n.parcelDropOff),
        ),
      if (request.tracking.showCourierOnMap)
        Marker(
          markerId: const MarkerId('courier'),
          position: LatLng(request.riderLat!, request.riderLng!),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow:
              InfoWindow(title: request.riderName ?? l10n.parcelCourier),
          zIndexInt: 2,
        ),
    };
    final first = markers.first.position;

    return ClipRRect(
      borderRadius: RapidRadius.brLg,
      child: SizedBox(
        height: 210,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: first, zoom: 13),
          markers: markers,
          onMapCreated: (controller) {
            _map = controller;
            if (markers.length > 1) {
              final lats = markers.map((m) => m.position.latitude);
              final lngs = markers.map((m) => m.position.longitude);
              final bounds = LatLngBounds(
                southwest: LatLng(lats.reduce((a, b) => a < b ? a : b),
                    lngs.reduce((a, b) => a < b ? a : b)),
                northeast: LatLng(lats.reduce((a, b) => a > b ? a : b),
                    lngs.reduce((a, b) => a > b ? a : b)),
              );
              Future<void>.delayed(const Duration(milliseconds: 300), () {
                _map?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 48));
              });
            }
          },
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          compassEnabled: false,
          mapToolbarEnabled: false,
          tiltGesturesEnabled: false,
          rotateGesturesEnabled: false,
        ),
      ),
    );
  }
}

String _paymentLabel(AppLocalizations l10n, String method) => switch (method) {
      'cash_sender' => l10n.parcelPayCashPickup,
      'cash_receiver' => l10n.parcelPayCashDropoff,
      'wallet' => l10n.parcelPayWallet,
      'card' => l10n.parcelPayCard,
      _ => method,
    };

class _StatusHeader extends StatelessWidget {
  const _StatusHeader(
      {required this.title,
      required this.body,
      required this.tone,
      required this.stale});

  final String title;
  final String body;
  final Color tone;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.08),
          borderRadius: RapidRadius.brLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: RapidTextStyles.heading
                    .copyWith(fontSize: 19, color: RapidColors.ink)),
            const SizedBox(height: 4),
            Text(body,
                style: RapidTextStyles.body
                    .copyWith(fontSize: 14, color: RapidColors.inkMuted)),
            if (stale) ...[
              const SizedBox(height: 6),
              Text(context.l10n.parcelStatusStale,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.tracking});

  final ParcelTracking tracking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = {
      ParcelStep.requested: l10n.parcelStepRequested,
      ParcelStep.assigned: l10n.parcelStepAssigned,
      ParcelStep.pickedUp: l10n.parcelStepPickedUp,
      ParcelStep.delivered: l10n.parcelStepDelivered,
    };
    final cancelled = tracking.parcel.status == 'cancelled' ||
        tracking.parcel.status == 'returned';
    return Row(
      children: [
        for (final step in ParcelStep.values) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: tracking.reached(step)
                        ? (cancelled
                            ? RapidColors.inkMuted
                            : RapidColors.primary)
                        : RapidColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[step]!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: RapidTextStyles.caption.copyWith(
                        fontSize: 11.5,
                        fontWeight: tracking.step == step
                            ? FontWeight.w700
                            : FontWeight.w500)),
              ],
            ),
          ),
          if (step != ParcelStep.values.last) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({required this.request, this.onCall});

  final ParcelQuote request;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [request.riderVehicleLabel, request.riderPlate]
        .whereType<String>()
        .join(' · ');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: RapidColors.primary, borderRadius: RapidRadius.brLg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: RapidColors.accentSoft, shape: BoxShape.circle),
            child: PhosphorIcon(PhosphorIconsRegular.moped,
                size: 24, color: RapidColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.riderName ?? l10n.parcelCourier,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(color: Colors.white)),
                if (details.isNotEmpty)
                  Text(details,
                      style: RapidTextStyles.caption
                          .copyWith(color: Colors.white70)),
              ],
            ),
          ),
          if (onCall != null)
            Semantics(
              button: true,
              label: l10n.parcelCallCourier,
              child: GestureDetector(
                onTap: onCall,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: RapidColors.accent, shape: BoxShape.circle),
                  child: PhosphorIcon(PhosphorIconsFill.phone,
                      size: 20, color: RapidColors.onAccent),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(icon, size: 16, color: RapidColors.inkMuted),
          const SizedBox(width: 10),
          SizedBox(
            width: 92,
            child: Text(label,
                style: RapidTextStyles.caption.copyWith(fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: RapidTextStyles.bodyMedium
                  .copyWith(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
