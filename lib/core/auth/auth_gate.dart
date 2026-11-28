import 'dart:async';

import 'package:get/get.dart';

import '../../features/engagement/data/favourites_controller.dart';
import '../../features/engagement/screens/favourites_screen.dart';
import '../../features/engagement/screens/my_coupons_screen.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/notifications/data/inbox_controller.dart';
import '../../features/orders/controllers/my_orders_controller.dart';
import '../../features/wallet/controllers/wallet_controller.dart';
import '../models/auth_user.dart';
import '../routes/app_routes.dart';
import 'auth_repository.dart';

/// Guest mode (UI_UX_IMPROVEMENTS D4): signed-out customers browse and fill
/// a cart; anything that needs an account asks for sign-in on top of where
/// they are, and carries on there once they're in.
///
/// Two ways in: [require] for actions (checkout, a favourite heart), and
/// `AppNav` routing through [needsSignIn] for screens that only make sense
/// with an account (orders, wallet, chat…).
abstract final class AuthGate {
  static Completer<bool>? _pending;
  static String? _origin;

  /// True while sign-in was opened by a gate (the sign-in screens return
  /// here instead of resetting to Home).
  static bool get active => _pending != null;

  static AuthRepository? get _auth =>
      Get.isRegistered<AuthRepository>() ? Get.find<AuthRepository>() : null;

  static bool get signedIn => _auth?.isLoggedIn ?? false;

  /// Exact routes that need an account.
  static final Set<String> _exact = {
    AppRoutes.checkout,
    AppRoutes.profileOrders,
    AppRoutes.wallet,
    AppRoutes.walletTopUp,
    AppRoutes.walletReferral,
    AppRoutes.profileAddresses,
    AppRoutes.profileAddressForm,
    AppRoutes.profileSettings,
    AppRoutes.accountDeletion,
    AppRoutes.signInMethods,
    AppRoutes.notifications,
    AppRoutes.messages,
    AppRoutes.parcel,
    AppRoutes.prescriptionUpload,
    AppRoutes.prescriptions,
    AppRoutes.consultations,
    AppRoutes.labBookings,
    AppRoutes.labTestSlot,
    FavouritesScreen.route,
    MyCouponsScreen.route,
  };

  /// Route prefixes (parameterised routes arrive as concrete paths).
  static const List<String> _prefixes = [
    '/order-confirmed/',
    '/order-tracking/',
    '/rate/',
    '/chat/',
    '/pharmacy/prescription/',
    '/pharmacy/lab-bookings/',
  ];

  /// Whether opening [route] needs a signed-in customer right now.
  static bool needsSignIn(String route) {
    if (signedIn) return false;
    final path = route.split('?').first;
    if (_exact.contains(path)) return true;
    return _prefixes.any(path.startsWith);
  }

  /// True when signed in; otherwise opens sign-in over the current screen
  /// and completes with true once the customer is in, false if they close
  /// it. Concurrent callers share the one sign-in.
  static Future<bool> require() {
    if (signedIn) return Future.value(true);
    final pending = _pending;
    if (pending != null) return pending.future;
    final completer = _pending = Completer<bool>();
    _origin = Get.currentRoute;
    Get.toNamed(AppRoutes.auth, arguments: const {'gate': true});
    return completer.future;
  }

  /// Sign-in (and account setup, for a new account) finished inside a gate:
  /// the guest's browsing address becomes the account's default when it has
  /// none, account data loads for the screens already open, and the
  /// customer lands back where they were.
  static Future<void> finish(AuthUser user) async {
    if (!user.hasDefaultAddress) {
      try {
        await _auth?.adoptGuestAddress();
      } catch (_) {
        // Checkout's address step still lets them pick one.
      }
    }
    _refreshAccountData();
    // Detach first: popping the sign-in screens fires their close handler
    // ([cancel]), which must not answer this gate with "closed".
    final pending = _pending;
    final origin = _origin;
    _pending = null;
    _origin = null;
    Get.until((route) =>
        route.isFirst || origin == null || route.settings.name == origin);
    if (pending != null && !pending.isCompleted) pending.complete(true);
  }

  /// A gate's sign-in screen closed without [finish]: the action goes ahead
  /// only if they did get signed in (e.g. backed out of naming a new
  /// account).
  static void cancel() => _complete(signedIn);

  static void _complete(bool ok) {
    final pending = _pending;
    _pending = null;
    _origin = null;
    if (pending != null && !pending.isCompleted) pending.complete(ok);
  }

  /// Screens built while signed out loaded nothing account-scoped; load it
  /// now that there is an account.
  static void _refreshAccountData() {
    FavouritesController.maybe?.refresh();
    if (Get.isRegistered<InboxController>()) {
      unawaited(Get.find<InboxController>().refreshCounts());
    }
    if (Get.isRegistered<MyOrdersController>(tag: MyOrdersController.tabTag)) {
      unawaited(
          Get.find<MyOrdersController>(tag: MyOrdersController.tabTag).load());
    }
    // Lazy + fenix: the next visit builds a fresh one with this account.
    if (Get.isRegistered<WalletController>()) {
      Get.delete<WalletController>(force: true);
    }
    if (Get.isRegistered<HomeController>()) {
      unawaited(Get.find<HomeController>().onDeliveryLocationChanged());
    }
  }
}
