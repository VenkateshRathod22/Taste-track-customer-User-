import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

/// One tab of [CustomerBottomNav].
class CustomerNavItem {
  const CustomerNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// A count shown on the icon (the cart's items); hidden at 0.
  final int badge;
}

/// The customer app shell's bottom bar: Home, Offers, Orders, Cart (with its
/// item count) and Profile. Styled like the shared `RapidBottomNav`, which only
/// knows the three fixed tabs and no badges.
class CustomerBottomNav extends StatelessWidget {
  const CustomerBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<CustomerNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RapidColors.surface,
        border: Border(top: BorderSide(color: RapidColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    active: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final CustomerNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? RapidColors.primary : RapidColors.inkMuted;
    final badge = item.badge;
    return Semantics(
      button: true,
      selected: active,
      label: badge > 0 ? '${item.label} ($badge)' : item.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                PhosphorIcon(
                  active ? item.activeIcon : item.icon,
                  size: 22,
                  color: color,
                ),
                if (badge > 0)
                  PositionedDirectional(
                    top: -5,
                    end: -10,
                    child: _Badge(count: badge),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: RapidFonts.body,
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 17),
      height: 17,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: RapidColors.primary,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: RapidColors.surface, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          fontFamily: RapidFonts.body,
          fontSize: 9.5,
          height: 1,
          fontWeight: FontWeight.w800,
          color: RapidColors.onPrimary,
        ),
      ),
    );
  }
}
