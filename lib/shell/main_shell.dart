import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../core/controllers/main_shell_controller.dart';
import '../core/i18n/l10n.dart';
import '../features/cart/controllers/cart_controller.dart';
import '../features/cart/screens/cart_screen.dart';
import '../features/orders/controllers/my_orders_controller.dart';
import '../features/orders/screens/my_orders_screen.dart';
import '../features/engagement/widgets/pending_link_launcher.dart';
import '../features/orders/review_prompt/review_prompt_service.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/screens/screens/screen_page.dart';
import 'customer_bottom_nav.dart';

class MainShell extends GetView<MainShellController> {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Asks about the last delivered order once per session (review sheet).
    // A share link opened before sign-in opens on top once the shell is up.
    return PendingLinkLauncher(
      child: ReviewPromptHost(
        child: Scaffold(
          backgroundColor: RapidColors.surface,
          body: Obx(
            () {
              final current = controller.currentIndex.value;
              // Order matches the MainShellController tab constants.
              final tabs = <Widget>[
                // The home feed is the Screen Builder `home` screen (spec §10).
                const ScreenPage(screenKey: 'home', embedded: true),
                const MyOrdersScreen(
                    controllerTag: MyOrdersController.tabTag, embedded: true),
                const CartScreen(),
                const ProfileScreen(),
              ];
              return IndexedStack(
                index: current,
                children: [
                  // Hidden tabs stay mounted but don't tick: a shimmer or
                  // pulse in one would otherwise redraw forever off screen.
                  for (final (i, tab) in tabs.indexed)
                    TickerMode(enabled: i == current, child: tab),
                ],
              );
            },
          ),
          bottomNavigationBar: Obx(() {
            final cartCount = Get.isRegistered<CartController>()
                ? Get.find<CartController>()
                    .carts
                    .fold<int>(0, (sum, cart) => sum + cart.itemCount)
                : 0;
            return CustomerBottomNav(
              currentIndex: controller.currentIndex.value,
              onTap: controller.onTabTapped,
              items: [
                CustomerNavItem(
                  icon: PhosphorIconsRegular.house,
                  activeIcon: PhosphorIconsFill.house,
                  label: l10n.navHome,
                ),
                CustomerNavItem(
                  icon: PhosphorIconsRegular.receipt,
                  activeIcon: PhosphorIconsFill.receipt,
                  label: l10n.navOrders,
                ),
                CustomerNavItem(
                  icon: PhosphorIconsRegular.shoppingCartSimple,
                  activeIcon: PhosphorIconsFill.shoppingCartSimple,
                  label: l10n.navCart,
                  badge: cartCount,
                ),
                CustomerNavItem(
                  icon: PhosphorIconsRegular.user,
                  activeIcon: PhosphorIconsFill.user,
                  label: l10n.navProfile,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
