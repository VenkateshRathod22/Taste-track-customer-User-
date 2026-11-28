import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/controllers/main_shell_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/widgets/module_back_bar.dart';
import '../browse_more.dart';
import '../controllers/cart_controller.dart';
import '../widgets/grocery_store_mark.dart';
import '../widgets/store_closed_notice.dart';
import '../../sellers/data/store_status.dart';
import '../../sellers/widgets/store_availability_text.dart';
import '../../../core/money/money.dart';

String _kindLabel(AppLocalizations l10n, ShopKind kind) {
  switch (kind) {
    case ShopKind.food:
      return l10n.cartKindRestaurant;
    case ShopKind.grocery:
      return l10n.cartKindGrocery;
    case ShopKind.shop:
      return l10n.cartKindShop;
  }
}

IconData _kindIcon(ShopKind kind) {
  switch (kind) {
    case ShopKind.food:
      return PhosphorIconsFill.forkKnife;
    case ShopKind.grocery:
      return PhosphorIconsFill.shoppingCartSimple;
    case ShopKind.shop:
      return PhosphorIconsFill.storefront;
  }
}

/// Where "browse more from this shop" and "go to checkout" land, per kind.
void _checkoutFor(ShopCart cart) => AppNav.toCheckout(cart.shopId);

/// "Your carts" — one card per shop the customer has items from. Tapping a
/// card opens [ShopCartDetailScreen] scoped to just that basket.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartController get controller => Get.find<CartController>();
  Worker? _tabWorker;

  @override
  void initState() {
    super.initState();
    // The cart tab lives in an IndexedStack: refresh prices, stock and
    // store hours whenever it's shown, not just when first built.
    if (Get.isRegistered<MainShellController>()) {
      _tabWorker =
          ever<int>(Get.find<MainShellController>().currentIndex, (index) {
        if (index == MainShellController.cartTab) {
          controller.refreshFromServer();
        }
      });
    }
    controller.refreshFromServer();
  }

  @override
  void dispose() {
    _tabWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.carts.isEmpty) return _buildEmpty(context);
      final l10n = context.l10n;

      return Scaffold(
        backgroundColor: RapidColors.surface2,
        body: Column(
          children: [
            // A tab: no back button. The white bar owns the top inset.
            DecoratedBox(
              decoration: BoxDecoration(
                color: RapidColors.surface,
                border: Border(bottom: BorderSide(color: RapidColors.border)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.cartYourCarts,
                              style: RapidTextStyles.bodyMedium
                                  .weight(FontWeight.w800)
                                  .copyWith(
                                    fontSize: 20,
                                    letterSpacing: -0.3,
                                    color: RapidColors.ink,
                                  ),
                            ),
                            Text(
                              l10n.cartStoresSeparate(controller.carts.length),
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _confirmClearAll(context),
                        style: TextButton.styleFrom(
                          foregroundColor: RapidColors.inkMuted,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(44, 36),
                        ),
                        child: Text(
                          l10n.cartClearAll,
                          style: RapidTextStyles.captionBold.copyWith(
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            color: RapidColors.inkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                itemCount: controller.carts.length,
                itemBuilder: (_, i) => _ShopCartCard(cart: controller.carts[i]),
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await RapidDialog.confirmDestructive(
      context: context,
      title: l10n.cartClearAllTitle,
      body: Text(l10n.cartClearAllBody, textAlign: TextAlign.center),
      confirmLabel: l10n.cartClearAll,
      cancelLabel: l10n.commonCancel,
    );
    if (ok == true) controller.clearAll();
  }

  Widget _buildEmpty(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(PhosphorIconsRegular.shoppingCartSimple,
                  size: 64, color: RapidColors.border),
              const SizedBox(height: 16),
              Text(l10n.cartEmptyTitle,
                  style: RapidTextStyles.heading.copyWith(fontSize: 24)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  l10n.cartEmptyBody,
                  textAlign: TextAlign.center,
                  style: RapidTextStyles.body
                      .copyWith(color: RapidColors.inkMuted),
                ),
              ),
              const SizedBox(height: 24),
              RapidButton(
                  label: l10n.cartStartShopping,
                  onPressed: AppNav.toHome,
                  expand: false),
            ],
          ),
        ),
      ),
    );
  }
}

