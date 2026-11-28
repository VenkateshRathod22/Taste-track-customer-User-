import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../../../core/money/money.dart';
import '../data/wallet_history_repository.dart';

class WalletController extends GetxController {
  final balance = 0.0.obs;
  final transactions = <WalletTransaction>[].obs;
  final gateways = <PaymentGatewayOption>[].obs;
  final isLoading = true.obs;
  final isPaying = false.obs;
  final error = ''.obs;

  /// History paging (`meta.last_page`), driven by the wallet screen's scroll.
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  int _page = 1;
  final _history = WalletHistoryRepository();

  /// The wallet's own currency (home market), from `/wallet`. Null until
  /// the first load, when amounts fall back to the browsing market.
  final currency = Rxn<CurrencyFormat>();

  /// Top-up bounds and quick picks for the wallet's market (`top_up`).
  final limits = WalletTopUpLimits.fallback.obs;

  /// Payment methods failed to load — the wallet still shows; only top-up
  /// is affected, with its own retry.
  final methodsError = ''.obs;

  /// Amount chosen on the top-up screen.
  final topUpAmount = 0.0.obs;

  /// True once the customer types their own amount, so the preset chips stop
  /// showing a selection that no longer matches.
  final isCustomAmount = false.obs;
  final customAmountError = ''.obs;
  final customAmountController = TextEditingController();

  /// Mirrors the server-side validation on /api/payments/top-up, which
  /// follows the wallet's market.
  double get minTopUp => limits.value.min;
  double get maxTopUp => limits.value.max;

  /// An amount in the wallet's currency.
  String money(num amount, {int? decimals}) =>
      Money.format(amount, decimals: decimals, currency: currency.value);

  final selectedGateway = Rxn<PaymentGatewayOption>();

  /// Activity filter on the wallet screen: all, money in, money out.
  final activityFilter = WalletActivityFilter.all.obs;

  List<WalletTransaction> get filteredTransactions =>
      switch (activityFilter.value) {
        WalletActivityFilter.all => transactions,
        WalletActivityFilter.moneyIn =>
          transactions.where((t) => t.isCredit).toList(),
        WalletActivityFilter.moneyOut =>
          transactions.where((t) => !t.isCredit).toList(),
      };

  PaymentRepository get _repo => Get.find<PaymentRepository>();
  PaymentService get _payments => Get.find<PaymentService>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// The wallet (balance + history) and the payment methods load side by
  /// side but fail separately: a gateway outage must not blank the balance.
  Future<void> load() async {
    isLoading.value = true;
    error.value = '';

    final methods = loadMethods();

    try {
      final wallet = await _history.fetch();

      balance.value = wallet.snapshot.balance;
      transactions.assignAll(wallet.snapshot.transactions);
      _page = wallet.currentPage;
      hasMore.value = wallet.hasMore;
      currency.value = wallet.snapshot.currencyFormat;
      limits.value = wallet.snapshot.topUp;
      _defaultAmount();
    } on ApiException catch (e) {
      // 401 means the session is gone, not that the server is unreachable —
      // conflating the two sends people debugging the wrong thing.
      error.value = e.statusCode == 401
          ? l10n.common2SessionExpired
          : '${l10n.walletLoadFailed} ${e.message}';
    } catch (_) {
      error.value = l10n.common2NetworkError;
    } finally {
      isLoading.value = false;
    }

    await methods;
  }

  /// Enabled gateways for top-up. Failures land in [methodsError].
  Future<void> loadMethods() async {
    methodsError.value = '';
    try {
      final methods = await _repo.fetchMethods();
      // A pay-later plan (Tabby) can't fund the wallet.
      final topUp = methods.gateways.where((g) => !g.ordersOnly).toList();
      gateways.assignAll(topUp);
      // `/wallet` is the main source; this covers a failed wallet load.
      currency.value ??= methods.walletCurrency;

      // Default to the first enabled gateway so the CTA is usable immediately.
      final selected = selectedGateway.value;
      if (selected == null ||
          !topUp.any((g) => g.gateway == selected.gateway)) {
        selectedGateway.value = topUp.isEmpty ? null : topUp.first;
      }
    } on ApiException catch (e) {
      methodsError.value =
          e.message.isNotEmpty ? e.message : l10n.common2NetworkError;
    } catch (_) {
      methodsError.value = l10n.common2NetworkError;
    }
  }

