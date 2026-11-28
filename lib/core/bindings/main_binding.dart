import 'package:get/get.dart';

import '../controllers/main_shell_controller.dart';
import '../../features/cart/controllers/cart_controller.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/orders/controllers/my_orders_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainShellController(), permanent: true);
    Get.put(HomeController(), permanent: true);
    Get.put(CartController(), permanent: true);
    // Not permanent: tied to the shell route, so signing out (which leaves
    // the shell) never shows the next account the previous one's orders.
    Get.put(MyOrdersController(), tag: MyOrdersController.tabTag);
  }
}
