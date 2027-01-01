import 'package:get/get.dart';
import 'package:rapidmart_customer/features/credit_kyc/screens/credit_kyc_screen.dart';
import 'package:rapidmart_customer/features/sellers/controllers/seller_credit_controller.dart';
import 'package:rapidmart_customer/features/sellers/data/seller_credit_repository.dart';
import 'package:rapidmart_customer/features/sellers/screens/credit_requests_screen.dart';

import '../bindings/main_binding.dart';
import '../../features/account/screens/account_deletion_screen.dart';
import '../../features/account/screens/sign_in_methods_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/cart/controllers/checkout_controller.dart';
import '../../features/cart/screens/checkout_screen.dart';
import '../../features/profile/controllers/address_form_controller.dart';
import '../../features/profile/controllers/saved_addresses_controller.dart';
import '../../features/profile/screens/address_form_screen.dart';
import '../../features/cart/screens/order_confirmed_screen.dart';
import '../../features/food/controllers/dish_customize_controller.dart';
import '../../features/food/controllers/food_search_controller.dart';
import '../../features/food/controllers/restaurant_controller.dart';
import '../../features/food/screens/dish_customize_screen.dart';
import '../../features/food/screens/food_search_screen.dart';
import '../../features/food/screens/restaurant_screen.dart';
import '../../features/home/controllers/grocery_category_controller.dart';
import '../../features/home/screens/grocery_category_screen.dart';
import '../../features/home/screens/module_coming_soon_screen.dart';
import '../../features/parcel/controllers/parcel_controller.dart';
import '../../features/parcel/screens/parcel_screen.dart';
import '../../features/prescriptions/controllers/prescription_controller.dart';
import '../../features/prescriptions/controllers/prescription_status_controller.dart';
import '../../features/prescriptions/screens/prescription_upload_screen.dart';
import '../../features/prescriptions/screens/prescription_status_screen.dart';
import '../../features/prescriptions/controllers/prescription_list_controller.dart';
import '../../features/prescriptions/screens/prescription_list_screen.dart';
import '../../features/prescriptions/controllers/prescription_quote_checkout_controller.dart';
import '../../features/prescriptions/screens/prescription_quote_checkout_screen.dart';
import '../../features/consultations/controllers/my_consultations_controller.dart';
import '../../features/consultations/screens/my_consultations_screen.dart';
import '../../features/lab_tests/controllers/lab_bookings_controller.dart';
import '../../features/lab_tests/screens/lab_bookings_screen.dart';
import '../../features/consultations/controllers/doctor_list_controller.dart';
import '../../features/consultations/screens/doctor_list_screen.dart';
import '../../features/lab_tests/controllers/lab_test_controller.dart';
import '../../features/lab_tests/screens/lab_test_catalog_screen.dart';
import '../../features/lab_tests/screens/lab_test_slot_screen.dart';
import '../../features/onboarding/controllers/account_setup_controller.dart';
import '../../features/onboarding/controllers/auth_controller.dart';
import '../../features/onboarding/controllers/location_setup_controller.dart';
import '../../features/onboarding/controllers/splash_controller.dart';
import '../../features/onboarding/controllers/welcome_controller.dart';
import '../../features/onboarding/screens/account_setup_screen.dart';
import '../../features/onboarding/screens/auth_screen.dart';
import '../../features/onboarding/screens/location_setup_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/orders/controllers/my_orders_controller.dart';
import '../../features/orders/controllers/rate_controller.dart';
import '../../features/orders/screens/my_orders_screen.dart';
import '../../features/orders/screens/order_tracking_screen.dart';
import '../../features/orders/screens/rate_screen.dart';
import '../../features/product/controllers/product_detail_controller.dart';
import '../../features/product/screens/grocery_product_detail_screen.dart';
import '../../features/product/screens/product_detail_screen.dart';
import '../../features/profile/controllers/settings_controller.dart';
import '../../features/profile/screens/help_screen.dart';
import '../../features/profile/screens/saved_addresses_screen.dart';
import '../../features/profile/screens/language_screen.dart';
import '../../features/profile/screens/settings_screen.dart';
import '../../features/promotions/controllers/promotion_controller.dart';
import '../../features/promotions/screens/promotion_screen.dart';
import '../../features/screens/screens/screen_page.dart';
import '../../features/screens/screens/screen_collection_screen.dart';
import '../../features/screens/screens/screen_see_all_screen.dart';
import '../../features/search/bindings/search_binding.dart';
import '../../features/search/controllers/snap_analyzing_controller.dart';
import '../../features/search/controllers/snap_capture_controller.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/search/screens/snap_analyzing_screen.dart';
import '../../features/search/screens/snap_capture_screen.dart';
import '../../features/messages/bindings/messages_binding.dart';
import '../../features/messages/screens/chat_screen.dart';
import '../../features/messages/screens/messages_screen.dart';
import '../../features/sellers/controllers/seller_storefront_controller.dart';
import '../../features/sellers/controllers/sellers_controller.dart';
import '../../features/sellers/screens/seller_storefront_screen.dart';
import '../../features/sellers/screens/sellers_screen.dart';
import '../../features/orders/controllers/order_tracking_controller.dart';
import '../../features/wallet/controllers/wallet_controller.dart';
import '../../features/wallet/screens/pay_in_store_screen.dart';
import '../../features/wallet/screens/referral_screen.dart';
import '../../features/wallet/screens/top_up_screen.dart';
import '../../features/wallet/screens/wallet_screen.dart';
import '../../shell/main_shell.dart';
import 'app_routes.dart';
import '../../features/engagement/screens/favourites_screen.dart';
import '../../features/engagement/screens/my_coupons_screen.dart';
import '../../features/engagement/screens/reviews_screen.dart';

