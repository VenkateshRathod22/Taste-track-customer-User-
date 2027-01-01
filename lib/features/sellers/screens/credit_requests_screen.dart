import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/seller_credit_controller.dart';
import 'credit_request_detail_screen.dart';

class CreditRequestsScreen extends StatefulWidget {
  const CreditRequestsScreen({super.key});

  @override
  State<CreditRequestsScreen> createState() => _CreditRequestsScreenState();
}

class _CreditRequestsScreenState extends State<CreditRequestsScreen> {
  late final SellerCreditController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.find<SellerCreditController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadCreditRequests(reset: true);
    });
  }

  String _amount(dynamic value) {
    if (value == null) return '—';

    final number = value is num ? value : num.tryParse(value.toString());

    if (number == null) return '—';

    return '₹${number.toStringAsFixed(0)}';
  }

  String _statusLabel(
    BuildContext context,
    String status,
  ) {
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

  Future<void> _openDetail(Map<String, dynamic> request) async {
    final rawId = request['id'];
    final requestId =
        rawId is num ? rawId.toInt() : int.tryParse(rawId?.toString() ?? '');

    if (requestId == null || requestId <= 0) {
      return;
    }

    await Get.to(
      () => CreditRequestDetailScreen(
        requestId: requestId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        title: Text(l10n.creditRequestsTitle),
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Obx(() {
        final loading = controller.creditRequestsLoading.value;
        final error = controller.creditRequestsError.value;
        final vendors = controller.creditVendorSummaries;

        if (loading && vendors.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (error != null && vendors.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 42,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.creditRequestsLoadFailed,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: controller.refreshCreditRequests,
                    child: Text(l10n.creditRequestsRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshCreditRequests,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              _buildSummary(context),
              const SizedBox(height: 18),
              _buildFilters(context),
              const SizedBox(height: 18),
              if (vendors.isEmpty)
                _buildEmptyState(context)
              else ...[
                Text(
                  l10n.creditRequestsVendorsTitle,
                  style: RapidTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                for (final vendor in vendors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildVendorCard(context, vendor),
                  ),
                if (controller.hasMoreCreditRequests.value)
                  Center(
                    child: OutlinedButton(
                      onPressed: controller.creditRequestsLoadingMore.value
                          ? null
                          : controller.loadMoreCreditRequests,
                      child: controller.creditRequestsLoadingMore.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(l10n.creditRequestsLoadMore),
                    ),
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final l10n = context.l10n;

    return Obx(() {
      final summary = controller.creditRequestSummary.value ?? {};

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RapidColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.creditRequestsSummaryTitle,
              style: RapidTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _summaryValue(
                  l10n.creditRequestsTotal,
                  '${summary['total_requests'] ?? 0}',
                ),
                _summaryValue(
                  l10n.creditRequestsVendors,
                  '${summary['vendors_requested_count'] ?? 0}',
                ),
              ],
            ),
            const Divider(height: 26),
            Row(
              children: [
                _summaryValue(
                  l10n.creditRequestsRequestedAmount,
                  _amount(summary['total_requested_amount'] ?? 0),
                ),
                _summaryValue(
                  l10n.creditRequestsApprovedAmount,
                  _amount(summary['total_approved_amount'] ?? 0),
                ),
              ],
            ),
            const Divider(height: 26),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _countChip(
                  l10n.creditRequestStatusPending,
                  summary['pending_count'],
                  RapidColors.warning,
                ),
                _countChip(
                  l10n.creditRequestStatusApproved,
                  summary['approved_count'],
                  RapidColors.success,
                ),
                _countChip(
                  l10n.creditRequestStatusRejected,
                  summary['rejected_count'],
                  RapidColors.danger,
                ),
                _countChip(
                  l10n.creditRequestStatusCancelled,
                  summary['cancelled_count'],
                  RapidColors.inkMuted,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _summaryValue(String title, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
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
      ),
    );
  }

  Widget _countChip(String label, dynamic count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: ${count ?? 0}',
        style: RapidTextStyles.captionBold.copyWith(
          color: color,
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: Obx(
            () => _filterDropdown(
              label: l10n.creditRequestsStatusFilter,
              value: controller.creditRequestStatusFilter.value,
              items: {
                'all': l10n.creditRequestsAll,
                'pending': l10n.creditRequestStatusPending,
                'approved': l10n.creditRequestStatusApproved,
                'rejected': l10n.creditRequestStatusRejected,
                'cancelled': l10n.creditRequestStatusCancelled,
              },
              onChanged: controller.setCreditRequestStatusFilter,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(
            () => _filterDropdown(
              label: l10n.creditRequestsTypeFilter,
              value: controller.creditTypeFilter.value,
              items: {
                'all': l10n.creditRequestsAll,
                'b2b': 'B2B',
                'b2c': 'B2C',
              },
              onChanged: controller.setCreditTypeFilter,
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterDropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String> onChanged,
  }) {
    // Always ensure the selected value exists.
    final selectedValue = items.containsKey(value) ? value : 'all';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: RapidTextStyles.caption.copyWith(
            color: RapidColors.inkMuted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: RapidColors.surface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: RapidColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: RapidColors.inkMuted,
              ),
              items: items.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium,
                  ),
                );
              }).toList(),
              onChanged: (nextValue) {
                if (nextValue == null || nextValue == selectedValue) {
                  return;
                }

                onChanged(nextValue);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVendorCard(
    BuildContext context,
    Map<String, dynamic> vendor,
  ) {
    final l10n = context.l10n;

    final name =
        (vendor['vendor_name'] ?? vendor['vendor_id'] ?? '').toString();

    final city = vendor['vendor_city']?.toString() ?? '';
    final logo = vendor['vendor_logo']?.toString() ?? '';
    final requests = vendor['requests'] is List
        ? (vendor['requests'] as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList()
        : <Map<String, dynamic>>[];

    final latestStatus = vendor['latest_status']?.toString() ?? 'pending';

    return Container(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RapidColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: RapidColors.surface2,
                  backgroundImage: logo.isNotEmpty ? NetworkImage(logo) : null,
                  child: logo.isEmpty
                      ? Icon(
                          Icons.storefront_outlined,
                          color: RapidColors.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (city.isNotEmpty) city,
                          '${vendor['requests_count'] ?? requests.length} ${l10n.creditRequestsCount}',
                        ].join(' · '),
                        style: RapidTextStyles.caption.copyWith(
                          color: RapidColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(
                  _statusLabel(context, latestStatus),
                  _statusColor(latestStatus),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _summaryValue(
                  l10n.creditRequestsRequestedAmount,
                  _amount(vendor['total_requested_amount']),
                ),
                _summaryValue(
                  l10n.creditRequestsApprovedAmount,
                  _amount(vendor['total_approved_amount']),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              l10n.creditRequestsIndividualRequests,
              style: RapidTextStyles.captionBold,
            ),
            const SizedBox(height: 8),
            if (requests.isEmpty)
              Text(
                l10n.creditRequestsNoIndividualRequests,
                style: RapidTextStyles.caption,
              )
            else
              for (final request in requests)
                _buildRequestRow(context, request),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestRow(
    BuildContext context,
    Map<String, dynamic> request,
  ) {
    final type = (request['credit_type'] ?? request['credits_type'] ?? '')
        .toString()
        .toUpperCase();

    final status = (request['status'] ?? 'pending').toString();

    final amount = request['requested_amount'] ?? request['amount'];

    final statusLabel =
        request['status_label']?.toString() ?? _statusLabel(context, status);

    return InkWell(
      onTap: () => _openDetail(request),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: RapidColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ' #${request['id'] ?? '—'}  ·  $type',
                    style: RapidTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _amount(amount),
                    style: RapidTextStyles.caption.copyWith(
                      color: RapidColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            _statusBadge(
              statusLabel,
              _statusColor(status),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right,
              color: RapidColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: RapidTextStyles.captionBold.copyWith(
          fontSize: 11,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 54,
            color: RapidColors.inkMuted,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.creditRequestsEmptyTitle,
            style: RapidTextStyles.sectionTitle,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.creditRequestsEmptyBody,
            textAlign: TextAlign.center,
            style: RapidTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