/// One store's basket (CHECKOUT_V2 scale): logo, name, kind · ETA ·
/// status, item thumbnails, the one line that matters (below the minimum,
/// close to free delivery) and the total with View cart / Checkout. A store
/// that can't take orders now shrinks to a single row with Schedule.
class _ShopCartCard extends StatelessWidget {
  const _ShopCartCard({required this.cart});

  final ShopCart cart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final status = StoreStatusRegistry.of(cart.rawId);
      final subtotal = cart.subtotal;
      final closed = status != null && !status.canOrder;
      final minOrder = status?.minOrder;
      final belowMin =
          !closed && minOrder != null && minOrder > 0 && subtotal < minOrder;
      final freeMin = status?.freeDeliveryMin;
      final nearFree = !closed &&
          !belowMin &&
          freeMin != null &&
          freeMin > 0 &&
          subtotal < freeMin;
      final promo = cart.appliedPromoCode.value;

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RapidColors.border),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () =>
                Get.to(() => ShopCartDetailScreen(shopId: cart.shopId)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardTop(cart: cart, status: status),
                  if (closed)
                    _ClosedFooter(cart: cart, status: status)
                  else ...[
                    const SizedBox(height: 12),
                    _Thumbs(cart: cart, promo: promo),
                    if (belowMin)
                      _ProgressLine(
                        icon: PhosphorIconsBold.warningCircle,
                        text: l10n.cartMinOrderRemaining(
                            Money.format(minOrder - subtotal),
                            Money.format(minOrder)),
                        progress: subtotal / minOrder,
                        color: RapidColors.warning,
                        background: RapidColors.warningSoft,
                      )
                    else if (nearFree)
                      _ProgressLine(
                        icon: PhosphorIconsBold.moped,
                        text: l10n.screenAddMoreForFreeDelivery(
                            Money.format(freeMin - subtotal)),
                        progress: subtotal / freeMin,
                        color: RapidColors.success,
                        background: RapidColors.successSoft,
                      ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: RapidColors.border),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _Total(cart: cart)),
                        _CardButton(
                          label:
                              belowMin ? l10n.cartAddItems : l10n.cartViewCart,
                          onTap: belowMin
                              ? () => browseMore(cart)
                              : () => Get.to(() =>
                                  ShopCartDetailScreen(shopId: cart.shopId)),
                        ),
                        const SizedBox(width: 8),
                        _CardButton(
                          label: l10n.cartCheckout,
                          primary: true,
                          onTap: belowMin ? null : () => _checkoutFor(cart),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _CardTop extends StatelessWidget {
  const _CardTop({required this.cart, required this.status});

  final ShopCart cart;
  final StoreStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = _kindLabel(l10n, cart.kind);
    final tag = status == null ? null : storeStatusTag(l10n, status!);
    final strong =
        RapidTextStyles.caption.weight(FontWeight.w700).copyWith(fontSize: 12);
    final meta = <InlineSpan>[
      TextSpan(text: kind),
      if (cart.shopEta.isNotEmpty) TextSpan(text: '  ·  ${cart.shopEta}'),
      if (tag != null)
        TextSpan(
          text: '  ·  $tag',
          style: strong.copyWith(color: RapidColors.danger),
        )
      else if (status != null)
        TextSpan(
          text: '  ·  ${l10n.hoursOpenNow}',
          style: strong.copyWith(color: RapidColors.success),
        ),
    ];
    return Row(
      children: [
        Opacity(
          opacity: tag == null ? 1 : 0.6,
          child: _ShopAvatar(cart: cart),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cart.shopName.isEmpty ? kind : cart.shopName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    RapidTextStyles.bodyMedium.weight(FontWeight.w800).copyWith(
                          fontSize: 14.5,
                          color: RapidColors.ink,
                        ),
              ),
              Text.rich(
                TextSpan(children: meta),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RapidTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          tooltip: l10n.cartOptions,
          icon: PhosphorIcon(PhosphorIconsBold.dotsThree,
              size: 20, color: RapidColors.inkMuted),
          onSelected: (_) => Get.find<CartController>().clearShop(cart.shopId),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'remove',
              child: Row(
                children: [
                  PhosphorIcon(PhosphorIconsRegular.trash,
                      size: 18, color: RapidColors.danger),
                  const SizedBox(width: 10),
                  Text(l10n.cartRemoveCart),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Item photos with their quantities, "+N", and the applied code.
class _Thumbs extends StatelessWidget {
  const _Thumbs({required this.cart, required this.promo});

  final ShopCart cart;
  final String? promo;

  @override
  Widget build(BuildContext context) {
    const shown = 4;
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          for (final item in cart.items.take(shown))
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _ItemThumb(item: item),
            ),
          if (cart.items.length > shown)
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('+${cart.items.length - shown}',
                  style: RapidTextStyles.captionBold.copyWith(fontSize: 12)),
            ),
          if (promo != null) ...[
            const SizedBox(width: 4),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: RapidColors.successSoft,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                      color: RapidColors.success.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(PhosphorIconsBold.check,
                        size: 12, color: RapidColors.success),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        promo!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.captionBold.copyWith(
                            fontSize: 11.5, color: RapidColors.success),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Add Rs 56 more to reach the Rs 500 minimum" with a thin bar.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.icon,
    required this.text,
    required this.progress,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String text;
  final double progress;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PhosphorIcon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  text,
                  style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 12,
                    color: Color.lerp(color, RapidColors.ink, 0.35),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              color: color,
              backgroundColor: RapidColors.ink.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.cart});

  final ShopCart cart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Money.format(cart.subtotal),
          style: RapidTextStyles.price
              .weight(FontWeight.w800)
              .copyWith(fontSize: 15, color: RapidColors.ink),
        ),
        Text(context.l10n.ordersItemCount(cart.itemCount),
            style: RapidTextStyles.caption.copyWith(fontSize: 11.5)),
      ],
    );
  }
}

/// 38 px outlined / filled button on a cart card.
class _CardButton extends StatelessWidget {
  const _CardButton(
      {required this.label, required this.onTap, this.primary = false});

  final String label;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = primary
        ? (enabled ? RapidColors.primary : RapidColors.surface2)
        : RapidColors.surface;
    final fg = primary
        ? (enabled ? RapidColors.onPrimary : RapidColors.inkMuted)
        : RapidColors.ink;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: primary ? BorderSide.none : BorderSide(color: RapidColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Text(
              label,
              maxLines: 1,
              style: RapidTextStyles.captionBold
                  .weight(primary ? FontWeight.w800 : FontWeight.w700)
                  .copyWith(
                    fontSize: 13,
                    color: fg,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A store that can't take orders now: one row with the first item, the
/// total and Schedule (when it takes scheduled orders) or View cart.
class _ClosedFooter extends StatelessWidget {
  const _ClosedFooter({required this.cart, required this.status});

  final ShopCart cart;
  final StoreStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canSchedule = status?.canSchedule ?? false;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          if (cart.items.isNotEmpty)
            Opacity(opacity: 0.7, child: _ItemThumb(item: cart.items.first)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Money.format(cart.subtotal),
                  style: RapidTextStyles.price
                      .weight(FontWeight.w800)
                      .copyWith(fontSize: 15, color: RapidColors.ink),
                ),
                Text(
                  canSchedule
                      ? '${l10n.ordersItemCount(cart.itemCount)} · ${l10n.cartScheduleLater}'
                      : l10n.ordersItemCount(cart.itemCount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.caption.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          _CardButton(
            label: canSchedule ? l10n.checkoutSchedule : l10n.cartViewCart,
            onTap: canSchedule
                ? () => _checkoutFor(cart)
                : () => Get.to(() => ShopCartDetailScreen(shopId: cart.shopId)),
          ),
        ],
      ),
    );
  }
}

/// "<Store> is closed right now…" under a basket whose store the app
/// knows can't take orders (from a store page seen this session). Checkout
/// re-checks with the server either way.
class _StoreStatusLine extends StatelessWidget {
  const _StoreStatusLine({
    required this.cart,
    this.padding = const EdgeInsetsDirectional.only(top: 10),
  });

  final ShopCart cart;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = StoreStatusRegistry.of(cart.rawId);
      if (status == null || status.canOrder) return const SizedBox.shrink();
      return Padding(
        padding: padding,
        child: StoreClosedNotice(
          status: status,
          storeName: cart.shopName,
          compact: true,
        ),
      );
    });
  }
}

/// The shop's leading avatar: the store's logo, from the basket or (for a
/// basket saved before it was known) the last seller payload. Without one,
/// the platform's own grocery store gets its designed mark and everyone
/// else a kind icon.
class _ShopAvatar extends StatelessWidget {
  const _ShopAvatar({required this.cart});

  static const _size = 42.0;

  final ShopCart cart;

  @override
  Widget build(BuildContext context) {
    final saved = cart.shopImage;
    final logo = saved != null && saved.isNotEmpty
        ? saved
        : StoreStatusRegistry.logoOf(cart.rawId);
    if (cart.kind == ShopKind.grocery && (logo == null || logo.isEmpty)) {
      return const GroceryStoreMark(size: _size);
    }

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: RapidColors.accentSoft,
        borderRadius: RapidRadius.brMd,
      ),
      clipBehavior: Clip.antiAlias,
      child: logo != null && logo.isNotEmpty
          ? Image.network(
              logo,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: PhosphorIcon(_kindIcon(cart.kind),
                    size: _size * 0.45, color: RapidColors.primary),
              ),
            )
          : Center(
              child: PhosphorIcon(_kindIcon(cart.kind),
                  size: _size * 0.45, color: RapidColors.primary),
            ),
    );
  }
}

