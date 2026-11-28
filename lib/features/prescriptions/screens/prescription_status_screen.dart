import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../controllers/prescription_status_controller.dart';
import '../models/prescription.dart';
import '../models/prescription_file.dart';
import '../models/prescription_quote.dart';
import '../../../core/widgets/load_error.dart';
import '../widgets/prescription_status_chip.dart';
import '../widgets/prescription_status_shimmer.dart';

const _pharmacyBlue = Color(0xFF2563EB);

/// Where a prescription stands (docs/PRESCRIPTIONS.md): awaiting review,
/// approved (reusable until a date), a pharmacy quote to accept, rejected or
/// expired (upload again) — plus its pages and the orders it covered.
class PrescriptionStatusScreen extends GetView<PrescriptionStatusController> {
  const PrescriptionStatusScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see the route's binding in app_pages.dart).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(title: l10n.rxStatusTitle),
            Expanded(
              child: Obx(() {
                final prescription = controller.prescription.value;
                if (controller.isLoading.value && prescription == null) {
                  return const PrescriptionStatusShimmer();
                }
                if (prescription == null) {
                  return LoadErrorPage(onRetry: controller.load);
                }

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
                    children: [
                      _Header(prescription: prescription),
                      const SizedBox(height: 16),
                      if (prescription.isRejected || prescription.isExpired)
                        _ProblemCard(prescription: prescription)
                      else
                        _Timeline(prescription: prescription),
                      if (prescription.isApproved) ...[
                        const SizedBox(height: 12),
                        _ValidityCard(prescription: prescription),
                      ],
                      if (prescription.quote != null) ...[
                        const SizedBox(height: 16),
                        _QuoteCard(
                          controllerTag: controllerTag,
                          prescription: prescription,
                          quote: prescription.quote!,
                        ),
                      ],
                      if (prescription.files.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(l10n.rxYourFiles,
                            style: RapidTextStyles.sectionTitle
                                .copyWith(fontSize: 16)),
                        const SizedBox(height: 10),
                        _FilesGrid(files: prescription.files),
                      ],
                      if (prescription.orders.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(l10n.rxLinkedOrders,
                            style: RapidTextStyles.sectionTitle
                                .copyWith(fontSize: 16)),
                        const SizedBox(height: 8),
                        for (final order in prescription.orders)
                          _OrderRow(order: order),
                      ],
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      if (prescription.patient != null)
        l10n.rxForPatient(prescription.patient!.name),
      prescription.pharmacyName ??
          (prescription.anyNearbyPharmacy ? l10n.rxAnyNearbyPharmacy : null),
    ].whereType<String>().join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.rxListItemTitle('${prescription.id}'),
                  style: RapidTextStyles.sectionTitle.copyWith(fontSize: 18)),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(details, style: RapidTextStyles.caption),
              ],
            ],
          ),
        ),
        PrescriptionStatusChip(
          status: prescription.status,
          fallbackLabel: prescription.statusLabel,
        ),
      ],
    );
  }
}

enum _StepState { done, active, pending }