/// Tagged per push: aisle A → product → aisle B → back keeps A's
/// controller (and its slug, captured at construction).
class GroceryCategoryBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'grocery-aisle-${_seq++}';
    Get.put(GroceryCategoryController(), tag: lastTag);
  }
}

class ParcelBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ParcelController.new);
  }
}

/// Tagged per push like [ProductDetailBinding]: never deletes a controller
/// whose page is still mounted underneath.
class PrescriptionUploadBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'rx-upload-${_seq++}';
    Get.put(PrescriptionController(), tag: lastTag);
  }
}

/// Tagged per push: a `prescription_*` push for B opened on top of A's
/// status screen must not delete A's controller.
class PrescriptionStatusBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'rx-status-${_seq++}';
    Get.put(PrescriptionStatusController(), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]).
class DoctorListBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'doctors-${_seq++}';
    Get.put(DoctorListController(), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]). The slot step reuses this
/// page's controller through the tag it is handed.
class LabTestBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'lab-tests-${_seq++}';
    Get.put(LabTestController(), tag: lastTag);
  }
}

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController());
  }
}

class WelcomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(WelcomeController());
  }
}

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController());
  }
}

class AccountSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AccountSetupController());
  }
}

class LocationSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LocationSetupController());
  }
}

class SavedAddressesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SavedAddressesController());
  }
}

/// Tagged per push like [ProductDetailBinding]: opening the form again on
/// top of itself must not delete the first form's controller. The address
/// being edited is captured by the controller at construction.
class AddressFormBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'address-form-${_seq++}';
    Get.put(AddressFormController(), tag: lastTag);
  }
}

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(CheckoutController());
  }
}

/// One controller per product page, tagged so product A → similar item B
/// → back keeps A's controller alive. GetX runs the binding immediately
/// before the page builder, so the page reads [lastTag] for its own tag.
class ProductDetailBinding extends Bindings {
  ProductDetailBinding({this.rail = ProductRail.similar});

  /// The rail this page shows (and therefore fetches).
  final ProductRail rail;

  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    lastTag = 'product-$id-${_seq++}';
    Get.put(ProductDetailController(productIdParam: id, rail: rail),
        tag: lastTag);
  }
}

/// One controller per restaurant page, tagged like [ProductDetailBinding]
/// so restaurant A → B → back never deletes A's controller.
class RestaurantBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    lastTag = 'restaurant-$id-${_seq++}';
    Get.put(RestaurantController(restaurantId: id), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]).
class DishCustomizeBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'dish-${_seq++}';
    Get.put(DishCustomizeController(dishId: Get.parameters['id']),
        tag: lastTag);
  }
}

/// Tagged per push like [ProductDetailBinding]: food search → restaurant →
/// food search again must not delete the first page's controller.
class FoodSearchBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'food-search-${_seq++}';
    Get.put(FoodSearchController(), tag: lastTag);
  }
}

class MyOrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MyOrdersController());
  }
}

class KyuBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MyOrdersController());
  }
}

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SettingsController());
  }
}

/// One controller per tracking page, tagged like [ProductDetailBinding]: a
/// notification can open order B on top of order A, and Back must still find
/// A's controller. The order id is handed over here, once.
class OrderTrackingBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    lastTag = 'order-$id-${_seq++}';
    Get.put(OrderTrackingController(orderIdParam: id), tag: lastTag);
  }
}

/// Wallet and top-up share one controller so a completed top-up is reflected
/// on the wallet screen the moment you navigate back.
class WalletBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WalletController>(() => WalletController(), fenix: true);
  }
}

class TopUpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WalletController>(() => WalletController(), fenix: true);
  }
}

class RateBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(RateController());
  }
}

class SnapCaptureBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SnapCaptureController());
  }
}

class PromotionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(PromotionController.new);
  }
}

class SnapAnalyzingBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SnapAnalyzingController());
  }
}

class SellersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SellersController());
  }
}

class SellersCreditBinding extends Bindings {
  @override
  void dependencies() {
    // Register repository only once.
    if (!Get.isRegistered<SellerCreditRepository>()) {
      Get.put<SellerCreditRepository>(
        SellerCreditRepository(),
        permanent: true,
      );
    }

    // Register controller only once.
    if (!Get.isRegistered<SellerCreditController>()) {
      Get.put<SellerCreditController>(
        SellerCreditController(
          repository: Get.find<SellerCreditRepository>(),
        ),
        permanent: true,
      );
    }
  }
}

/// One controller per storefront page, tagged like [ProductDetailBinding]
/// so storefront A → product → storefront B → back never deletes A's
/// controller. The store id is handed over here, once.
class SellerStorefrontBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    lastTag = 'storefront-$id-${_seq++}';
    Get.put(SellerStorefrontController(sellerId: id), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]).
class PrescriptionQuoteCheckoutBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'rx-checkout-${_seq++}';
    Get.put(PrescriptionQuoteCheckoutController(), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]).
class MyConsultationsBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'consultations-${_seq++}';
    Get.put(MyConsultationsController(), tag: lastTag);
  }
}

/// Tagged per push (see [ProductDetailBinding]).
class LabBookingsBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'lab-bookings-${_seq++}';
    Get.put(LabBookingsController(), tag: lastTag);
  }
}

/// Tagged per push: a lab push for booking B on top of booking A keeps
/// A's controller.
class LabBookingDetailBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'lab-booking-${_seq++}';
    Get.put(LabBookingDetailController(), tag: lastTag);
  }
}