class _ItemThumb extends StatelessWidget {
  const _ItemThumb({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final placeholder = PhosphorIcon(PhosphorIconsRegular.image,
        size: 16, color: RapidColors.border);
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                ? Image.network(item.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(child: placeholder))
                : Center(child: placeholder),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: RapidColors.ink,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: RapidColors.surface, width: 2),
              ),
              child: Text(
                '${item.qty}',
                style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 10, height: 1, color: RapidColors.surface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The detailed basket for one shop — items, tip, promo, summary and
/// checkout, scoped entirely to [shopId].
class ShopCartDetailScreen extends StatefulWidget {
  const ShopCartDetailScreen({super.key, required this.shopId});

  final String shopId;

  @override
  State<ShopCartDetailScreen> createState() => _ShopCartDetailScreenState();
}

class _ShopCartDetailScreenState extends State<ShopCartDetailScreen> {
  String get shopId => widget.shopId;

  CartController get _controller => Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    _controller.refreshFromServer();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cart = _controller.cartFor(shopId);
      if (cart == null) return _buildGone(context);
      final l10n = context.l10n;

      return Scaffold(
        // Card stack on the grey canvas (UI_UX_IMPROVEMENTS §3.1).
        backgroundColor: RapidColors.surface2,
        body: Column(
          children: [
            // The white bar owns the top inset so it runs behind the status
            // bar, and stays put while the cards scroll under it.
            DecoratedBox(
              decoration: BoxDecoration(
                color: RapidColors.surface,
                border: Border(bottom: BorderSide(color: RapidColors.border)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ModuleBackBar(
                    title: cart.shopName.isEmpty
                        ? _kindLabel(l10n, cart.kind)
                        : cart.shopName,
                    subtitle: cart.shopEta.isEmpty
                        ? null
                        : l10n.cartDeliveryIn(cart.shopEta),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  _StoreStatusLine(
                    cart: cart,
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                  ),
                  const SizedBox(height: 8),
                  _DetailSection(
                    title: l10n.checkoutYourOrder,
                    badge: l10n.ordersItemCount(cart.itemCount),
                    action: TextButton(
                      onPressed: () => browseMore(cart),
                      style: TextButton.styleFrom(
                        foregroundColor: RapidColors.ink,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(44, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.cartAddMoreItems,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 13,
                          color: RapidColors.ink,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in cart.items) ...[
                          _CartItemTile(
                            item: item,
                            issue: _controller.issueFor(shopId, item),
                            onIncrease: () =>
                                _controller.changeQty(shopId, item, 1),
                            onDecrease: () =>
                                _controller.changeQty(shopId, item, -1),
                          ),
                          if (item != cart.items.last)
                            Divider(height: 1, color: RapidColors.surface2),
                        ],
                        _FreeDeliveryProgress(cart: cart),
                        const SizedBox(height: 12),
                        _feesNote(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildCheckoutBar(context, cart),
      );
    });
  }

  Widget _buildGone(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(PhosphorIconsRegular.shoppingCartSimple,
                  size: 56, color: RapidColors.border),
              const SizedBox(height: 14),
              Text(l10n.cartThisCartEmpty,
                  style: RapidTextStyles.heading.copyWith(fontSize: 20)),
              const SizedBox(height: 20),
              RapidButton(
                  label: l10n.cartBackToCarts,
                  onPressed: AppNav.back,
                  expand: false),
            ],
          ),
        ),
      ),
    );
  }

  /// Only the subtotal is known here (the bar below shows it). Delivery,
  /// service fee, tip and promo depend on the address and the store, so
  /// checkout asks the server.
  Widget _feesNote(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: PhosphorIcon(PhosphorIconsRegular.info,
              size: 14, color: RapidColors.inkMuted),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.l10n.cartFeesAtCheckout,
            style: RapidTextStyles.caption.copyWith(fontSize: 12, height: 1.35),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutBar(BuildContext context, ShopCart cart) {
    final l10n = context.l10n;
    return Obx(() {
      // A line the server would refuse (gone, sold out, too many): fix it
      // here rather than at the checkout quote.
      final issues = _controller.hasBlockingIssues(shopId);
      // Below the store's minimum order (D5): checkout would refuse it.
      final minOrder = StoreStatusRegistry.of(cart.rawId)?.minOrder;
      final short = minOrder == null ? 0.0 : minOrder - cart.subtotal;
      final blocked = issues || short > 0;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (blocked)
            ColoredBox(
              color: RapidColors.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  issues
                      ? l10n.cartFixItemsToCheckout
                      : l10n.cartBelowMinimum(
                          Money.format(short),
                          cart.shopName.isEmpty
                              ? _kindLabel(l10n, cart.kind)
                              : cart.shopName),
                  textAlign: TextAlign.center,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.danger),
                ),
              ),
            ),
          RapidSummaryFooter(
            totalLabel: l10n.commonSubtotal,
            total: Money.format(cart.subtotal),
            caption: l10n.ordersItemCount(cart.itemCount),
            action: RapidButton(
              label: l10n.cartCheckout,
              variant: RapidButtonVariant.primary,
              icon: PhosphorIcon(context.forwardArrow),
              onPressed: blocked ? null : () => _checkoutFor(cart),
            ),
          ),
        ],
      );
    });
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    this.issue,
  });

  final CartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  /// What the last refresh found wrong with this line, if anything.
  final CartLineIssue? issue;

  String? _issueText(AppLocalizations l10n) {
    final issue = this.issue;
    if (issue == null) return null;
    return switch (issue.kind) {
      CartLineIssueKind.unavailable => l10n.cartIssueUnavailable,
      CartLineIssueKind.outOfStock => l10n.cartIssueOutOfStock,
      CartLineIssueKind.optionUnavailable => l10n.cartIssueOptionUnavailable,
      CartLineIssueKind.limitedStock => l10n.cartIssueOnlyLeft(issue.left ?? 0),
      CartLineIssueKind.priceChanged =>
        l10n.cartIssuePriceChanged(Money.format(issue.previousPrice ?? 0)),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                ? Image.network(
                    item.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => PhosphorIcon(
                      PhosphorIconsRegular.image,
                      size: 22,
                      color: RapidColors.border,
                    ),
                  )
                : PhosphorIcon(PhosphorIconsRegular.image,
                    size: 22, color: RapidColors.border),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RapidTextStyles.bodyMedium
                      .weight(FontWeight.w600)
                      .copyWith(
                        fontSize: 13.5,
                        height: 1.3,
                        color: RapidColors.ink,
                      ),
                ),
                if (item.variantLabel != null &&
                    item.variantLabel!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.variantLabel!,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ] else if (item.unit.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(item.unit,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12)),
                ],
                const SizedBox(height: 4),
                Text(
                  Money.format(item.price),
                  style: RapidTextStyles.price.weight(FontWeight.w800).copyWith(
                        fontSize: 13.5,
                      ),
                ),
                if (_issueText(context.l10n) case final text?) ...[
                  const SizedBox(height: 3),
                  Text(
                    text,
                    style: RapidTextStyles.caption.copyWith(
                      fontSize: 11.5,
                      color: issue!.blocksCheckout
                          ? RapidColors.danger
                          : RapidColors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: RapidColors.surface2,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _QtyButton(icon: PhosphorIconsBold.minus, onTap: onDecrease),
                SizedBox(
                  width: 22,
                  child: Text(
                    '${item.qty}',
                    textAlign: TextAlign.center,
                    style: RapidTextStyles.captionBold.copyWith(fontSize: 13.5),
                  ),
                ),
                _QtyButton(
                    icon: PhosphorIconsBold.plus,
                    onTap: onIncrease,
                    filled: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton(
      {required this.icon, required this.onTap, this.filled = false});

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: filled ? RapidColors.primary : RapidColors.surface,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: PhosphorIcon(icon,
              size: 13,
              color: filled ? RapidColors.onPrimary : RapidColors.ink),
        ),
      ),
    );
  }
}

