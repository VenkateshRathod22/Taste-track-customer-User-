import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_customer/features/sellers/controllers/seller_credit_controller.dart';
import 'package:rapidmart_customer/features/sellers/screens/credit_requests_screen.dart';
import 'package:rapidmart_customer/features/sellers/screens/credit_wallet_detail_screen.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';

class CreditWalletsScreen extends StatefulWidget {
  const CreditWalletsScreen({super.key});

  @override
  State<CreditWalletsScreen> createState() => _CreditWalletsScreenState();
}

class _CreditWalletsScreenState extends State<CreditWalletsScreen> {
  late final SellerCreditController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<SellerCreditController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadCreditWallets();
    });
  }

  String _amount(dynamic value, {String currency = 'INR'}) {
    final number = value is num ? value : num.tryParse(value?.toString() ?? '');
    if (number == null) return '—';
    final formatted =
        number.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
    return currency.toUpperCase() == 'INR'
        ? '₹$formatted'
        : '$currency $formatted';
  }

  String _statusLabel(BuildContext context, String value) {
    switch (value.toLowerCase()) {
      case 'active':
        return context.l10n.creditWalletStatusActive;
      case 'blocked':
        return context.l10n.creditWalletStatusBlocked;
      case 'inactive':
        return context.l10n.creditWalletStatusInactive;
      case 'verified':
        return context.l10n.creditWalletStatusVerified;
      case 'pending':
        return context.l10n.creditWalletStatusPending;
      case 'rejected':
        return context.l10n.creditWalletStatusRejected;
      default:
        return value.replaceAll('_', ' ');
    }
  }

  Color _statusColor(String value) {
    switch (value.toLowerCase()) {
      case 'active':
      case 'verified':
        return RapidColors.success;
      case 'blocked':
      case 'rejected':
        return RapidColors.danger;
      default:
        return RapidColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: AppBar(
        title: Text(l10n.creditWalletsTitle),
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: l10n.creditRequestsTitle,
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Get.to(
              () => const CreditRequestsScreen(),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final loading = controller.creditWalletsLoading.value;
        final error = controller.creditWalletsError.value;
        final wallets = controller.creditWallets.toList();
        final summary =
            controller.creditWalletSummary.value ?? <String, dynamic>{};

        if (loading && wallets.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null && wallets.isEmpty) {
          return _MessageState(
            icon: Icons.error_outline,
            message: l10n.creditWalletsLoadFailed,
            actionLabel: l10n.creditRequestsRetry,
            onAction: controller.loadCreditWallets,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadCreditWallets,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              _buildSummary(context, summary),
              const SizedBox(height: 22),
              Text(l10n.creditWalletsTitle,
                  style: RapidTextStyles.sectionTitle),
              const SizedBox(height: 10),
              if (wallets.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 36),
                  child: _MessageState(
                    icon: Icons.account_balance_wallet_outlined,
                    message: l10n.creditWalletsEmpty,
                  ),
                )
              else
                for (final wallet in wallets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildWalletCard(context, wallet),
                  ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummary(BuildContext context, Map<String, dynamic> summary) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.creditWalletSummaryTitle,
              style: RapidTextStyles.bodyMedium
                  .copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _summaryValue(l10n.creditWalletTotalApproved,
                      _amount(summary['total_approved_credit']))),
              const SizedBox(width: 12),
              Expanded(
                  child: _summaryValue(l10n.creditWalletTotalUsed,
                      _amount(summary['total_used_credit']))),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _summaryValue(l10n.creditWalletTotalAvailable,
                      _amount(summary['total_available_credit']))),
              const SizedBox(width: 12),
              Expanded(
                  child: _summaryValue(l10n.creditWalletTotalOutstanding,
                      _amount(summary['total_outstanding']))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                RapidTextStyles.caption.copyWith(color: RapidColors.inkMuted)),
        const SizedBox(height: 5),
        Text(value,
            style: RapidTextStyles.bodyMedium
                .copyWith(fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _buildWalletCard(BuildContext context, Map<String, dynamic> wallet) {
    final l10n = context.l10n;
    final vendorId =
        (wallet['vendor_id'] ?? wallet['vendor_slug'] ?? '').toString();
    final vendorName = (wallet['vendor_name'] ?? vendorId).toString();
    final creditType = (wallet['credit_type'] ?? '').toString().toLowerCase();
    final currency = (wallet['currency'] ?? 'INR').toString();
    final status = (wallet['wallet_status'] ?? '').toString();
    final kycStatus = (wallet['kyc_status'] ?? '').toString();

    return Material(
      color: RapidColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: vendorId.isEmpty
            ? null
            : () => Get.to(() => CreditWalletDetailScreen(
                  vendorId: vendorId,
                  creditType: creditType.isEmpty ? null : creditType,
                )),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RapidColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _vendorAvatar(wallet['vendor_logo']?.toString()),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(vendorName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(
                            '${creditType.toUpperCase()}  ·  ${wallet['vendor_slug'] ?? vendorId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RapidTextStyles.caption
                                .copyWith(color: RapidColors.inkMuted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _metric(
                          l10n.creditWalletApprovedLimit,
                          _amount(wallet['approved_limit'],
                              currency: currency))),
                  Expanded(
                      child: _metric(l10n.creditWalletUsedCredit,
                          _amount(wallet['used_credit'], currency: currency))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _metric(
                          l10n.creditWalletAvailableBalance,
                          _amount(wallet['available_credit'],
                              currency: currency),
                          emphasized: true)),
                  Expanded(
                      child: _metric(
                          l10n.creditWalletOutstandingDues,
                          _amount(wallet['outstanding_amount'],
                              currency: currency))),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  _statusPill(
                      _statusLabel(context, status), _statusColor(status)),
                  const SizedBox(width: 7),
                  _statusPill('KYC: ${_statusLabel(context, kycStatus)}',
                      _statusColor(kycStatus)),
                  const Spacer(),
                  if (wallet['is_overdue'] == true)
                    Text(l10n.creditWalletOverdue,
                        style: RapidTextStyles.captionBold
                            .copyWith(color: RapidColors.danger)),
                ],
              ),
              if (wallet['due_date'] != null) ...[
                const SizedBox(height: 9),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                      '${l10n.creditWalletDueDate}: ${wallet['due_date']}',
                      style: RapidTextStyles.caption
                          .copyWith(color: RapidColors.inkMuted)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _vendorAvatar(String? logo) {
    return Container(
      width: 46,
      height: 46,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(13),
      ),
      child: logo == null || logo.isEmpty
          ? Icon(Icons.storefront_outlined, color: RapidColors.primary)
          : Image.network(
              logo,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.storefront_outlined, color: RapidColors.primary),
            ),
    );
  }

  Widget _metric(String label, String value, {bool emphasized = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                RapidTextStyles.caption.copyWith(color: RapidColors.inkMuted)),
        const SizedBox(height: 4),
        Text(value,
            style: RapidTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: emphasized ? RapidColors.success : RapidColors.ink,
            )),
      ],
    );
  }

  Widget _statusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(label,
          style: RapidTextStyles.captionBold.copyWith(color: color)),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: RapidColors.inkMuted),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center, style: RapidTextStyles.body),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
