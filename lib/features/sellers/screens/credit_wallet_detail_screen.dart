import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/seller_credit_controller.dart';

class CreditWalletDetailScreen extends StatefulWidget {
  const CreditWalletDetailScreen({
    super.key,
    required this.vendorId,
    this.creditType,
  });

  final String vendorId;
  final String? creditType;

  @override
  State<CreditWalletDetailScreen> createState() =>
      _CreditWalletDetailScreenState();
}

class _CreditWalletDetailScreenState extends State<CreditWalletDetailScreen> {
  late final SellerCreditController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<SellerCreditController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadCreditWalletDetail(
        vendorId: widget.vendorId,
        creditType: widget.creditType,
      );
    });
  }

  String _value(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return '—';
    return value.toString();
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

  String _date(dynamic value) {
    if (value == null || value.toString().isEmpty) return '—';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();
    return MaterialLocalizations.of(context).formatFullDate(parsed.toLocal());
  }

  String _statusLabel(String value) {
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
      case 'overdue':
        return context.l10n.creditWalletOverdue;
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
      case 'overdue':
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
        title: Text(l10n.creditWalletDetailTitle),
        backgroundColor: RapidColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Obx(() {
        if (controller.creditWalletDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.creditWalletDetailError.value;
        final data = controller.creditWalletDetail.value;

        if (error != null && data == null) {
          return _errorState(
            l10n.creditWalletDetailFailed,
            () {
              controller.loadCreditWalletDetail(
                vendorId: widget.vendorId,
                creditType: widget.creditType,
              );
            },
          );
        }

        if (data == null) {
          return Center(child: Text(l10n.creditWalletDetailNotFound));
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadCreditWalletDetail(
            vendorId: widget.vendorId,
            creditType: widget.creditType,
          ),
          child: _buildContent(context, data),
        );
      }),
    );
  }

  Widget _errorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42, color: Colors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            ElevatedButton(
                onPressed: onRetry,
                child: Text(context.l10n.creditRequestsRetry)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> data) {
    final l10n = context.l10n;
    final vendor = data['vendor'] is Map
        ? Map<String, dynamic>.from(data['vendor'])
        : <String, dynamic>{};
    final wallets = _mapList(data['wallets']);
    final orders = _mapList(data['credit_orders']);
    final payments = _mapList(data['payment_history']);
    final currency =
        (wallets.isNotEmpty ? wallets.first['currency'] : 'INR').toString();
    final name = (vendor['name'] ?? widget.vendorId).toString();
    final available =
        data['available_balance'] ?? data['available_credit'] ?? 0;
    final outstanding =
        data['outstanding_dues'] ?? data['outstanding_amount'] ?? 0;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _buildBalanceCard(
          vendorName: name,
          creditType: widget.creditType,
          available: _amount(available, currency: currency),
          approved: _amount(data['approved_limit'], currency: currency),
          used: _amount(data['used_credit'], currency: currency),
          outstanding: _amount(outstanding, currency: currency),
        ),
        const SizedBox(height: 18),
        _section(
          title: l10n.creditWalletInformationTitle,
          children: [
            _infoRow(l10n.creditWalletVendorId,
                _value(vendor['id'] ?? widget.vendorId)),
            _infoRow(l10n.creditWalletVendorSlug, _value(vendor['slug'])),
            _infoRow(l10n.creditWalletKycStatus,
                _statusLabel(_value(data['kyc_status']))),
            _infoRow(l10n.creditWalletDueDate, _date(data['due_date'])),
            if (data['is_overdue'] == true)
              _infoRow(
                  l10n.creditWalletOverdueSince, _date(data['overdue_since'])),
          ],
        ),
        if (wallets.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: l10n.creditWalletAccountsTitle,
            children: [
              for (final wallet in wallets) ...[
                _infoRow(
                  '${l10n.creditWalletType} (${_value(wallet['credit_type']).toUpperCase()})',
                  _statusLabel(_value(wallet['wallet_status'])),
                ),
                _infoRow(l10n.creditWalletApprovedLimit,
                    _amount(wallet['approved_limit'], currency: currency)),
                _infoRow(l10n.creditWalletUsedCredit,
                    _amount(wallet['used_credit'], currency: currency)),
                _infoRow(l10n.creditWalletAvailableBalance,
                    _amount(wallet['available_credit'], currency: currency)),
                _infoRow(l10n.creditWalletOutstandingDues,
                    _amount(wallet['outstanding_amount'], currency: currency)),
                _infoRow(l10n.creditWalletDueDay,
                    _value(wallet['due_day_of_month'])),
                _infoRow(
                    l10n.creditWalletValidFrom, _date(wallet['valid_from'])),
                _infoRow(
                    l10n.creditWalletValidUntil, _date(wallet['valid_until'])),
                if (wallet['blocked_reason'] != null &&
                    wallet['blocked_reason'].toString().isNotEmpty)
                  _infoRow(l10n.creditWalletBlockedReason,
                      _value(wallet['blocked_reason'])),
                if (wallet != wallets.last) const Divider(height: 22),
              ],
            ],
          ),
        ],
        if (orders.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: l10n.creditWalletOrdersTitle,
            children: [
              for (final order in orders)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(_value(order['number'] ?? order['id']),
                      style: RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${l10n.creditWalletOrderTotal}: ${_amount(order['total'], currency: currency)}  ·  ${_value(order['status'])}'),
                  trailing: Text(
                      _amount(order['credit_amount'], currency: currency),
                      style: RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w800)),
                ),
            ],
          ),
        ],
        if (payments.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: l10n.creditWalletPaymentHistoryTitle,
            children: [
              for (final payment in payments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(
                      _amount(payment['amount'] ?? payment['paid_amount'],
                          currency: currency),
                      style: RapidTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${_date(payment['paid_at'] ?? payment['created_at'])}  ·  ${_value(payment['reference_id'] ?? payment['status'])}'),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _buildTransactions(context, currency),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: controller.creditWalletStatementsLoading.value
                ? null
                : _openStatements,
            icon: controller.creditWalletStatementsLoading.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download_outlined),
            label: Text(l10n.creditWalletDownloadStatement),
            style: OutlinedButton.styleFrom(
              foregroundColor: RapidColors.primary,
              side: BorderSide(color: RapidColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard({
    required String vendorName,
    required String? creditType,
    required String available,
    required String approved,
    required String used,
    required String outstanding,
  }) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(vendorName,
              style: RapidTextStyles.bodyMedium
                  .copyWith(fontWeight: FontWeight.w800)),
          if (creditType != null && creditType.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(creditType.toUpperCase(),
                style: RapidTextStyles.caption
                    .copyWith(color: RapidColors.inkMuted)),
          ],
          const SizedBox(height: 16),
          Text(l10n.creditWalletAvailableBalance,
              style: RapidTextStyles.caption
                  .copyWith(color: RapidColors.inkMuted)),
          const SizedBox(height: 4),
          Text(available,
              style: RapidTextStyles.price.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: RapidColors.success)),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                  child:
                      _balanceMetric(l10n.creditWalletApprovedLimit, approved)),
              Expanded(
                  child: _balanceMetric(l10n.creditWalletUsedCredit, used)),
              Expanded(
                  child: _balanceMetric(
                      l10n.creditWalletOutstandingDues, outstanding)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                RapidTextStyles.caption.copyWith(color: RapidColors.inkMuted)),
        const SizedBox(height: 4),
        Text(value,
            style: RapidTextStyles.bodyMedium
                .copyWith(fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _buildTransactions(BuildContext context, String currency) {
    final l10n = context.l10n;
    return Obx(() {
      final transactions = controller.creditWalletTransactions.toList();
      final loading = controller.creditWalletTransactionsLoading.value;
      final error = controller.creditWalletTransactionsError.value;

      return _section(
        title: l10n.creditWalletTransactionsTitle,
        trailing: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : null,
        children: [
          if (error != null && transactions.isEmpty)
            Text(l10n.creditWalletTransactionsFailed,
                style: RapidTextStyles.body)
          else if (transactions.isEmpty && loading)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator()))
          else if (transactions.isEmpty)
            Text(l10n.creditWalletTransactionsEmpty,
                style: RapidTextStyles.body)
          else
            for (final transaction in transactions)
              _transactionTile(context, transaction, currency),
        ],
      );
    });
  }

  Widget _transactionTile(
      BuildContext context, Map<String, dynamic> item, String currency) {
    final l10n = context.l10n;
    final label = (item['transaction_label'] ?? item['transaction_type'] ?? '')
        .toString()
        .replaceAll('_', ' ');
    final amount = _amount(item['amount'], currency: currency);
    final order = item['order_number'] ?? item['order_id'];
    final description = item['description']?.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: RapidColors.surface2,
                    borderRadius: BorderRadius.circular(11)),
                child: Icon(Icons.swap_horiz,
                    color: RapidColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: RapidTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(_date(item['created_at']),
                        style: RapidTextStyles.caption
                            .copyWith(color: RapidColors.inkMuted)),
                  ],
                ),
              ),
              Text(amount,
                  style: RapidTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(description,
                style: RapidTextStyles.caption
                    .copyWith(color: RapidColors.inkMuted)),
          ],
          if (order != null) _infoRow(l10n.creditWalletOrder, _value(order)),
          _infoRow(l10n.creditWalletBalanceBefore,
              _amount(item['balance_before'], currency: currency)),
          _infoRow(l10n.creditWalletBalanceAfter,
              _amount(item['balance_after'], currency: currency)),
          _infoRow(l10n.creditWalletOutstandingAfter,
              _amount(item['outstanding_after'], currency: currency)),
          if (item['reference_id'] != null)
            _infoRow(l10n.creditWalletReference, _value(item['reference_id'])),
          const Divider(height: 18),
        ],
      ),
    );
  }

  Future<void> _openStatements() async {
    final loaded =
        await controller.loadCreditWalletStatements(vendorId: widget.vendorId);
    if (!mounted) return;

    if (!loaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.creditWalletStatementsFailed)),
      );
      return;
    }

    final statements = controller.creditWalletStatements.toList();
    if (statements.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.creditWalletNoStatements)),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RapidColors.surface,
      builder: (sheetContext) {
        String? downloadingId;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.l10n.creditWalletStatementsTitle,
                        style: RapidTextStyles.sectionTitle),
                    const SizedBox(height: 12),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: statements.length,
                        separatorBuilder: (_, __) =>
                            Divider(color: RapidColors.border),
                        itemBuilder: (_, index) {
                          final statement = statements[index];
                          final id = (statement['id'] ??
                                  statement['statement_number'] ??
                                  index)
                              .toString();
                          final isDownloading = downloadingId == id;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.description_outlined),
                            title: Text(_value(statement['statement_number']),
                                style: RapidTextStyles.bodyMedium
                                    .copyWith(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                                '${_date(statement['period_start'])} – ${_date(statement['period_end'])}\n${_value(statement['status_label'] ?? statement['status'])}'),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip:
                                  context.l10n.creditWalletDownloadStatement,
                              onPressed: isDownloading
                                  ? null
                                  : () => _downloadStatement(
                                      statement,
                                      id,
                                      (value) => setSheetState(
                                          () => downloadingId = value)),
                              icon: isDownloading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : const Icon(Icons.download_outlined),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _downloadStatement(
    Map<String, dynamic> statement,
    String statementId,
    void Function(String?) setDownloading,
  ) async {
    setDownloading(statementId);

    try {
      final data = controller.creditWalletDetail.value ?? <String, dynamic>{};
      final vendor = data['vendor'] is Map
          ? Map<String, dynamic>.from(data['vendor'])
          : <String, dynamic>{};
      final currency = (statement['currency'] ?? 'INR').toString();
      final pdf = pw.Document();

      // The statements API returns JSON statement resources, not a PDF file.
      // Build a local PDF from the returned statement fields.
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (_) => [
            pw.Text('CREDIT WALLET STATEMENT',
                style:
                    pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 18),
            pw.Table.fromTextArray(
              headers: ['Field', 'Value'],
              data: [
                [
                  'Vendor',
                  _value(statement['vendor_name'] ??
                      vendor['name'] ??
                      widget.vendorId)
                ],
                ['Statement number', _value(statement['statement_number'])],
                ['Period start', _value(statement['period_start'])],
                ['Period end', _value(statement['period_end'])],
                [
                  'Opening balance',
                  _amount(statement['opening_balance'], currency: currency)
                ],
                [
                  'Total purchases',
                  _amount(statement['total_purchases'], currency: currency)
                ],
                [
                  'Total refunds',
                  _amount(statement['total_refunds'], currency: currency)
                ],
                [
                  'Total repayments',
                  _amount(statement['total_repayments'], currency: currency)
                ],
                [
                  'Closing outstanding',
                  _amount(statement['closing_outstanding'], currency: currency)
                ],
                [
                  'Minimum due',
                  _amount(statement['minimum_due'], currency: currency)
                ],
                ['Due date', _value(statement['due_date'])],
                [
                  'Status',
                  _value(statement['status_label'] ?? statement['status'])
                ],
                ['Generated at', _value(statement['generated_at'])],
                ['Paid at', _value(statement['paid_at'])],
              ],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellPadding: const pw.EdgeInsets.all(7),
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
            ),
          ],
        ),
      );

      final rawName =
          (statement['statement_number'] ?? 'credit-statement-$statementId')
              .toString();
      final safeName = rawName.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: '$safeName.pdf',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.l10n.creditWalletStatementDownloadFailed)),
        );
      }
    } finally {
      setDownloading(null);
    }
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Widget _section(
      {required String title,
      required List<Widget> children,
      Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w800))),
            if (trailing != null) trailing
          ]),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Text(label,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.inkMuted))),
          const SizedBox(width: 10),
          Expanded(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: RapidTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