class _Timeline extends StatelessWidget {
  const _Timeline({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quote = prescription.quote;
    final quoted = quote != null;
    final reviewed = prescription.isApproved;
    final dateFormat = MaterialLocalizations.of(context);

    final lastTitle = prescription.isQuoteRequest
        ? l10n.rxStepQuoteReady
        : l10n.rxStepApproved;
    final lastBody = prescription.isQuoteRequest
        ? (quoted ? l10n.rxStepQuoteReadyBody : l10n.rxAwaitingQuote)
        : (prescription.validUntil != null
            ? l10n.rxStepApprovedUntil(
                dateFormat.formatMediumDate(prescription.validUntil!))
            : l10n.rxUsableForOrders);
    final lastDone =
        prescription.isQuoteRequest ? quote?.status == 'accepted' : reviewed;
    final lastActive =
        prescription.isQuoteRequest ? (quote?.isOpen ?? false) : false;

    return Column(
      children: [
        _TimelineStep(
          title: l10n.rxStepUploaded,
          description: l10n.rxStepUploadedBody,
          state: _StepState.done,
        ),
        _TimelineStep(
          title: l10n.rxStepReview,
          description: l10n.rxStepReviewBody,
          state: reviewed ? _StepState.done : _StepState.active,
        ),
        _TimelineStep(
          title: lastTitle,
          description: lastBody,
          state: lastDone
              ? _StepState.done
              : (lastActive || (reviewed && !prescription.isQuoteRequest))
                  ? _StepState.active
                  : _StepState.pending,
          isLast: true,
        ),
      ],
    );
  }
}

class _ValidityCard extends StatelessWidget {
  const _ValidityCard({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = [
      if (prescription.validUntil != null)
        l10n.rxValidUntil(MaterialLocalizations.of(context)
            .formatMediumDate(prescription.validUntil!)),
      if (prescription.usesLeft != null)
        l10n.rxUsesLeft(prescription.usesLeft!),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.successSoft,
        borderRadius: RapidRadius.brLg,
      ),
      child: Row(
        children: [
          PhosphorIcon(PhosphorIconsFill.sealCheck,
              size: 22, color: RapidColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    prescription.isUsable
                        ? l10n.rxUsableForOrders
                        : l10n.rxUsedUp,
                    style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14)),
                if (lines.isNotEmpty)
                  Text(lines.join(' · '),
                      style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title =
        prescription.isExpired ? l10n.rxExpiredTitle : l10n.rxRejectedTitle;
    final body = prescription.isExpired
        ? l10n.rxExpiredBody
        : (prescription.rejectionReason?.isNotEmpty ?? false)
            ? prescription.rejectionReason!
            : l10n.rxRejectedBody;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.dangerSoft,
        borderRadius: RapidRadius.brXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PhosphorIcon(PhosphorIconsFill.xCircle,
                  size: 20, color: RapidColors.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(color: RapidColors.danger)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: RapidTextStyles.caption.copyWith(height: 1.4)),
          if (prescription.canReupload) ...[
            const SizedBox(height: 14),
            RapidButton(
              label: l10n.rxUploadAgain,
              onPressed: () => AppNav.offNamed(AppRoutes.prescriptionUpload),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteCard extends GetView<PrescriptionStatusController> {
  const _QuoteCard({
    required this.controllerTag,
    required this.prescription,
    required this.quote,
  });

  final String controllerTag;
  final Prescription prescription;
  final PrescriptionQuote quote;

  @override
  String? get tag => controllerTag;

  Future<void> _decline(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.rxQuoteDeclineConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.rxQuoteDecline)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await controller.declineQuote();
    if (!context.mounted) return;
    RapidToast.outcome(error, success: l10n.rxQuoteDeclined);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = CurrencyFormat.resolve(quote.currency);
    String money(double value) => Money.format(value, currency: currency);

    final statusNote = switch (quote.status) {
      'accepted' => l10n.rxQuoteAccepted,
      'declined' => l10n.rxQuoteDeclined,
      'expired' => l10n.rxQuoteExpired,
      _ => quote.isOpen ? null : l10n.rxQuoteExpired,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _pharmacyBlue.withValues(alpha: 0.05),
        borderRadius: RapidRadius.brXl,
        border: Border.all(color: _pharmacyBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            quote.pharmacyName != null
                ? l10n.rxQuoteFrom(quote.pharmacyName!)
                : l10n.rxPharmacistQuote,
            style: RapidTextStyles.bodyMedium.copyWith(fontSize: 15),
          ),
          if (quote.isOpen && quote.validUntil != null)
            Text(
              l10n.rxQuoteValidUntil(MaterialLocalizations.of(context)
                  .formatShortDate(quote.validUntil!)),
              style: RapidTextStyles.caption.copyWith(fontSize: 12),
            ),
          const SizedBox(height: 12),
          for (final item in quote.items)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item.qty}×',
                      style: RapidTextStyles.captionBold
                          .copyWith(color: RapidColors.ink)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: RapidTextStyles.body.copyWith(
                              fontSize: 13.5,
                              decoration: item.orderable
                                  ? null
                                  : TextDecoration.lineThrough,
                            )),
                        if (!item.orderable)
                          Text(l10n.rxQuoteUnavailable,
                              style: RapidTextStyles.caption.copyWith(
                                  fontSize: 12, color: RapidColors.danger)),
                        if (item.isSubstitute && item.substituteFor != null)
                          Text(l10n.rxQuoteInsteadOf(item.substituteFor!),
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12)),
                        if (item.note != null && item.note!.isNotEmpty)
                          Text(item.note!,
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  if (item.orderable)
                    Text(money(item.lineTotal),
                        style: RapidTextStyles.bodyMedium
                            .copyWith(fontSize: 13.5)),
                ],
              ),
            ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                  child: Text(l10n.rxQuoteItemsSubtotal,
                      style: RapidTextStyles.bodyMedium)),
              Text(money(quote.subtotal), style: RapidTextStyles.priceLg),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.rxQuoteFeesNote,
              style: RapidTextStyles.caption.copyWith(fontSize: 12)),
          if (quote.notes != null && quote.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(quote.notes!,
                style: RapidTextStyles.caption.copyWith(height: 1.4)),
          ],
          if (statusNote != null) ...[
            const SizedBox(height: 12),
            Text(statusNote,
                style: RapidTextStyles.captionBold
                    .copyWith(color: RapidColors.inkMuted)),
          ],
          if (quote.isOpen) ...[
            const SizedBox(height: 14),
            RapidButton(
              label: l10n.rxQuoteCheckout,
              // Reload once the checkout closes (or is replaced by the order
              // screen), so an accepted quote stops offering checkout here.
              onPressed: () async {
                final status = controller;
                await AppNav.toNamed(AppRoutes.prescriptionQuoteCheckoutWithId(
                    '${prescription.id}'));
                if (!status.isClosed) status.load();
              },
            ),
            const SizedBox(height: 6),
            Obx(() => RapidButton(
                  label: l10n.rxQuoteDecline,
                  variant: RapidButtonVariant.ghost,
                  loading: controller.isDeclining.value,
                  onPressed: controller.isDeclining.value
                      ? null
                      : () => _decline(context),
                )),
          ],
        ],
      ),
    );
  }
}

