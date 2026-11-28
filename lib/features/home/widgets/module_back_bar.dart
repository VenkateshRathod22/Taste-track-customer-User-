import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';

/// Shared back header for module home screens (Grocery / Pharmacy / Shops /
/// Parcel) and plain pages ([PageBar]) — back button, title, optional
/// subtitle, optional trailing icon or widgets.
class ModuleBackBar extends StatelessWidget {
  const ModuleBackBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.subtitle,
    this.trailingIcon,
    this.onTrailingTap,
    this.actions = const [],
    this.onBack,
    this.backIcon,
    this.onColor = false,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 0),
  });

  final String title;

  /// Replaces the title text (e.g. a copyable order number).
  final Widget? titleWidget;
  final String? subtitle;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;

  /// Extra controls at the end (text buttons and the like).
  final List<Widget> actions;

  /// Defaults to [AppNav.back].
  final VoidCallback? onBack;

  /// Defaults to the locale's back arrow (e.g. a close × for a modal page).
  final IconData? backIcon;

  /// Around the row; zero inside a list that already pads its content.
  final EdgeInsetsGeometry padding;

  /// True when the bar sits on a module's saturated header colour rather than
  /// white: text goes white and both round controls become translucent white
  /// so they read on any of the module hues.
  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final ink = onColor ? Colors.white : RapidColors.ink;
    final muted =
        onColor ? Colors.white.withValues(alpha: 0.8) : RapidColors.inkMuted;
    // On white the back control is the grey disc the module headers use.
    final controlFill =
        onColor ? Colors.white.withValues(alpha: 0.18) : RapidColors.surface2;
    final controlBorder =
        onColor ? Colors.white.withValues(alpha: 0.35) : RapidColors.border;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: context.l10n.commonBack,
            child: GestureDetector(
              onTap: onBack ?? AppNav.back,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: controlFill,
                  shape: BoxShape.circle,
                  border: onColor ? Border.all(color: controlBorder) : null,
                ),
                child: Center(
                  child: PhosphorIcon(backIcon ?? context.backArrow,
                      size: 20, color: ink),
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget ??
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RapidTextStyles.heading.copyWith(
                        fontSize: 19,
                        letterSpacing: -0.2,
                        color: ink,
                      ),
                    ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.caption
                        .copyWith(fontSize: 12.5, color: muted),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            // Text actions fit the 40px row (a default TextButton is 48).
            TextButtonTheme(
              data: TextButtonThemeData(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
          if (trailingIcon != null)
            GestureDetector(
              onTap: onTrailingTap,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  // On white the trailing action is a quiet grey disc; on a
                  // module colour it matches the back control.
                  color: onColor ? controlFill : RapidColors.surface2,
                  shape: BoxShape.circle,
                  border: onColor ? Border.all(color: controlBorder) : null,
                ),
                child: Center(
                  child: PhosphorIcon(trailingIcon!, size: 19, color: ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// [ModuleBackBar] for a Scaffold's `appBar:` slot, so plain pages share the
/// module headers' look. [bottom] (e.g. a TabBar) sits under the title row.
class PageBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.backIcon,
    this.bottom,
  });

  final String title;
  final Widget? titleWidget;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final IconData? backIcon;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(58 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final bottom = this.bottom;
    return Material(
      color: RapidColors.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ModuleBackBar(
              title: title,
              titleWidget: titleWidget,
              subtitle: subtitle,
              actions: actions,
              onBack: onBack,
              backIcon: backIcon,
            ),
            const SizedBox(height: 8),
            if (bottom != null) bottom,
          ],
        ),
      ),
    );
  }
}