abstract final class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeScreen(),
      binding: WelcomeBinding(),
    ),
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
    ),
    GetPage(
      name: AppRoutes.accountSetup,
      page: () => const AccountSetupScreen(),
      binding: AccountSetupBinding(),
    ),
    GetPage(
      name: AppRoutes.locationSetup,
      page: () => const LocationSetupScreen(),
      binding: LocationSetupBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainShell(),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => SearchScreen(controllerTag: SearchBinding.lastTag),
      binding: SearchBinding(),
    ),
    GetPage(
      name: AppRoutes.foodSearch,
      page: () => FoodSearchScreen(controllerTag: FoodSearchBinding.lastTag),
      binding: FoodSearchBinding(),
    ),
    // Module homes are Screen Builder screens (spec §10).
    GetPage(
      name: AppRoutes.foodModule,
      page: () => const ScreenPage(screenKey: 'module.food'),
    ),
    GetPage(
      name: AppRoutes.groceryModule,
      page: () => const ScreenPage(screenKey: 'module.grocery'),
    ),
    GetPage(
      name: AppRoutes.pharmacyModule,
      page: () => const ScreenPage(screenKey: 'module.pharmacy'),
    ),
    GetPage(
      name: AppRoutes.shopsModule,
      page: () => const ScreenPage(screenKey: 'module.shops'),
    ),
    GetPage(
      name: AppRoutes.moduleComingSoon,
      page: () => const ModuleComingSoonScreen(),
    ),
    GetPage(
      name: AppRoutes.parcel,
      page: () => const ParcelScreen(),
      binding: ParcelBinding(),
    ),
    GetPage(
      name: AppRoutes.prescriptionUpload,
      page: () => PrescriptionUploadScreen(
          controllerTag: PrescriptionUploadBinding.lastTag),
      binding: PrescriptionUploadBinding(),
    ),
    GetPage(
      name: AppRoutes.prescriptionStatus,
      page: () => PrescriptionStatusScreen(
          controllerTag: PrescriptionStatusBinding.lastTag),
      binding: PrescriptionStatusBinding(),
    ),
    GetPage(
      name: AppRoutes.doctorList,
      page: () => DoctorListScreen(controllerTag: DoctorListBinding.lastTag),
      binding: DoctorListBinding(),
    ),
    GetPage(
      name: AppRoutes.labTestCatalog,
      page: () => LabTestCatalogScreen(controllerTag: LabTestBinding.lastTag),
      binding: LabTestBinding(),
    ),
    // No binding: reuses the catalog page's LabTestController (its tag is
    // the route argument), so the customer's selection survives the push.
    GetPage(
      name: AppRoutes.labTestSlot,
      page: () => LabTestSlotScreen(
          controllerTag: Get.arguments is String
              ? Get.arguments as String
              : LabTestBinding.lastTag),
    ),
    GetPage(
      name: AppRoutes.prescriptionQuoteCheckout,
      page: () => PrescriptionQuoteCheckoutScreen(
          controllerTag: PrescriptionQuoteCheckoutBinding.lastTag),
      binding: PrescriptionQuoteCheckoutBinding(),
    ),
    GetPage(
      name: AppRoutes.consultations,
      page: () =>
          MyConsultationsScreen(controllerTag: MyConsultationsBinding.lastTag),
      binding: MyConsultationsBinding(),
    ),
    GetPage(
      name: AppRoutes.labBookings,
      page: () => LabBookingsScreen(controllerTag: LabBookingsBinding.lastTag),
      binding: LabBookingsBinding(),
    ),
    GetPage(
      name: AppRoutes.labBooking,
      page: () => LabBookingDetailScreen(
          controllerTag: LabBookingDetailBinding.lastTag),
      binding: LabBookingDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.prescriptions,
      page: () => const PrescriptionListScreen(),
      binding: BindingsBuilder(
        () {
          Get.put(PrescriptionListController());
        },
      ),
    ),
    GetPage(
      name: AppRoutes.product,
      page: () =>
          ProductDetailScreen(controllerTag: ProductDetailBinding.lastTag),
      binding: ProductDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.groceryProduct,
      page: () => GroceryProductDetailScreen(
          controllerTag: ProductDetailBinding.lastTag),
      binding: ProductDetailBinding(rail: ProductRail.frequentlyBought),
    ),
    GetPage(
      name: AppRoutes.groceryCategory,
      page: () =>
          GroceryCategoryScreen(controllerTag: GroceryCategoryBinding.lastTag),
      binding: GroceryCategoryBinding(),
    ),
    GetPage(
      name: AppRoutes.foodRestaurant,
      page: () => RestaurantScreen(tag: RestaurantBinding.lastTag),
      binding: RestaurantBinding(),
    ),
    GetPage(
      name: AppRoutes.foodDish,
      page: () => DishCustomizeScreen(
          controller: Get.find<DishCustomizeController>(
              tag: DishCustomizeBinding.lastTag)),
      binding: DishCustomizeBinding(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutScreen(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: AppRoutes.orderConfirmed,
      page: OrderConfirmedScreen.fromRoute,
    ),
    GetPage(
      name: AppRoutes.orderTracking,
      page: () =>
          OrderTrackingScreen(controllerTag: OrderTrackingBinding.lastTag),
      binding: OrderTrackingBinding(),
    ),
    GetPage(
      name: AppRoutes.rate,
      page: () => const RateScreen(),
      binding: RateBinding(),
    ),
    GetPage(
      name: AppRoutes.profileOrders,
      page: () => const MyOrdersScreen(),
      binding: MyOrdersBinding(),
    ),
    GetPage(
      name: AppRoutes.wallet,
      page: () => const WalletScreen(),
      binding: WalletBinding(),
    ),
    GetPage(
      name: AppRoutes.walletTopUp,
      page: () => const TopUpScreen(),
      binding: TopUpBinding(),
    ),
    GetPage(
      name: AppRoutes.walletPayInStore,
      page: () => const PayInStoreScreen(),
    ),
    GetPage(
      name: AppRoutes.walletReferral,
      page: () => const ReferralScreen(),
    ),
    // Engagement (docs/ENGAGEMENT.md): reviews, favourites, coupons.
    GetPage(
      name: ReviewsScreen.route,
      page: () => const ReviewsScreen(),
    ),
    GetPage(
      name: FavouritesScreen.route,
      page: () => const FavouritesScreen(),
    ),
    GetPage(
      name: MyCouponsScreen.route,
      page: () => const MyCouponsScreen(),
    ),
    GetPage(
      name: AppRoutes.profileAddresses,
      page: () => const SavedAddressesScreen(),
      binding: SavedAddressesBinding(),
    ),
    GetPage(
      name: AppRoutes.profileAddressForm,
      page: () => AddressFormScreen(controllerTag: AddressFormBinding.lastTag),
      binding: AddressFormBinding(),
    ),
    GetPage(
      name: AppRoutes.profileSettings,
      page: () => const SettingsScreen(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.profileLanguage,
      page: () => const LanguageScreen(),
    ),
    GetPage(
      name: AppRoutes.profileHelp,
      page: HelpScreen.fromRoute,
    ),
    GetPage(
      name: AppRoutes.accountDeletion,
      page: () => const AccountDeletionScreen(),
      binding: AccountDeletionBinding(),
    ),
    GetPage(
      name: AppRoutes.signInMethods,
      page: () => const SignInMethodsScreen(),
      binding: SignInMethodsBinding(),
    ),
    // Category landings: the Screen Builder screen `category.{slug}`.
    GetPage(
      name: AppRoutes.category,
      page: () =>
          ScreenPage.fromRoute('category.${Get.parameters['id'] ?? ''}'),
    ),
    GetPage(
      name: AppRoutes.page,
      page: () => ScreenPage.fromRoute('page.${Get.parameters['slug'] ?? ''}'),
    ),
    GetPage(
      name: AppRoutes.screenSeeAll,
      page: ScreenSeeAllScreen.fromRoute,
    ),
    GetPage(
      name: AppRoutes.screen,
      page: () => ScreenPage.fromRoute(Get.parameters['key'] ?? 'home'),
    ),
    GetPage(
      name: AppRoutes.collection,
      page: ScreenCollectionScreen.fromRoute,
    ),
    // Device preview of a draft (spec P2.9), opened by a rapidmart:// link.
    GetPage(
      name: AppRoutes.screenPreview,
      page: ScreenPage.previewFromRoute,
    ),
    GetPage(
      name: AppRoutes.sellers,
      page: () => const SellersScreen(),
      bindings: [
        SellersBinding(),
        SellersCreditBinding(),
      ],
    ),
    GetPage(
      name: AppRoutes.seller,
      page: () => SellerStorefrontScreen(
          controllerTag: SellerStorefrontBinding.lastTag),
      binding: SellerStorefrontBinding(),
    ),
    GetPage(
      name: AppRoutes.messages,
      page: () => const MessagesScreen(),
      binding: MessagesBinding(),
    ),
    // More specific than /chat/:conversationId — must be registered first.
    GetPage(
      name: AppRoutes.chatByOrder,
      page: () => ChatScreen(controllerTag: ChatBinding.lastTag),
      binding: ChatBinding(),
    ),
    GetPage(
      name: AppRoutes.chat,
      page: () => ChatScreen(controllerTag: ChatBinding.lastTag),
      binding: ChatBinding(),
    ),
    GetPage(
      name: AppRoutes.promotion,
      page: () => const PromotionScreen(),
      binding: PromotionBinding(),
    ),
    GetPage(
      name: AppRoutes.snap,
      page: () => const SnapCaptureScreen(),
      binding: SnapCaptureBinding(),
    ),
    GetPage(
      name: AppRoutes.snapAnalyzing,
      page: () => const SnapAnalyzingScreen(),
      binding: SnapAnalyzingBinding(),
    ),

    GetPage(
      name: AppRoutes.profileKyc,
      page: () {
        final args = Get.arguments;

        final int vendorId = args is num
            ? args.toInt()
            : args is Map && args['vendorId'] is num
                ? (args['vendorId'] as num).toInt()
                : 0;

        return CreditKycScreen(vendorId: 26);
      },
    ),
    GetPage(
      name: AppRoutes.profileCreditRequests,
      page: () => const CreditRequestsScreen(),
      binding: SellersCreditBinding(),
    ),
  ];
}
