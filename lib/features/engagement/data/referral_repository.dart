import 'dart:math';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';

/// `GET /api/referrals` — the "Invite friends" screen.
class ReferralOverview {
  const ReferralOverview({
    this.enabled = true,
    this.code,
    this.shareUrl,
    this.referrerReward,
    this.referredReward,
    this.minOrderLabel,
    this.invited = 0,
    this.pending = 0,
    this.rewarded = 0,
    this.earnedLabel,
    this.redeemedStatus,
    this.canRedeem = false,
    this.redeemDeadline,
  });

  final bool enabled;
  final String? code;
  final String? shareUrl;

  /// What the inviter / the new customer gets in this market ("5.00 wallet
  /// credit", "a 10% off coupon"); null when that side gets nothing.
  final String? referrerReward;
  final String? referredReward;
  final String? minOrderLabel;
  final int invited;
  final int pending;
  final int rewarded;
  final String? earnedLabel;

  /// pending | rewarded | rejected | expired when this customer redeemed a code.
  final String? redeemedStatus;
  final bool canRedeem;
  final DateTime? redeemDeadline;

  bool get hasRewards => referrerReward != null || referredReward != null;

  factory ReferralOverview.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> map(Object? v) =>
        v is Map ? Map<String, dynamic>.from(v) : const {};
    String? text(Object? v) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    int number(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    final rewards = map(json['rewards']);
    final stats = map(json['stats']);
    final redeemed = json['redeemed'];
    return ReferralOverview(
      enabled: json['enabled'] != false,
      code: text(json['code']),
      shareUrl: text(json['share_url']),
      referrerReward: text(rewards['referrer']),
      referredReward: text(rewards['referred']),
      minOrderLabel: text(rewards['min_order_label']),
      invited: number(stats['invited']),
      pending: number(stats['pending']),
      rewarded: number(stats['rewarded']),
      earnedLabel: text(stats['earned_label']),
      redeemedStatus: redeemed is Map ? text(redeemed['status']) : null,
      canRedeem: json['can_redeem'] == true,
      redeemDeadline: DateTime.tryParse('${json['redeem_deadline'] ?? ''}'),
    );
  }
}

/// Referral API + the pending code from an invite link (`/r/{code}`), which
/// survives until account setup or the referral screen uses it, and a
/// per-install device id (fraud basics: one redeem per device) that survives
/// sign-out.
class ReferralRepository extends GetxService {
  ReferralRepository({
    required SharedPreferences prefs,
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _prefs = prefs,
        _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SharedPreferences _prefs;
  final SessionStore _sessionStore;
  final ApiClient _api;

  static const _pendingKey = 'referral_pending_code';
  static const _deviceKey = 'install_device_id';

  static ReferralRepository? get maybe => Get.isRegistered<ReferralRepository>()
      ? Get.find<ReferralRepository>()
      : null;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  String? get pendingCode => _prefs.getString(_pendingKey);

  Future<void> savePendingCode(String code) =>
      _prefs.setString(_pendingKey, code.trim().toUpperCase());

  Future<void> clearPendingCode() => _prefs.remove(_pendingKey);

  String get deviceId {
    final existing = _prefs.getString(_deviceKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(16, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    _prefs.setString(_deviceKey, id);
    return id;
  }

  Future<ReferralOverview> fetch() async {
    final response = await _client.get('/api/referrals', auth: true);
    return ReferralOverview.fromJson(
        Map<String, dynamic>.from(response['data'] as Map? ?? const {}));
  }

  /// Throws ApiException (422 with the reason in `code`) when refused.
  Future<ReferralOverview> redeem(String code) async {
    final response = await _client.post(
      '/api/referrals/redeem',
      body: {'code': code.trim(), 'device_id': deviceId},
      auth: true,
    );
    await clearPendingCode();
    return ReferralOverview.fromJson(
        Map<String, dynamic>.from(response['data'] as Map? ?? const {}));
  }
}
