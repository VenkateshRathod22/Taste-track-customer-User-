import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'coupon_memory.dart';
import 'screen_dismissals.dart';
import 'screen_events_batcher.dart';
import 'screen_repository.dart';

/// App-wide Screen Builder plumbing, registered once in AppBinding.
class ScreenServices extends GetxService {
  ScreenServices({
    required this.repository,
    required this.events,
    required this.dismissals,
    this.coupons,
  });

  factory ScreenServices.create(SharedPreferences prefs) => ScreenServices(
        repository: ScreenRepository(),
        events: ScreenEventsBatcher(),
        dismissals: ScreenDismissals(prefs),
        coupons: CouponMemory(prefs),
      );

  final ScreenRepository repository;
  final ScreenEventsBatcher events;
  final ScreenDismissals dismissals;

  /// The coupon code last copied from a coupon_strip, for checkout.
  final CouponMemory? coupons;

  /// Bumped when something every screen depends on changes (delivery
  /// address / zone, sign-in). Open ScreenPages refetch when it moves;
  /// language changes are picked up by the pages themselves.
  final contextVersion = 0.obs;

  void contextChanged() => contextVersion.value++;

  /// Bumped when one of the customer's orders was placed or changed status:
  /// screens showing (or able to show) an active_order card refetch.
  final ordersVersion = 0.obs;

  void ordersChanged() => ordersVersion.value++;

  /// [coupons] of the app-wide services, when registered.
  static CouponMemory? get couponMemory => maybe?.coupons;

  static ScreenServices? get maybe =>
      Get.isRegistered<ScreenServices>() ? Get.find<ScreenServices>() : null;

  @override
  void onClose() {
    events.flush();
    events.dispose();
    super.onClose();
  }
}