/// "Add Rs 300 more for free delivery" for this basket's store, from its
/// `free_delivery_min` (seen on the store / product payloads). Display
/// only: checkout shows the server's delivery fee.
class _FreeDeliveryProgress extends StatelessWidget {
  const _FreeDeliveryProgress({required this.cart});

  final ShopCart cart;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final threshold = StoreStatusRegistry.of(cart.rawId)?.freeDeliveryMin;
      if (threshold == null || threshold <= 0) return const SizedBox.shrink();
      final subtotal = cart.subtotal;
      final remaining = threshold - subtotal;
      final unlocked = remaining <= 0;
      return _ProgressLine(
        icon:
            unlocked ? PhosphorIconsFill.checkCircle : PhosphorIconsBold.moped,
        text: unlocked
            ? context.l10n.screenFreeDeliveryUnlocked
            : context.l10n
                .screenAddMoreForFreeDelivery(Money.format(remaining)),
        progress: subtotal / threshold,
        color: RapidColors.success,
        background: RapidColors.successSoft,
      );
    });
  }
}

/// A white, full-width block with a 16 px title (CHECKOUT_V2 scale).
class _DetailSection extends StatelessWidget {
  const _DetailSection(
      {required this.title, required this.child, this.badge, this.action});

  final String title;
  final String? badge;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RapidColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RapidTextStyles.bodyMedium
                            .weight(FontWeight.w800)
                            .copyWith(
                              fontSize: 16,
                              letterSpacing: -0.2,
                              color: RapidColors.ink,
                            ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: RapidColors.surface2,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(badge!,
                            style: RapidTextStyles.captionBold
                                .copyWith(fontSize: 12)),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
