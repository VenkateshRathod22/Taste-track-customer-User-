class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.avatar,
    required this.hasDefaultAddress,
    this.walletBalance = 0,
    this.referralCode,
    this.isNewUser = false,
    this.deletionScheduledFor,
    this.marketingPushOptIn = true,
  });

  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? avatar;
  final bool hasDefaultAddress;
  final double walletBalance;
  final String? referralCode;
  final bool isNewUser;

  /// Set while an account deletion waits out its grace period; the app
  /// offers "Cancel deletion" (docs/ACCOUNT_DELETION.md).
  final DateTime? deletionScheduledFor;

  bool get deletionPending => deletionScheduledFor != null;

  /// Settings → "Promotions": marketing pushes on/off, kept on the server
  /// (docs/ENGAGEMENT.md). Order updates ignore it.
  final bool marketingPushOptIn;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int,
      // Empty rather than a made-up name: screens show their own
      // "Your account" style fallback, and setup asks for a real one.
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      avatar: json['avatar'] as String?,
      hasDefaultAddress: json['has_default_address'] as bool? ?? false,
      walletBalance: _toDouble(json['wallet_balance']),
      referralCode: json['referral_code'] as String?,
      isNewUser: json['is_new_user'] as bool? ?? false,
      deletionScheduledFor:
          DateTime.tryParse(json['deletion_scheduled_for']?.toString() ?? ''),
      marketingPushOptIn: json['marketing_push_opt_in'] as bool? ?? true,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'avatar': avatar,
        'has_default_address': hasDefaultAddress,
        'wallet_balance': walletBalance,
        'referral_code': referralCode,
        'is_new_user': isNewUser,
        'deletion_scheduled_for': deletionScheduledFor?.toIso8601String(),
        'marketing_push_opt_in': marketingPushOptIn,
      };

  AuthUser copyWith({bool? hasDefaultAddress, bool? isNewUser}) {
    return AuthUser(
      id: id,
      name: name,
      phone: phone,
      email: email,
      avatar: avatar,
      hasDefaultAddress: hasDefaultAddress ?? this.hasDefaultAddress,
      walletBalance: walletBalance,
      referralCode: referralCode,
      isNewUser: isNewUser ?? this.isNewUser,
      deletionScheduledFor: deletionScheduledFor,
      marketingPushOptIn: marketingPushOptIn,
    );
  }
}
