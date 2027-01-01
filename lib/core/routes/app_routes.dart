abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const auth = '/auth';
  static const accountSetup = '/account-setup';
  static const locationSetup = '/location-setup';
  static const main = '/main';
  static const product = '/product/:id';
  static const groceryProduct = '/grocery/product/:id';
  static const foodRestaurant = '/food/restaurant/:id';
  static const foodDish = '/food/dish/:id';
  static const checkout = '/checkout';
  static const orderConfirmed = '/order-confirmed/:id';
  static const orderTracking = '/order-tracking/:id';
  static const rate = '/rate/:id';
  static const profileOrders = '/profile/orders';
  static const wallet = '/wallet';
  static const walletTopUp = '/wallet/top-up';
  static const walletPayInStore = '/wallet/pay-in-store';
  static const walletReferral = '/wallet/referral';
  static const profileAddresses = '/profile/addresses';
  static const profileKyc = '/profile/kyc';
  static const profileAddressForm = '/profile/addresses/form';
  static const profileSettings = '/profile/settings';
  static const profileLanguage = '/profile/settings/language';
  static const profileHelp = '/profile/help';
  static const accountDeletion = '/profile/settings/delete-account';
  static const signInMethods = '/profile/settings/sign-in-methods';
  static const notifications = '/notifications';
  static const category = '/category/:id';
  static const groceryCategory = '/grocery/category/:id';
  static const sellers = '/sellers';
  static const seller = '/seller/:id';
  static const messages = '/messages';
  static const chat = '/chat/:conversationId';
  static const chatByOrder = '/chat/order/:orderId';
  static const snap = '/snap';
  static const snapAnalyzing = '/snap/analyzing';
  static const promotion = '/promotion/:id';
  static const search = '/search';
  static const foodSearch = '/food/search';
  static const foodModule = '/module/food';
  static const groceryModule = '/module/grocery';
  static const pharmacyModule = '/module/pharmacy';
  static const shopsModule = '/module/shops';
  static const moduleComingSoon = '/module/coming-soon';
  static const parcel = '/module/parcel';
  static const prescriptionUpload = '/pharmacy/prescription';
  static const prescriptionStatus = '/pharmacy/prescription/:id';
  static const doctorList = '/pharmacy/doctors';
  static const labTestCatalog = '/pharmacy/lab-tests';
  static const labTestSlot = '/pharmacy/lab-tests/slot';
  static const prescriptions = '/pharmacy/prescriptions';
  static const prescriptionQuoteCheckout =
      '/pharmacy/prescription/:id/checkout';
  static const consultations = '/pharmacy/consultations';
  static const labBookings = '/pharmacy/lab-bookings';
  static const labBooking = '/pharmacy/lab-bookings/:id';

  /// Screen Builder: free landing pages (`page.{slug}`), any other screen
  /// key, and a section's "See all" list.
  static const page = '/page/:slug';
  static const screen = '/screen/:key';
  static const screenSeeAll = '/screen-section';
  static const collection = '/collection/:slug';
  static const screenPreview = '/screen-preview';

  static String productWithId(String id) => '/product/$id';
  static String groceryProductWithId(String id) => '/grocery/product/$id';
  static String foodRestaurantWithId(String id) => '/food/restaurant/$id';
  static String orderConfirmedWithId(String id) => '/order-confirmed/$id';
  static String orderTrackingWithId(String id) => '/order-tracking/$id';
  static String rateWithId(String id) => '/rate/$id';
  static String sellerWithId(String id) => '/seller/$id';
  static String categoryWithId(String id) => '/category/$id';
  static String groceryCategoryWithId(String id) => '/grocery/category/$id';
  static String chatWithId(int conversationId) => '/chat/$conversationId';
  static String chatWithOrderId(int orderId) => '/chat/order/$orderId';
  static String promotionWithId(String id) => '/promotion/$id';
  static String pageWithSlug(String slug) => '/page/$slug';
  static String screenWithKey(String key) => '/screen/$key';
  static String collectionWithSlug(String slug) =>
      '/collection/${Uri.encodeComponent(slug)}';
  static String prescriptionStatusWithId(String id) =>
      '/pharmacy/prescription/$id';
  static String prescriptionQuoteCheckoutWithId(String id) =>
      '/pharmacy/prescription/$id/checkout';
  static String labBookingWithId(String id) => '/pharmacy/lab-bookings/$id';
  static const profileCreditRequests = '/profile/credit-requests';
}
