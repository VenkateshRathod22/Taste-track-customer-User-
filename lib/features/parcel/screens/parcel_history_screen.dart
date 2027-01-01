import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_customer/features/sellers/controllers/seller_credit_controller.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../data/parcel_repository.dart';
import '../models/parcel_quote.dart';
import 'parcel_requested_screen.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../home/widgets/page_shimmers.dart';

/// "My parcels": every courier request, newest first, with status and fare.
/// Tapping one opens live tracking.
class ParcelHistoryScreen extends StatefulWidget {
  const ParcelHistoryScreen({super.key});

  @override
  State<ParcelHistoryScreen> createState() => _ParcelHistoryScreenState();
}

class _ParcelHistoryScreenState extends State<ParcelHistoryScreen> {
  final _parcels = <ParcelQuote>[];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _failed = false;

  ParcelRepository get _repo => Get.find<ParcelRepository>();

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      if (reset) _failed = false;
    });
    try {
      final page = reset ? 1 : _page + 1;
      final result = await _repo.history(page: page);
      if (!mounted) return;
      setState(() {
        if (reset) _parcels.clear();
        _parcels.addAll(result.parcels);
        _page = page;
        _hasMore = result.hasMore;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(ParcelQuote parcel) async {
    await Get.to(
        () => ParcelRequestedScreen(requestId: parcel.id, initial: parcel));
    if (mounted) _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.parcelHistoryTitle),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _load(reset: true),
          child: _buildList(l10n),
        ),
      ),
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    if (_parcels.isEmpty && _loading) {
      return const ListShimmer(
          leading: ShimmerLeading.circle, lines: 3, trailing: true);
    }
    if (_parcels.isEmpty && _failed) {
      return ListView(
        children: [
          const SizedBox(height: 48),
          LoadErrorPage(onRetry: () => _load(reset: true)),
        ],
      );
    }
    if (_parcels.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          PhosphorIcon(PhosphorIconsRegular.package,
              size: 48, color: RapidColors.inkMuted),
          const SizedBox(height: 12),
          Text(l10n.parcelHistoryEmptyTitle,
              textAlign: TextAlign.center, style: RapidTextStyles.heading),
          const SizedBox(height: 6),
          Text(l10n.parcelHistoryEmptyBody,
              textAlign: TextAlign.center,
              style:
                  RapidTextStyles.body.copyWith(color: RapidColors.inkMuted)),
          const SizedBox(height: 16),
          RapidButton(
            label: l10n.parcelFindCourier,
            variant: RapidButtonVariant.ghost,
            onPressed: AppNav.back,
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _parcels.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index >= _parcels.length) {
          if (!_loading) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _load());
          }
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final parcel = _parcels[index];
        return _ParcelTile(parcel: parcel, onTap: () => _open(parcel));
      },
    );
  }
}

class _ParcelTile extends StatelessWidget {
  const _ParcelTile({required this.parcel, required this.onTap});

  final ParcelQuote parcel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (parcel.status) {
      'pending_payment' => (
          l10n.parcelStatusAwaitingPayment,
          RapidColors.warning
        ),
      'searching' => (l10n.parcelStepRequested, RapidColors.primary),
      'assigned' => (l10n.parcelStepAssigned, RapidColors.primary),
      'picked_up' => (l10n.parcelStepPickedUp, RapidColors.primary),
      'delivered' => (l10n.parcelStepDelivered, RapidColors.success),
      'returned' => (l10n.parcelStatusReturned, RapidColors.danger),
      _ => (l10n.parcelStatusCancelled, RapidColors.inkMuted),
    };
    final when = parcel.createdAt;
    return Material(
      color: RapidColors.surface2,
      borderRadius: RapidRadius.brLg,
      child: InkWell(
        borderRadius: RapidRadius.brLg,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: RapidColors.accentSoft, shape: BoxShape.circle),
                child: PhosphorIcon(PhosphorIconsRegular.package,
                    size: 20, color: RapidColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(parcel.dropoffLine ?? parcel.number ?? '#${parcel.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      [
                        parcel.number,
                        if (when != null)
                          MaterialLocalizations.of(context)
                              .formatShortDate(when),
                      ].whereType<String>().join(' · '),
                      style: RapidTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(label,
                        style:
                            RapidTextStyles.captionBold.copyWith(color: color)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(parcel.formattedFare,
                  style: RapidTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
