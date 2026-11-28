import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../engagement/data/app_links.dart';
import '../../engagement/data/referral_repository.dart';

/// "Invite friends" (docs/ENGAGEMENT.md §Referrals): the customer's code and
/// share link, what each side earns in their market (from `/api/referrals`,
/// nothing promised when the operator set no reward), how many friends
/// joined and were rewarded, and — for a new customer still allowed to —
/// a field to enter a friend's code (pre-filled from an invite link).
class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  ReferralOverview? _overview;
  bool _failed = false;
  bool _redeeming = false;
  String? _redeemError;
  late final TextEditingController _codeField = TextEditingController(
    text: (Get.arguments is String ? Get.arguments as String : null) ??
        ReferralRepository.maybe?.pendingCode ??
        '',
  );

  String get _appName => Get.find<AppConfigController>().branding.siteTitle;

  String? get _fallbackCode {
    final code = Get.find<AuthRepository>().user?.referralCode?.trim();
    return code == null || code.isEmpty ? null : code;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _codeField.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ReferralRepository.maybe;
    if (repo == null) return;
    setState(() => _failed = false);
    try {
      final overview = await repo.fetch();
      if (mounted) setState(() => _overview = overview);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _redeem() async {
    final code = _codeField.text.trim();
    final repo = ReferralRepository.maybe;
    if (code.isEmpty || repo == null) return;
    setState(() {
      _redeeming = true;
      _redeemError = null;
    });
    try {
      final overview = await repo.redeem(code);
      if (!mounted) return;
      setState(() => _overview = overview);
      RapidToast.success(context.l10n.engReferralApplied);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
            () => _redeemError = e.fieldErrors?['code']?.first ?? e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _redeemError = context.l10n.common2NetworkError);
      }
    } finally {
      if (mounted) setState(() => _redeeming = false);
    }
  }

  void _share(String code) {
    final overview = _overview;
    final links = Get.find<AppConfigController>().bootstrap?.links;
    final url = overview?.shareUrl ??
        ShareLinks.referral(links?.baseUrl, code,
            scheme: links?.scheme ?? 'rapidmart');
    final reward = overview?.referredReward;
    final text = reward != null
        ? context.l10n.engReferralShareWithReward(_appName, code, reward, url)
        : context.l10n.engReferralShareWithLink(_appName, code, url);
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topInset = MediaQuery.paddingOf(context).top;
    final overview = _overview;
    final code = overview?.code ?? _fallbackCode;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: RapidColors.surface,
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: RapidColors.primary,
              padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 28),
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: RapidIconButton(
                      subtle: true,
                      icon: PhosphorIcon(context.backArrow),
                      filled: true,
                      onTap: AppNav.back,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                        color: RapidColors.accent, shape: BoxShape.circle),
                    child: PhosphorIcon(PhosphorIconsFill.gift,
                        size: 36, color: RapidColors.onAccent),
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.referralTitle,
                      style: RapidTextStyles.displayLg
                          .copyWith(color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(
                    overview?.referrerReward != null
                        ? l10n.engReferralHeadlineReward(
                            overview!.referrerReward!)
                        : l10n.referralBody(_appName),
                    style: RapidTextStyles.body.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_failed)
                      LoadErrorInline(
                        margin: const EdgeInsets.only(bottom: 12),
                        onRetry: _load,
                      ),
                    if (overview != null && !overview.enabled)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(l10n.engReferralPaused,
                            style: RapidTextStyles.caption),
                      ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: RapidColors.accentSoft,
                        borderRadius: RapidRadius.brLg,
                        border: Border.all(color: RapidColors.primary),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.referralYourCode,
                                    style: RapidTextStyles.caption),
                                Text(
                                  code ?? l10n.referralNoCode,
                                  style: code == null
                                      ? RapidTextStyles.body
                                      : RapidTextStyles.mono.copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          if (code != null)
                            RapidIconButton(
                              icon:
                                  const PhosphorIcon(PhosphorIconsRegular.copy),
                              filled: true,
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: code));
                                RapidToast.success(l10n.referralCopied);
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    RapidButton(
                      label: l10n.referralShareButton,
                      icon:
                          const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
                      onPressed: code == null || overview?.enabled == false
                          ? null
                          : () => _share(code),
                    ),
                    if (overview != null) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _Stat(
                              label: l10n.engReferralInvited,
                              value: '${overview.invited}'),
                          const SizedBox(width: 10),
                          _Stat(
                              label: l10n.engReferralRewarded,
                              value: '${overview.rewarded}'),
                          if (overview.earnedLabel != null &&
                              overview.rewarded > 0) ...[
                            const SizedBox(width: 10),
                            _Stat(
                                label: l10n.engReferralEarned,
                                value: overview.earnedLabel!),
                          ],
                        ],
                      ),
                    ],
                    if (overview?.canRedeem == true) ...[
                      const SizedBox(height: 22),
                      Text(l10n.engReferralHaveCode,
                          style: RapidTextStyles.sectionTitle
                              .copyWith(fontSize: 15)),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _codeField,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: l10n.engReferralCodeHint,
                                errorText: _redeemError,
                                errorMaxLines: 3,
                              ),
                              onSubmitted: (_) => _redeem(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          RapidButton(
                            label: l10n.commonApply,
                            expand: false,
                            loading: _redeeming,
                            onPressed: _redeeming ? null : _redeem,
                          ),
                        ],
                      ),
                    ] else if (overview?.redeemedStatus != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        switch (overview!.redeemedStatus) {
                          'pending' => l10n.engReferralRedeemedPending,
                          'rewarded' => l10n.engReferralRedeemedRewarded,
                          _ => l10n.engReferralRedeemedClosed,
                        },
                        style: RapidTextStyles.caption,
                      ),
                    ],
                    const SizedBox(height: 22),
                    Text(l10n.referralHowTitle,
                        style: RapidTextStyles.sectionTitle
                            .copyWith(fontSize: 15)),
                    const SizedBox(height: 10),
                    _Step(number: 1, text: l10n.referralStep1),
                    _Step(number: 2, text: l10n.referralStep2),
                    _Step(
                      number: 3,
                      text: overview?.hasRewards == true
                          ? l10n.engReferralStep3Rewards(
                              overview!.referrerReward ??
                                  l10n.engReferralNothing,
                              overview.referredReward ??
                                  l10n.engReferralNothing,
                            )
                          : l10n.engReferralStep3NoRewards,
                    ),
                    if (overview?.minOrderLabel != null)
                      Text(l10n.engReferralMinOrder(overview!.minOrderLabel!),
                          style: RapidTextStyles.caption),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: RapidRadius.brMd,
        ),
        child: Column(
          children: [
            FittedBox(child: Text(value, style: RapidTextStyles.heading)),
            const SizedBox(height: 2),
            Text(label,
                style: RapidTextStyles.caption,
                textAlign: TextAlign.center,
                maxLines: 2),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              shape: BoxShape.circle,
            ),
            child: Text('$number',
                style: RapidTextStyles.captionBold
                    .copyWith(color: RapidColors.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(text, style: RapidTextStyles.body),
            ),
          ),
        ],
      ),
    );
  }
}
