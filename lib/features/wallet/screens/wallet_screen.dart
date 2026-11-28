import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/wallet_controller.dart';
import '../../home/widgets/page_shimmers.dart';
import '../../home/widgets/module_back_bar.dart';

/// The same deep card as Profile's wallet card, so the balance looks the
/// same wherever it shows.
const walletCardColor = Color(0xFF0E1B15);

/// Wallet: the balance card (Top up opens its own page), the invite row,
/// then activity grouped by day with an in / out filter. White sections on
/// grey bands, like checkout.
class WalletScreen extends GetView<WalletController> {
  const WalletScreen({super.key});

  /// Fetches the next history page when the list nears its end.
  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 300) controller.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface2,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              ColoredBox(
                color: RapidColors.surface,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ModuleBackBar(
                        title: l10n.paymentWallet,
                        trailingIcon: PhosphorIconsRegular.question,
                        onTrailingTap: () => AppNav.toHelp(),
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: _BalanceCard(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _PayInStoreRow(
                  onTap: () => AppNav.toNamed(AppRoutes.walletPayInStore)),
              Divider(height: 1, color: RapidColors.border),
              _InviteRow(onTap: () => AppNav.toNamed(AppRoutes.walletReferral)),
              const SizedBox(height: 8),
              Obx(() {
                if (controller.isLoading.value) {
                  return const _Section(
                    child: ListShimmer(
                      leadingSize: 36,
                      cards: false,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: 5,
                    ),
                  );
                }
                if (controller.error.value.isNotEmpty) {
                  return _Section(
                      child: LoadErrorInline(onRetry: controller.load));
                }
                if (controller.transactions.isEmpty) {
                  return const _HowItFills();
                }
                return _Activity(controller: controller);
              }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RapidColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: child,
    );
  }
}

class _BalanceCard extends GetView<WalletController> {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: walletCardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          // A quiet ring in the corner so the card isn't a flat slab.
          PositionedDirectional(
            end: -50,
            top: -60,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1), width: 24),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(() {
              final loading = controller.isLoading.value;
              final failed = controller.error.value.isNotEmpty;
              final balance = controller.balance.value;
              final code = controller.currency.value?.code;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.walletAvailableBalance.toUpperCase(),
                    style: RapidTextStyles.caption
                        .weight(FontWeight.w700)
                        .copyWith(
                          fontSize: 11.5,
                          letterSpacing: 0.3,
                          color: Colors.white.withValues(alpha: 0.62),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                loading || failed
                                    ? '—'
                                    : controller.money(balance),
                                style: RapidTextStyles.display
                                    .weight(FontWeight.w800)
                                    .copyWith(
                                      fontSize: 32,
                                      height: 1.1,
                                      letterSpacing: -0.8,
                                      color: Colors.white,
                                    ),
                              ),
                              if (code != null && !loading && !failed) ...[
                                const SizedBox(width: 6),
                                Text(
                                  code,
                                  style: RapidTextStyles.caption
                                      .weight(FontWeight.w600)
                                      .copyWith(
                                        fontSize: 12,
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _TopUpPill(
                          onTap: () => AppNav.toNamed(AppRoutes.walletTopUp)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    !loading && !failed && balance <= 0
                        ? l10n.walletBalanceEmptyHint
                        : l10n.walletBalanceHint,
                    style: RapidTextStyles.caption.copyWith(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TopUpPill extends StatelessWidget {
  const _TopUpPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PhosphorIcon(PhosphorIconsBold.plus,
                  size: 14, color: walletCardColor),
              const SizedBox(width: 6),
              Text(
                context.l10n.walletTopUp,
                style: RapidTextStyles.captionBold
                    .weight(FontWeight.w800)
                    .copyWith(fontSize: 13.5, color: walletCardColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Pay in store": show a QR at a store's till.
class _PayInStoreRow extends StatelessWidget {
  const _PayInStoreRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: RapidColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: RapidColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: PhosphorIcon(PhosphorIconsBold.qrCode,
                      size: 18, color: walletCardColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.walletPayInStore,
                        style: RapidTextStyles.bodyMedium
                            .weight(FontWeight.w700)
                            .copyWith(fontSize: 13.5)),
                    Text(l10n.walletPayInStoreHint,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              PhosphorIcon(context.forwardCaret,
                  size: 16, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// One slim row, not a banner.
class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: RapidColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: RapidColors.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: PhosphorIcon(PhosphorIconsFill.gift,
                      size: 18, color: RapidColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.profileInviteFriends,
                        style: RapidTextStyles.bodyMedium
                            .weight(FontWeight.w700)
                            .copyWith(fontSize: 13.5)),
                    Text(l10n.walletInviteHint,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              PhosphorIcon(context.forwardCaret,
                  size: 16, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItFills extends StatelessWidget {
  const _HowItFills();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget step(int n, String title, String body) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                    color: RapidColors.surface2, shape: BoxShape.circle),
                child: Center(
                  child: Text('$n',
                      style: RapidTextStyles.captionBold
                          .weight(FontWeight.w800)
                          .copyWith(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: RapidTextStyles.bodyMedium
                            .weight(FontWeight.w700)
                            .copyWith(fontSize: 13.5)),
                    Text(body,
                        style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.walletHowTitle,
                  style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
              const SizedBox(height: 4),
              step(1, l10n.walletHowTopUp, l10n.walletHowTopUpBody),
              step(2, l10n.walletHowRefunds, l10n.walletHowRefundsBody),
              step(3, l10n.walletHowInvites, l10n.walletHowInvitesBody),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          child: Row(
            children: [
              Expanded(child: Divider(color: RapidColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(l10n.walletNoActivity,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ),
              Expanded(child: Divider(color: RapidColors.border)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.controller});

  final WalletController controller;

  /// "Today", "Yesterday", else the date — the day groups.
  static String _dayLabel(BuildContext context, DateTime? at) {
    final l10n = context.l10n;
    if (at == null) return '';
    final local = at.toLocal();
    final now = DateTime.now();
    final day = DateTime(local.year, local.month, local.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return l10n.commonToday;
    if (diff == 1) return l10n.commonYesterday;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return local.year == now.year
        ? DateFormat.MMMd(locale).format(local)
        : DateFormat.yMMMd(locale).format(local);
  }

  // Its own Obx: the filter, rows and paging are read here, outside the
  // page's Obx.
  @override
  Widget build(BuildContext context) => Obx(() => _build(context));

  Widget _build(BuildContext context) {
    final l10n = context.l10n;
    final items = controller.filteredTransactions;
    final rows = <Widget>[];
    String? lastDay;
    for (final tx in items) {
      final day = _dayLabel(context, tx.at);
      if (day != lastDay) {
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 2),
          child: Text(day.toUpperCase(),
              style: RapidTextStyles.captionBold
                  .weight(FontWeight.w800)
                  .copyWith(
                      fontSize: 11.5,
                      letterSpacing: 0.4,
                      color: RapidColors.inkMuted)),
        ));
        lastDay = day;
      }
      rows.add(_TransactionRow(tx: tx, controller: controller));
    }

    return _Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.walletTransactions,
                    style: RapidTextStyles.sectionTitle.copyWith(fontSize: 15)),
              ),
              Text(l10n.walletBalanceAfterHint,
                  style: RapidTextStyles.caption.copyWith(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          _FilterTabs(controller: controller),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l10n.walletFilterEmpty,
                  textAlign: TextAlign.center, style: RapidTextStyles.caption),
            )
          else
            ...rows,
          if (controller.isLoadingMore.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
        ],
      ),
    );
  }
}

/// All / Money in / Money out, as a segmented control.
class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = controller.activityFilter.value;
    final tabs = [
      (WalletActivityFilter.all, l10n.walletFilterAll),
      (WalletActivityFilter.moneyIn, l10n.walletFilterIn),
      (WalletActivityFilter.moneyOut, l10n.walletFilterOut),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: RapidColors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (filter, label) in tabs)
            Expanded(
              child: Semantics(
                selected: filter == current,
                button: true,
                child: GestureDetector(
                  onTap: () => controller.activityFilter.value = filter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 30,
                    decoration: BoxDecoration(
                      color: filter == current
                          ? RapidColors.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: filter == current
                          ? const [
                              BoxShadow(
                                  color: Color(0x14101828),
                                  blurRadius: 2,
                                  offset: Offset(0, 1)),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 12.5,
                          color: filter == current
                              ? RapidColors.ink
                              : RapidColors.inkMuted,
                        ),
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

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.tx, required this.controller});

  final WalletTransaction tx;
  final WalletController controller;

  /// Icon and its tile colour, by the stable `type` (never the translated
  /// label).
  (IconData, Color, Color) _look() {
    return switch (tx.type) {
      'top_up' => (
          PhosphorIconsBold.plus,
          RapidColors.success,
          RapidColors.successSoft
        ),
      'order_refund' => (
          PhosphorIconsBold.arrowCounterClockwise,
          const Color(0xFF1D4ED8),
          const Color(0xFFEFF4FF)
        ),
      'referral' => (
          PhosphorIconsFill.gift,
          RapidColors.primary,
          RapidColors.accentSoft
        ),
      'order_payment' => (
          PhosphorIconsRegular.shoppingBag,
          RapidColors.ink,
          RapidColors.surface2
        ),
      _ when tx.orderNumber != null => (
          PhosphorIconsRegular.shoppingBag,
          RapidColors.ink,
          RapidColors.surface2
        ),
      _ => (
          tx.isCredit
              ? PhosphorIconsRegular.arrowDownLeft
              : PhosphorIconsRegular.arrowUpRight,
          RapidColors.ink,
          RapidColors.surface2
        ),
    };
  }

  String _subtitle(AppLocalizations l10n) {
    final base = tx.orderNumber != null
        ? l10n.orderPlacedNumber(tx.orderNumber!)
        : (tx.description ?? '');
    // Converted from the order's currency: say what it was there.
    final original = tx.originalAmountLabel;
    if (original == null) return base;
    final converted = l10n.walletConvertedFrom(original);
    return base.isEmpty ? converted : '$base · $converted';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, fg, bg) = _look();
    final subtitle = _subtitle(l10n);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: RapidColors.surface2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(10)),
            child: Center(child: PhosphorIcon(icon, size: 17, color: fg)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium
                        .weight(FontWeight.w700)
                        .copyWith(fontSize: 13.5)),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.caption.copyWith(fontSize: 11.5)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx.amountLabel,
                style: RapidTextStyles.price.weight(FontWeight.w800).copyWith(
                      fontSize: 13.5,
                      color:
                          tx.isCredit ? RapidColors.success : RapidColors.ink,
                    ),
              ),
              Text(
                controller.money(tx.balanceAfter),
                style: RapidTextStyles.caption
                    .weight(FontWeight.w600)
                    .copyWith(fontSize: 11, color: RapidColors.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
