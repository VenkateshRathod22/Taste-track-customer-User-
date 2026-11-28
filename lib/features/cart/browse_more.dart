import 'package:get/get.dart';

import '../../core/navigation/app_nav.dart';
import '../../core/routes/app_routes.dart';
import 'models/shop_cart.dart';

/// The page of the store a basket belongs to.
String storeRouteFor(ShopCart cart) => switch (cart.kind) {
      ShopKind.grocery => AppRoutes.groceryModule,
      ShopKind.food => AppRoutes.foodRestaurantWithId(cart.rawId),
      ShopKind.shop => AppRoutes.sellerWithId(cart.rawId),
    };

/// "Add more" from a basket (cart or checkout): back to the store the items
/// came from, whichever screen opened the basket.
void browseMore(ShopCart cart) {
  switch (cart.kind) {
    case ShopKind.grocery:
      AppNav.toGroceryModule();
    case ShopKind.food:
      AppNav.toRestaurant(cart.rawId);
    case ShopKind.shop:
      AppNav.toSeller(cart.rawId);
  }
}

/// [browseMore] from a screen that closes first (checkout): when the store
/// is the page right under it, going back is enough — pushing it again
/// would stack a second copy of the same store.
void closeAndBrowseMore(ShopCart? cart) {
  // A plain Get.back() only dismisses a snackbar if one is up; this always
  // leaves checkout.
  Get.back(closeOverlays: true);
  if (cart != null && Get.currentRoute != storeRouteFor(cart)) {
    browseMore(cart);
  }
}
