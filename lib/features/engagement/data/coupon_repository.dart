import 'package:get/get.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/network/api_client.dart';

/// A coupon granted to the customer (`GET /api/coupons`).
class UserCouponItem {
  const UserCouponItem({
    required this.id,
    this.code,
    required this.state,
    required this.source,
    required this.title,
    this.description,
    this.discountLabel,
    this.minSpendLabel,
    this.maxDiscountLabel,
    this.expiresAt,
    this.usedAt,
  });

  final int id;
  final String? code;

  /// available | used | expired | ended
  final String state;

  /// referral | admin | campaign
  final String source;
  final String title;
  final String? description;
  final String? discountLabel;
  final String? minSpendLabel;
  final String? maxDiscountLabel;
  final DateTime? expiresAt;
  final DateTime? usedAt;

  bool get isAvailable => state == 'available' && code != null;

  factory UserCouponItem.fromJson(Map<String, dynamic> json) {
    String? text(Object? v) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? null : s;
    }

    return UserCouponItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: text(json['code']),
      state: text(json['state']) ?? 'ended',
      source: text(json['source']) ?? 'admin',
      title: text(json['title']) ?? '',
      description: text(json['description']),
      discountLabel: text(json['discount_label']),
      minSpendLabel: text(json['min_spend_label']),
      maxDiscountLabel: text(json['max_discount_label']),
      expiresAt: DateTime.tryParse('${json['expires_at'] ?? ''}'),
      usedAt: DateTime.tryParse('${json['used_at'] ?? ''}'),
    );
  }
}

class CouponRepository extends GetxService {
  CouponRepository({SessionStore? sessionStore, ApiClient? apiClient})
      : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  Future<List<UserCouponItem>> fetch() async {
    _api.setToken(_sessionStore.accessToken);
    final response = await _api.get('/api/coupons', auth: true);
    final data = response['data'];
    return data is List
        ? data
            .whereType<Map>()
            .map((e) => UserCouponItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [];
  }
}
