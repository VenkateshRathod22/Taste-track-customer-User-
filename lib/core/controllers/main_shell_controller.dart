import 'package:get/get.dart';

import '../../features/notifications/data/inbox_controller.dart';
import '../../features/orders/controllers/my_orders_controller.dart';

class MainShellController extends GetxController {
  // Offers (UI_UX_IMPROVEMENTS D3) is off the bar for now: its
  // `page.offers` screen still exists to bring back as a tab.
  static const homeTab = 0;
  static const ordersTab = 1;
  static const cartTab = 2;
  static const profileTab = 3;

  final currentIndex = homeTab.obs;

  /// Tabs opened at least once. The shell builds a tab on its first visit,
  /// so start-up doesn't fetch screens the customer may never open.
  final visited = <int>{homeTab}.obs;

  @override
  void onInit() {
    super.onInit();
    // The profile's "Messages" badge would otherwise only refresh on Home
    // or a push; opening the tab is when the customer looks at it.
    ever<int>(currentIndex, (index) {
      visited.add(index);
      if (index == profileTab && Get.isRegistered<InboxController>()) {
        Get.find<InboxController>().refreshCounts();
      }
      // The Orders tab lives in an IndexedStack: bring it up to date
      // whenever it's shown, not only when the shell was first built.
      if (index == ordersTab &&
          Get.isRegistered<MyOrdersController>(
              tag: MyOrdersController.tabTag)) {
        Get.find<MyOrdersController>(tag: MyOrdersController.tabTag)
            .refreshQuietly();
      }
    });
  }

  void onTabTapped(int index) {
    currentIndex.value = index;
  }

  /// Back to a fresh shell — the controller is permanent, so a sign-out
  /// must not leave the next account on the previous one's tab.
  void reset() => currentIndex.value = homeTab;

  bool hasVisited(int tab) => visited.contains(tab);
}