  /// Picks a middle preset once limits are known, unless the customer has
  /// already chosen (or typed) an amount that is still valid.
  void _defaultAmount() {
    if (isCustomAmount.value) return;
    final presets = limits.value.presets;
    final current = topUpAmount.value;
    if (!presets.contains(current)) {
      topUpAmount.value = presets.isEmpty
          ? limits.value.min
          : presets[presets.length > 2 ? 2 : presets.length - 1];
    }
    customAmountController.text = _amountText(topUpAmount.value);
  }

  /// "25" or "12.5" — how a picked amount reads in the amount field.
  String _amountText(double amount) => amount % 1 == 0
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(currency.value?.decimals ?? 2);

  /// Next page of history; a failure just stops quietly so the next scroll
  /// retries.
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final next = await _history.fetch(page: _page + 1);
      final seen = transactions.map((t) => t.id).toSet();
      transactions.addAll(
          next.snapshot.transactions.where((t) => !seen.contains(t.id)));
      _page = next.currentPage;
      hasMore.value = next.hasMore;
    } catch (_) {
      // Leave hasMore as is; scrolling again retries.
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// A preset chip: the amount field shows it, ready to edit.
  void setAmount(double amount) {
    topUpAmount.value = amount;
    isCustomAmount.value = false;
    customAmountError.value = '';
    customAmountController.text = _amountText(amount);
  }

  /// Free-text amount. Validated here so the CTA can't submit something the
  /// server will only reject after a round trip.
  void setCustomAmount(String raw) {
    isCustomAmount.value = true;
    final parsed = double.tryParse(raw.trim().replaceAll(',', ''));

    if (raw.trim().isEmpty) {
      customAmountError.value = '';
      topUpAmount.value = 0;
      return;
    }

    if (parsed == null) {
      customAmountError.value = l10n.walletInvalidAmount;
      topUpAmount.value = 0;
      return;
    }

    if (parsed < minTopUp) {
      customAmountError.value = l10n.walletMinTopUp(money(minTopUp));
      topUpAmount.value = 0;
      return;
    }

    if (parsed > maxTopUp) {
      customAmountError.value =
          l10n.walletMaxTopUp(money(maxTopUp, decimals: 0));
      topUpAmount.value = 0;
      return;
    }

    customAmountError.value = '';
    topUpAmount.value =
        double.parse(parsed.toStringAsFixed(currency.value?.decimals ?? 2));
  }

  @override
  void onClose() {
    customAmountController.dispose();
    super.onClose();
  }

  void selectGateway(PaymentGatewayOption option) =>
      selectedGateway.value = option;

  bool get canTopUp =>
      !isPaying.value &&
      selectedGateway.value != null &&
      customAmountError.value.isEmpty &&
      topUpAmount.value >= minTopUp;

  /// Runs the gateway flow — waiting on a payment the provider hasn't
  /// settled yet ("check again") — then reloads from the server so the
  /// balance shown is the one the server actually recorded, including a
  /// top-up that only settled on "Check again".
  Future<PaymentResult> topUp() async {
    final option = selectedGateway.value;

    if (option == null) {
      return PaymentResult.failure(l10n.walletChooseMethod);
    }

    isPaying.value = true;

    try {
      final result = await settleOrWaitForPayment(await _payments.topUp(
        amount: topUpAmount.value,
        option: option,
      ));

      // Still processing: reload too, so the pending top-up shows in the
      // history and the balance is current when it lands.
      if (result.succeeded || result.isUnsettled) {
        await load();
      }

      return result;
    } finally {
      isPaying.value = false;
    }
  }
}

enum WalletActivityFilter { all, moneyIn, moneyOut }
