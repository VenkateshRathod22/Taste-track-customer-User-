import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../engagement/screens/favourites_screen.dart';
import '../../engagement/screens/my_coupons_screen.dart';
import '../data/screen_services.dart';
import 'screen_action_router.dart';

/// [ScreenNavigator] on top of the app's existing routes (AppNav).
class AppScreenNavigator implements ScreenNavigator {
  const AppScreenNavigator();

  @override
  void toRestaurant(String slug) => AppNav.toRestaurant(slug);

  @override
  void toStorefront(String slug) => AppNav.toSeller(slug);

  @override
  void toGroceryProduct(String id) => AppNav.toGroceryProduct(id);

  @override
  void toProduct(String id) => AppNav.toProduct(id);

  @override
  void toDish(String id) => AppNav.toDishCustomize(id);

  @override
  void toCategory(String slug, {String? title, String? module}) =>
      AppNav.toCategorySlug(slug, title: title, module: module);

  @override
  void toSeeAll(ScreenSeeAllArgs args) => AppNav.toScreenSeeAll(args);

  @override
  void toScreen(String key) => AppNav.toScreen(key);

  @override
  void toSearch({String? query, String? category, bool official = false}) =>
      AppNav.openSearch(query: query, category: category, official: official);

  /// Whether the bootstrap lists [module] (`modules`; an empty list or no
  /// bootstrap yet means everything is open).
  static bool isModuleOpen(String module) =>
      !Get.isRegistered<AppConfigController>() ||
      (Get.find<AppConfigController>().bootstrap?.isModuleOpen(module) ?? true);

  /// The bootstrap module behind an `app` destination that starts a module
  /// flow; null for destinations every market has (wallet, orders…).
  /// History screens (my prescriptions, bookings) stay reachable.
  static String? moduleForApp(String destination) => switch (destination) {
        'doctors' => 'consultation',
        'lab_tests' => 'lab_test',
        'parcel' => 'parcel',
        'prescriptions_upload' => 'pharmacy',
        _ => null,
      };

  /// The shared "coming soon" screen for a module this market doesn't run.
  static void _comingSoon(String module) {
    final strings = l10n;
    final (title, icon) = switch (module) {
      'food' => (strings.homeModuleFood, PhosphorIconsFill.hamburger),
      'grocery' => (strings.homeModuleGrocery, PhosphorIconsFill.carrot),
      'pharmacy' => (strings.homeModulePharmacy, PhosphorIconsFill.pill),
      'shops' => (strings.homeModuleShops, PhosphorIconsFill.storefront),
      'consultation' => (
          strings.consultListTitle,
          PhosphorIconsFill.stethoscope
        ),
      'lab_test' => (strings.labCatalogTitle, PhosphorIconsFill.flask),
      _ => (strings.homeModuleParcel, PhosphorIconsFill.package),
    };
    AppNav.toModuleComingSoon(
      title: title,
      subtitle: strings.homeModuleComingSoonBody,
      icon: icon,
    );
  }

  /// A module the market's bootstrap doesn't list opens the shared
  /// "coming soon" screen instead of an empty module, like the old grid.
  @override
  void toModule(String module) {
    if (!isModuleOpen(module)) {
      _comingSoon(module);
      return;
    }
    // From one module home to another (the switcher pills): in place.
    if (AppNav.onModuleHome) {
      AppNav.switchModule(module);
      return;
    }
    switch (module) {
      case 'food':
        AppNav.toFoodModule();
      case 'grocery':
        AppNav.toGroceryModule();
      case 'pharmacy':
        AppNav.toPharmacyModule();
      case 'shops':
        AppNav.toShopsModule();
      case 'parcel':
        AppNav.toParcelModule();
    }
  }

  @override
  void toPromotion(int id) => AppNav.toPromotion(id);

  @override
  void toApp(String destination) {
    final module = moduleForApp(destination);
    if (module != null && !isModuleOpen(module)) {
      _comingSoon(module);
      return;
    }
    switch (destination) {
      case 'prescriptions_upload':
        AppNav.toPrescriptionUpload();
      case 'my_prescriptions':
        AppNav.toPrescriptions();
      case 'doctors':
        AppNav.toDoctorList();
      case 'lab_tests':
        AppNav.toLabTestCatalog();
      case 'parcel':
        AppNav.toParcelModule();
      case 'wallet':
        AppNav.toNamed(AppRoutes.wallet);
      case 'orders':
        AppNav.toNamed(AppRoutes.profileOrders);
      case 'help':
        AppNav.toHelp();
      case 'referral':
        AppNav.toNamed(AppRoutes.walletReferral);
      case 'notifications':
        AppNav.toNotifications();
      // Engagement (docs/ENGAGEMENT.md).
      case 'coupons':
        AppNav.toNamed(MyCouponsScreen.route);
      case 'favourites':
        AppNav.toNamed(FavouritesScreen.route);
    }
  }

  @override
  void toCollection(String slug) => AppNav.toCollection(slug);

  /// Opens tracking; coming back refetches screens with an active_order
  /// card so its status is current.
  @override
  void toOrder(String id, {int? rateStars}) {
    AppNav.toOrderTracking(id)
        ?.whenComplete(() => ScreenServices.maybe?.ordersChanged());
    if (rateStars != null) AppNav.toRate(id, stars: rateStars);
  }

  @override
  void openExternal(Uri url) {
    launchUrl(url, mode: LaunchMode.externalApplication).catchError((Object e) {
      debugPrint('could not open $url: $e');
      return false;
    });
  }
}
