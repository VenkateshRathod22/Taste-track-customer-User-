import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart' show CouponData;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../home/widgets/rapid_shimmer.dart';
import '../../screens/data/screen_services.dart';
import '../data/coupon_repository.dart';
import '../../home/widgets/module_back_bar.dart';

/// Profile → My coupons: coupons granted to the customer (referral rewards,
/// admin / campaign grants). "Use" copies the personal code and remembers it
/// so the next checkout pre-fills it — the same path as the coupon strip
/// (docs/ENGAGEMENT.md §Coupons).
class MyCouponsScreen extends StatefulWidget {
  const MyCouponsScreen({super.key});

  static const route = '/coupons';

  @override
  State<MyCouponsScreen> createState() => _MyCouponsScreenState();
}

class _MyCouponsScreenState extends State<MyCouponsScreen> {
  List<UserCouponItem>? _coupons;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final coupons = await Get.find<CouponRepository>().fetch();
      if (mounted) setState(() => _coupons = coupons);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _use(UserCouponItem coupon) {
    final code = coupon.code;
    if (code == null) return;
    Clipboard.setData(ClipboardData(text: code)).catchError((Object _) {});
    ScreenServices.couponMemory?.remember(CouponData(
      promotionId: 0,
      code: code,
      title: coupon.title,
      expiresAt: coupon.expiresAt,
    ));
    RapidToast.success(context.l10n.engCouponCopied(code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final coupons = _coupons;

    Widget body;
    if (coupons == null && !_failed) {
      body = const _CouponsShimmer();
    } else if (coupons == null) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 48),
          LoadErrorPage(onRetry: _load),
        ],
      );
    } else if (coupons.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(32, 80, 32, 32),
        children: [
          PhosphorIcon(PhosphorIconsRegular.ticket,
              size: 48, color: RapidColors.inkMuted),
          const SizedBox(height: 16),
          Text(l10n.engCouponsEmptyTitle,
              style: RapidTextStyles.heading, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(l10n.engCouponsEmptyBody,
              style: RapidTextStyles.caption, textAlign: TextAlign.center),
        ],
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: coupons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) =>
            _CouponCard(coupon: coupons[i], onUse: () => _use(coupons[i])),
      );
    }

    return Scaffold(
      backgroundColor: RapidColors.surface,
      appBar: PageBar(title: l10n.engCouponsTitle),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}

/// First load: ticket-shaped rows like [_CouponCard] — the code stub, then
/// the offer, its name and terms.
class _CouponsShimmer extends StatelessWidget {
  const _CouponsShimmer();

  @override
  Widget build(BuildContext context) {
    return RapidShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => Container(
          height: 96,
          decoration: BoxDecoration(
            border: Border.all(color: RapidColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 78,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShimmerBlock(width: 28, height: 28, radius: 8),
                    SizedBox(height: 10),
                    ShimmerBlock(width: 54, height: 16, radius: 6),
                  ],
                ),
              ),
              Container(width: 1, color: RapidColors.border),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FractionallySizedBox(
                        widthFactor: i.isEven ? 0.55 : 0.4,
                        child: const ShimmerBlock(height: 15, radius: 6),
                      ),
                      const SizedBox(height: 8),
                      const FractionallySizedBox(
                        widthFactor: 0.7,
                        child: ShimmerBlock(height: 11, radius: 6),
                      ),
                      const SizedBox(height: 10),
                      const FractionallySizedBox(
                        widthFactor: 0.5,
                        child: ShimmerBlock(height: 11, radius: 6),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One granted coupon as the app's notched voucher ticket — the same card
/// as the Home coupon strip and checkout: code on the stub, the offer and
/// its terms on the body, a copy button while it can still be used.
class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon, required this.onUse});

  final UserCouponItem coupon;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final available = coupon.isAvailable;
    final status = switch (coupon.state) {
      'used' => l10n.engCouponUsed,
      'expired' => l10n.engCouponExpired,
      'ended' => l10n.engCouponEnded,
      _ => null,
    };
    final referral = coupon.source == 'referral';
    // The offer ("15% off") leads; the coupon's name and cap follow.
    final title = coupon.discountLabel ?? coupon.title;
    final subtitle = [
      if (coupon.discountLabel != null && coupon.title.isNotEmpty) coupon.title,
      if (coupon.maxDiscountLabel != null)
        l10n.engCouponMaxDiscount(coupon.maxDiscountLabel!),
    ].join(' · ');
    final accent = available ? RapidColors.primary : RapidColors.inkMuted;

    final ticket = RapidVoucherTicket(
      code: coupon.code ?? '—',
      title: title,
      subtitle: subtitle.isEmpty ? coupon.description : subtitle,
      leading: Center(
        child: PhosphorIcon(
          referral ? PhosphorIconsFill.gift : PhosphorIconsFill.sealPercent,
          size: 24,
          color: accent,
        ),
      ),
      facts: [
        if (coupon.minSpendLabel != null)
          RapidTicketFact(l10n.screenMinSpend, coupon.minSpendLabel!),
        if (available && coupon.expiresAt != null)
          RapidTicketFact(l10n.screenExpiresLabel,
              DateFormat.yMMMd(locale).format(coupon.expiresAt!.toLocal())),
      ],
      tag: status != null
          ? RapidTicketTag(status,
              background: RapidColors.surface2,
              foreground: RapidColors.inkMuted)
          : referral
              ? RapidTicketTag(l10n.engCouponReferral,
                  background: RapidColors.successSoft,
                  foreground: RapidColors.success)
              : null,
      trailing: available ? _UseButton(code: coupon.code!, onTap: onUse) : null,
      onTap: available ? onUse : null,
    );

    // Spent coupons stay listed for reference, quietly.
    return available ? ticket : Opacity(opacity: 0.6, child: ticket);
  }
}

/// Round copy button on the ticket, as on the Home coupon strip.
class _UseButton extends StatelessWidget {
  const _UseButton({required this.code, required this.onTap});

  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${context.l10n.engCouponUse}, $code',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: RapidColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(PhosphorIconsBold.copy,
                    size: 15, color: RapidColors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
