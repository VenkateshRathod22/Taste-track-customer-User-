import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/seller_credit_controller.dart';

class CreditRequestDetailScreen extends StatefulWidget {
  const CreditRequestDetailScreen({
    super.key,
    required this.requestId,
  });

  final int requestId;

  @override
  State<CreditRequestDetailScreen> createState() =>
      _CreditRequestDetailScreenState();
}

class _CreditRequestDetailScreenState extends State<CreditRequestDetailScreen> {
  late final SellerCreditController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.find<SellerCreditController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchCreditRequestDetail(
        requestId: widget.requestId,
      );
    });
  }

  String _value(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '—';
    }

    return value.toString();
  }

  String _amount(dynamic value) {
    if (value == null) return '—';

    final number = value is num ? value : num.tryParse(value.toString());

    if (number == null) return '—';

    return '₹${number.toStringAsFixed(0)}';
  }

  String _date(BuildContext context, dynamic value) {
    if (value == null) return '—';

    final parsed = DateTime.tryParse(value.toString());

    if (parsed == null) return value.toString();

    return MaterialLocalizations.of(context).formatFullDate(
      parsed.toLocal(),
    );
  }

  String _statusLabel(BuildContext context, String status) {
    final l10n = context.l10n;

    switch (status.toLowerCase()) {
      case 'pending':
        return l10n.creditRequestStatusPending;
      case 'approved':
        return l10n.creditRequestStatusApproved;
      case 'rejected':
        return l10n.creditRequestStatusRejected;
      case 'cancelled':
        return l10n.creditRequestStatusCancelled;
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return RapidColors.success;
      case 'rejected':
      case 'cancelled':
        return RapidColors.danger;
      case 'pending':
      default:
        return RapidColors.warning;
    }
  }

  Future<void> _confirmCancelRequest() async {
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = dialogContext.l10n;

        return AlertDialog(
          title: Text(dialogL10n.creditRequestCancelConfirmTitle),
          content: Text(dialogL10n.creditRequestCancelConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogL10n.creditRequestKeepButton),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: RapidColors.danger,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(dialogL10n.creditRequestCancelButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await controller.cancelCreditRequest(
      requestId: widget.requestId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? l10n.creditRequestCancelSuccess
              : controller.creditRequestCancelError.value ??
                  l10n.creditRequestCancelFailed,
        ),
      ),
    );
  }

  Widget _buildCancelRequestButton() {
    return Obx(() {
      final request = controller.creditRequestDetail.value;
      final status = (request?['status'] ?? '').toString().toLowerCase();

      // Only pending requests can be cancelled from this screen.
      if (status != 'pending') {
        return const SizedBox.shrink();
      }

      final isCancelling = controller.creditRequestCancelLoading.value;

      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: isCancelling ? null : _confirmCancelRequest,
          icon: isCancelling
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.cancel_outlined),
          label: Text(
            isCancelling
                ? context.l10n.creditRequestCancelling
                : context.l10n.creditRequestCancelButton,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: RapidColors.danger,
            side: BorderSide(color: RapidColors.danger),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        title: Text(l10n.creditRequestDetailTitle),
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Obx(() {
        if (controller.creditRequestDetailLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final error = controller.creditRequestDetailError.value;

        if (error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.creditRequestDetailLoadFailed,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      controller.fetchCreditRequestDetail(
                        requestId: widget.requestId,
                      );
                    },
                    child: Text(l10n.creditRequestsRetry),
                  ),
                ],
              ),
            ),
          );
        }

        final data = controller.creditRequestDetail.value;

        if (data == null) {
          return Center(
            child: Text(l10n.creditRequestDetailNotFound),
          );
        }

        return _buildDetails(context, data);
      }),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final l10n = context.l10n;

    final vendor = data['vendor'] is Map
        ? Map<String, dynamic>.from(data['vendor'])
        : <String, dynamic>{};

    final vendorName =
        data['vendor_name'] ?? vendor['name'] ?? data['vendor_id'];

    final vendorCity = data['vendor_city'] ?? vendor['city'];

    final status = (data['status'] ?? 'pending').toString();

    final requestedAmount = data['requested_amount'] ?? data['amount'];

    final creditType = data['credit_type'] ?? data['credits_type'];

    final approvedAmount = data['approved_amount'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RapidColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.creditRequestNumber(
                        '${data['id'] ?? widget.requestId}',
                      ),
                      style: RapidTextStyles.captionBold,
                    ),
                  ),
                  _statusBadge(
                    _statusLabel(context, status),
                    _statusColor(status),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                l10n.creditRequestsRequestedAmount,
                style: RapidTextStyles.caption.copyWith(
                  color: RapidColors.inkMuted,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _amount(requestedAmount),
                style: RapidTextStyles.price.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _amountInfo(
                      l10n.creditRequestsApprovedAmount,
                      approvedAmount == null
                          ? l10n.creditRequestNotApprovedYet
                          : _amount(approvedAmount),
                    ),
                  ),
                  Expanded(
                    child: _amountInfo(
                      l10n.creditRequestsTypeFilter,
                      _value(creditType).toUpperCase(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _section(
          context,
          title: l10n.creditRequestVendorDetails,
          children: [
            _infoRow(
              l10n.creditRequestVendorName,
              _value(vendorName),
            ),
            _infoRow(
              l10n.creditRequestVendorId,
              _value(data['vendor_id']),
            ),
            if (vendorCity != null)
              _infoRow(
                l10n.creditRequestVendorCity,
                _value(vendorCity),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _section(
          context,
          title: l10n.creditRequestInformation,
          children: [
            _infoRow(
              l10n.creditRequestNumberLabel,
              _value(data['id'] ?? widget.requestId),
            ),
            _infoRow(
              l10n.creditRequestsTypeFilter,
              _value(creditType).toUpperCase(),
            ),
            _infoRow(
              l10n.creditRequestsRequestedAmount,
              _amount(requestedAmount),
            ),
            _infoRow(
              l10n.creditRequestsApprovedAmount,
              approvedAmount == null
                  ? l10n.creditRequestNotApprovedYet
                  : _amount(approvedAmount),
            ),
            _infoRow(
              l10n.creditRequestStatus,
              _statusLabel(context, status),
            ),
            _infoRow(
              l10n.creditRequestRequestedAt,
              _date(context, data['requested_at'] ?? data['created_at']),
            ),
            _infoRow(
              l10n.creditRequestReviewedAt,
              _date(context, data['reviewed_at']),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _section(
          context,
          title: l10n.creditRequestRemarks,
          children: [
            Text(
              _value(data['remarks'])
                  .replaceAll('—', l10n.creditRequestNoRemarks),
              style: RapidTextStyles.body,
            ),
          ],
        ),
        if (data['rejection_reason'] != null &&
            data['rejection_reason'].toString().trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RapidColors.dangerSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.creditRequestRejectionReason,
                  style: RapidTextStyles.captionBold.copyWith(
                    color: RapidColors.danger,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data['rejection_reason'].toString(),
                  style: RapidTextStyles.body,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        _buildCancelRequestButton(),
      ],
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: RapidTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: RapidTextStyles.caption.copyWith(
                color: RapidColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: RapidTextStyles.caption.copyWith(
            color: RapidColors.inkMuted,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: RapidTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: RapidTextStyles.captionBold.copyWith(
          color: color,
        ),
      ),
    );
  }
}
