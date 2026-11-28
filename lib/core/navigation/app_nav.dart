import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/categories/data/categories.dart';
import '../../features/food/widgets/dish_customize_sheet.dart';
import '../../features/home/screens/module_coming_soon_screen.dart';
import '../../features/screens/data/screen_deep_link.dart';
import '../../features/screens/host/screen_action_router.dart';
import '../../features/screens/screens/screen_page.dart';
import '../../features/search/controllers/search_controller.dart' as search;
import '../../features/search/models/visual_search_result.dart';
import '../auth/auth_gate.dart';
import '../controllers/main_shell_controller.dart';
import '../location/models/place_models.dart';
import '../routes/app_routes.dart';

abstract final class AppNav {
  static void back() => Get.back();

  /// Opens [route]. A guest heading for a screen that needs an account
  /// (AuthGate.needsSignIn) signs in first and then lands on it.
  static Future<T?>? toNamed<T>(
    String route, {
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    // GetX builds named routes as GetPageRoute<dynamic>; asking for a typed
    // one (toNamed<bool>) throws a cast error. Push untyped, cast the result.
    Future<T?>? push() => Get.toNamed<dynamic>(route,
            arguments: arguments, parameters: parameters)
        ?.then((value) => value is T ? value : null);
    if (AuthGate.needsSignIn(route)) {
      return AuthGate.require().then((ok) => ok ? push() : null);
    }
    return push();
  }

  static Future<T?>? offNamed<T>(
    String route, {
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    if (AuthGate.needsSignIn(route)) {
      return AuthGate.require().then((ok) => ok
          ? Get.offNamed<T>(route, arguments: arguments, parameters: parameters)
          : null);
    }
    return Get.offNamed<T>(route, arguments: arguments, parameters: parameters);
  }

  static Future<T?>? offAllNamed<T>(
    String route, {
    dynamic arguments,
    Map<String, String>? parameters,
  }) =>
      Get.offAllNamed<T>(route, arguments: arguments, parameters: parameters);

  /// Goes to the main shell on [tab], clearing everything above it — so
  /// "Continue shopping", rating, reorder and the like never stack a second
  /// Home under the first.
  static void toMain({int tab = 0}) {
    if (Get.currentRoute == AppRoutes.main &&
        Get.isRegistered<MainShellController>()) {
      Get.find<MainShellController>().currentIndex.value = tab;
      return;
    }
    // The shell controller is permanent, so the tab can be set before the
    // route exists; the post-frame set covers a first-ever visit.
    if (Get.isRegistered<MainShellController>()) {
      Get.find<MainShellController>().currentIndex.value = tab;
    }
    offAllNamed(AppRoutes.main);
    _afterMainReady(
        () => Get.find<MainShellController>().currentIndex.value = tab);
  }

  static void toHome() => toMain(tab: MainShellController.homeTab);

  static void toCart() => toMain(tab: MainShellController.cartTab);

  /// The Orders tab of the app shell.
  static void toOrdersTab() => toMain(tab: MainShellController.ordersTab);

  static void openSearch({
    String? category,
    String? query,
    bool snap = false,
    bool official = false,
    VisualSearchResult? visualResult,
    search.SearchSort? sort,
  }) {
    final args = search.SearchRouteArgs(
      category: category,
      query: query,
      snap: snap,
      official: official,
      visualResult: visualResult,
      sort: sort,
    );

    final current = search.SearchController.top;
    if (Get.currentRoute == AppRoutes.search && current != null) {
      current.configure(
        category: category,
        searchQuery: query,
        snap: snap,
        official: official,
        visualResult: visualResult,
        sort: sort,
      );
      return;
    }

    void go() => toNamed(AppRoutes.search, arguments: args);

    if (Get.currentRoute == AppRoutes.main) {
      go();
      return;
    }

    // Snap's "analyzing" step hands over to search: replace it, so Back
    // returns to the camera rather than the spinner. The new search page
    // gets its own controller (SearchBinding is tagged per push), so the
    // Snap result is applied even when search is already lower in the stack.
    if (Get.currentRoute == AppRoutes.snapAnalyzing) {
      Get.offNamed(AppRoutes.search, arguments: args);
      return;
    }

    // Only before the app shell exists (splash, sign-in, onboarding) is the
    // stack rebuilt; from any page inside the app, search is pushed on top
    // so Back returns to it (product, promotion, collection, pharmacy…).
    const preShell = {
      '',
      '/',
      AppRoutes.splash,
      AppRoutes.welcome,
      AppRoutes.auth,
      AppRoutes.accountSetup,
      AppRoutes.locationSetup,
    };
    if (!preShell.contains(Get.currentRoute)) {
      go();
      return;
    }

    offAllNamed(AppRoutes.main);
    _afterMainReady(go);
  }

  static void openFoodSearch() => toNamed(AppRoutes.foodSearch);

  /// A category's best sellers ("#3 in Pizza ›").
  static void toCategoryBestSellers(String slug) =>
      openSearch(category: slug, sort: search.SearchSort.popular);

  /// With [fromPicker] the screen shows a back button and, once an address
  /// is saved, pops back to whoever opened it with `true` instead of jumping
  /// to Home — so checkout can pick the new address up.
  static Future<bool?> toLocationSetup({bool fromPicker = false}) async =>
      toNamed<bool>(AppRoutes.locationSetup, arguments: fromPicker);

  /// Opens the address form — pass [address] to edit one. Resolves to `true`
  /// when something was saved or deleted, so the list can reload. With
  /// [makeDefault] a new address starts as the delivery address (the
  /// customer can still untick it) — used from the picker and checkout.
  static Future<bool?> toAddressForm(
      {SavedAddress? address, bool makeDefault = false}) async {
    return toNamed<bool>(
      AppRoutes.profileAddressForm,
      arguments: address ?? (makeDefault ? const {'makeDefault': true} : null),
    );
  }

  static void toProduct(String id) => toNamed(AppRoutes.productWithId(id));

  static void toGroceryProduct(String id) =>
      toNamed(AppRoutes.groceryProductWithId(id));

  static void toRestaurant(String id) =>
      toNamed(AppRoutes.foodRestaurantWithId(id));

  static Future<void> toDishCustomize(String id) => DishCustomizeSheet.show(id);

  static void toCheckout(String shopId) =>
      toNamed(AppRoutes.checkout, arguments: shopId);

  /// [orderNumber] is what the customer sees; [orderId] is the database id the
  /// tracking screen needs to fetch with. Both travel so neither screen has to
  /// look the other up.
  static void toOrderConfirmed(
    String orderNumber, {
    String? storeName,
    int? orderId,
  }) =>
      offNamed(
        AppRoutes.orderConfirmedWithId(orderNumber),
        arguments: {
          if (storeName != null) 'storeName': storeName,
          if (orderId != null) 'orderId': orderId,
        },
      );

  /// Completes when the tracking screen is closed.
  static Future<dynamic>? toOrderTracking(String orderId) =>
      toNamed(AppRoutes.orderTrackingWithId(orderId));

  /// A lab test booking (ref = the booking's order id).
  static Future<dynamic>? toLabBooking(String orderId) =>
      toNamed(AppRoutes.labBookingWithId(orderId));

  /// The right screen for an order from a list: lab bookings and
  /// consultations have their own; everything else is delivery tracking.
  static Future<dynamic>? toOrderScreen({required int id, String? module}) {
    return switch (module) {
      'lab_test' => toLabBooking('$id'),
      'consultation' => toNamed(AppRoutes.consultations),
      _ => toOrderTracking('$id'),
    };
  }

  /// Resolves to `true` once a rating was submitted, so the opener can
  /// refresh and stop offering it.
  /// [stars] pre-selects the store rating (an inline star tap).
  static Future<bool?> toRate(String orderId, {int? stars}) async =>
      toNamed<bool>(AppRoutes.rateWithId(orderId),
          arguments: stars == null ? null : {'stars': stars});

  static void toSnap() => toNamed(AppRoutes.snap);

  static void toSnapAnalyzing(
          {required List<int> imageBytes, String mimeType = 'image/jpeg'}) =>
      toNamed(
        AppRoutes.snapAnalyzing,
        arguments: {
          'bytes': imageBytes,
          'mimeType': mimeType,
        },
      );

  static void toGroceryModule() => toNamed(AppRoutes.groceryModule);

  static void toPharmacyModule() => toNamed(AppRoutes.pharmacyModule);

  static void toShopsModule() => toNamed(AppRoutes.shopsModule);

  static void toFoodModule() => toNamed(AppRoutes.foodModule);

  /// The Screen Builder module homes, by module.
  static const moduleHomes = {
    'food': AppRoutes.foodModule,
    'grocery': AppRoutes.groceryModule,
    'pharmacy': AppRoutes.pharmacyModule,
    'shops': AppRoutes.shopsModule,
  };

  /// True on a module home, where the switcher pills live.
  static bool get onModuleHome => moduleHomes.containsValue(Get.currentRoute);

  /// The switcher pills: swaps the current module home for [module]'s with a
  /// quick fade instead of stacking another page, so back still goes Home.
  static void switchModule(String module) {
    final route = moduleHomes[module];
    if (route == null) {
      // Parcel is its own flow (with a binding): a plain replace.
      if (module == 'parcel') offNamed<void>(AppRoutes.parcel);
      return;
    }
    Get.off<void>(
      () => ScreenPage(screenKey: 'module.$module'),
      routeName: route,
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 180),
      preventDuplicates: false,
    );
  }

  static void toModuleComingSoon({
    required String title,
    required String subtitle,
    required IconData icon,
  }) =>
      toNamed(
        AppRoutes.moduleComingSoon,
        arguments:
            ModuleComingSoonArgs(title: title, subtitle: subtitle, icon: icon),
      );

  static void toParcelModule() => toNamed(AppRoutes.parcel);

  static void toPrescriptionUpload() => toNamed(AppRoutes.prescriptionUpload);

  /// "My prescriptions" — every uploaded prescription and its status.
  static void toPrescriptions() => toNamed(AppRoutes.prescriptions);

  static void toPrescriptionStatus(String id) =>
      toNamed(AppRoutes.prescriptionStatusWithId(id));

  static void toDoctorList() => toNamed(AppRoutes.doctorList);

  static void toLabTestCatalog() => toNamed(AppRoutes.labTestCatalog);

  /// [controllerTag] is the catalog page's controller (the selection).
  static void toLabTestSlot(String controllerTag) =>
      toNamed(AppRoutes.labTestSlot, arguments: controllerTag);

  /// A category landing — the Screen Builder screen `category.{slug}`.
  static void toCategory(CategoryItem category) =>
      toCategorySlug(category.id, title: category.label);

  /// [title] labels the page until (or unless) the screen brings its own
  /// header; [module] is the category's module (`grocery` offers the
  /// official store's full aisle from an empty landing).
  static void toCategorySlug(String slug, {String? title, String? module}) =>
      toNamed(
        AppRoutes.categoryWithId(slug),
        arguments: ScreenPageArgs(title: title, module: module),
      );

  /// The official grocery store's full product list for one aisle.
  static void toGroceryAisle(String slug, {String? title}) => toNamed(
        AppRoutes.groceryCategoryWithId(slug),
        arguments: title == null
            ? null
            : CategoryItem(
                id: slug, image: '', label: title, bg: const Color(0xFFF7FAF7)),
      );

  /// Any Screen Builder screen by key: `home`, `module.*`, `category.*`,
  /// `page.*`, or anything newer through the generic screen route.
  static void toScreen(String key, {String? title}) {
    if (key == 'home') return toHome();
    if (key.startsWith('module.')) {
      return switch (key.substring(7)) {
        'food' => toFoodModule(),
        'grocery' => toGroceryModule(),
        'pharmacy' => toPharmacyModule(),
        'shops' => toShopsModule(),
        'parcel' => toParcelModule(),
        _ => toNamed(AppRoutes.screenWithKey(key),
            arguments: ScreenPageArgs(title: title)),
      };
    }
    if (key.startsWith('category.')) {
      return toCategorySlug(key.substring(9), title: title);
    }
    if (key.startsWith('page.')) {
      toNamed(AppRoutes.pageWithSlug(key.substring(5)),
          arguments: ScreenPageArgs(title: title));
      return;
    }
    toNamed(AppRoutes.screenWithKey(key),
        arguments: ScreenPageArgs(title: title));
  }

  /// A Screen Builder collection list (spec P2.3).
  static void toCollection(String slug) =>
      toNamed(AppRoutes.collectionWithSlug(slug));

  /// A Screen Builder draft opened from a device-preview link (spec P2.9).
  static void toScreenPreview(ScreenPreviewLink link) =>
      toNamed(AppRoutes.screenPreview, arguments: link);

  /// A section's "See all" list (spec §6.4).
  static void toScreenSeeAll(ScreenSeeAllArgs args) =>
      toNamed(AppRoutes.screenSeeAll, arguments: args);

  static void toPromotion(int id) => toNamed(AppRoutes.promotionWithId('$id'));

  static void toSellers() => toNamed(AppRoutes.sellers);

  static void toSeller(String id) => toNamed(AppRoutes.sellerWithId(id));

  static void toMessages() => toNamed(AppRoutes.messages);

  static void toNotifications() => toNamed(AppRoutes.notifications);

  /// Help & support; with an order, the contacts are about that order
  /// (subject line / prefilled message carry its number).
  static void toHelp({String? orderNumber, int? orderId}) =>
      toNamed(AppRoutes.profileHelp,
          arguments: orderNumber == null
              ? null
              : {
                  'orderNumber': orderNumber,
                  if (orderId != null) 'orderId': orderId
                });

  /// Reuses the sign-up profile screen in edit mode.
  static void toEditProfile() =>
      toNamed(AppRoutes.accountSetup, arguments: const {'edit': true});

  /// Completes when the chat is closed, so a list can refresh its badges.
  static Future<void> toChat(int conversationId) async =>
      toNamed(AppRoutes.chatWithId(conversationId));

  /// Opens (or creates) the rider chat for an active delivery.
  static void toRiderChat(int orderId) =>
      toNamed(AppRoutes.chatWithOrderId(orderId),
          arguments: {'orderId': orderId});

  static void _afterMainReady(VoidCallback action) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<MainShellController>()) {
        action();
      }
    });
  }
}