class _FilesGrid extends StatelessWidget {
  const _FilesGrid({required this.files});

  final List<PrescriptionFile> files;

  Future<void> _open(BuildContext context, PrescriptionFile file) async {
    if (file.isPdf) {
      await launchUrl(Uri.parse(file.fileUrl),
          mode: LaunchMode.externalApplication);
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PrescriptionImageViewer(url: file.fileUrl),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final file in files)
          Semantics(
            button: true,
            label: context.l10n.rxOpenPage,
            child: GestureDetector(
              onTap: () => _open(context, file),
              child: ClipRRect(
                borderRadius: RapidRadius.brMd,
                child: Container(
                  width: 84,
                  height: 108,
                  color: RapidColors.surface2,
                  child: file.isPdf
                      ? const Center(
                          child: PhosphorIcon(PhosphorIconsFill.filePdf,
                              size: 30, color: _pharmacyBlue))
                      : Image.network(
                          file.fileUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                              child: PhosphorIcon(PhosphorIconsRegular.image,
                                  size: 26, color: _pharmacyBlue)),
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A prescription page, full screen with pinch-zoom.
class PrescriptionImageViewer extends StatelessWidget {
  const PrescriptionImageViewer({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(child: Image.network(url, fit: BoxFit.contain)),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final PrescriptionOrderRef order;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: RapidRadius.brMd,
      onTap: () => AppNav.toOrderTracking('${order.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const PhosphorIcon(PhosphorIconsRegular.receipt,
                size: 20, color: _pharmacyBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.number,
                      style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14)),
                  Text(
                    [order.statusLabel, order.storeName]
                        .whereType<String>()
                        .where((s) => s.isNotEmpty)
                        .join(' · '),
                    style: RapidTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              Money.format(order.total,
                  currency: CurrencyFormat.resolve(order.currency)),
              style: RapidTextStyles.bodyMedium.copyWith(fontSize: 13.5),
            ),
            const SizedBox(width: 6),
            PhosphorIcon(context.forwardCaret,
                size: 14, color: RapidColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.description,
    required this.state,
    this.isLast = false,
  });

  final String title;
  final String description;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepState.done;
    final isActive = state == _StepState.active;
    final color = isDone || isActive ? _pharmacyBlue : RapidColors.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isDone ? _pharmacyBlue : RapidColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: isDone
                    ? const Center(
                        child: PhosphorIcon(PhosphorIconsBold.check,
                            size: 12, color: Colors.white))
                    : isActive
                        ? Center(
                            child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                    color: _pharmacyBlue,
                                    shape: BoxShape.circle)))
                        : null,
              ),
              if (!isLast)
                Expanded(
                    child: Container(
                        width: 2,
                        color: isDone ? _pharmacyBlue : RapidColors.border)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: RapidTextStyles.bodyMedium.copyWith(
                      color: state == _StepState.pending
                          ? RapidColors.inkMuted
                          : RapidColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(description,
                      style: RapidTextStyles.caption.copyWith(height: 1.35)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
