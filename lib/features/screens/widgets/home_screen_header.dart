import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_customer/core/network/api_media.dart';
import 'package:rapidmart_customer/features/home/controllers/home_controller.dart';
import 'package:rapidmart_customer/features/home/model/hoome_banner_model.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show
        HeaderSearchData,
        HeaderSearchSection,
        HostListener,
        ResolvedSection,
        ScreenHost,
        ScreenThemeScope;
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/session_store.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/address_label.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../notifications/data/inbox_controller.dart';
import 'dart:async';

/// The home screen's `header_search`: the package's own title/address and
/// search bar, plus the app chrome the section catalogue has no slot for —
/// Snap to Shop and the notifications bell with its unread badge.
///
/// Registered only for the `home` screen. Because it replaces the default
/// builder, ScreenView does not pin the home search bar even when the
/// section is `sticky` (the default home header isn't sticky).
class HomeScreenHeader extends StatelessWidget {
  const HomeScreenHeader(
      {super.key, required this.section, required this.host});

  final ResolvedSection section;
  final ScreenHost host;

  /// Light (white) chrome: from the campaign skin when it colours the
  /// header (P2.4), else from the section's own background.
  bool _onColor(BuildContext context) {
    final skin = ScreenThemeScope.maybeOf(context);
    if (skin != null &&
        (skin.headerBackground != null || skin.headerForeground != null)) {
      return skin.lightChromeOn(skin.headerBackground?.color ??
          section.appearance.background?.color ??
          RapidColors.surface);
    }
    final bg = section.appearance.background;
    if (bg == null) return false;
    if (bg.isToken && bg.token != 'primary' && bg.token != 'ink') return false;
    return ThemeData.estimateBrightnessForColor(bg.color) == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    final onColor = _onColor(context);
    // No greeting headline: the address, search and live order move up.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: _AddressButton(
                  host: host,
                  onColor: onColor,
                  etaLabel: section.dataAs<HeaderSearchData>()?.etaLabel,
                ),
              ),
              const SizedBox(width: 12),
              _Bell(onColor: onColor),
            ],
          ),
        ),
        // The package's search field, with Snap to Shop inside its end.
        Stack(
          children: [
            HeaderSearchSection.bar(section, host, filled: true),
            PositionedDirectional(
              end: 20,
              top: 8,
              height: 46,
              child: _SnapButton(),
            ),
          ],
        ),

        // Promotional banner below search
        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
          child: _HomePromoBanner(
            onTap: () => host.onSearchTap(null),
          ),
        ),
      ],
    );
  }
}

//* Banner section.

class _HomePromoBanner extends StatefulWidget {
  const _HomePromoBanner({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<_HomePromoBanner> createState() => _HomePromoBannerState();
}

class _HomePromoBannerState extends State<_HomePromoBanner> {
  final HomeController controller = Get.find<HomeController>();

  final PageController _pageController = PageController();

  Timer? _sliderTimer;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _sliderTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) {
        final count = controller.homeBanners.length;

        if (!mounted || count <= 1 || !_pageController.hasClients) {
          return;
        }

        final nextIndex = (_currentIndex + 1) % count;

        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    _sliderTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _imageUrl(HomeBanner banner) {
    return resolveMediaUrl(banner.imageUrl) ?? banner.imageUrl;
  }

  Future<void> _onBannerTap(HomeBanner banner) async {
    final target = banner.linkTarget?.trim() ?? '';

    if (banner.linkType.toLowerCase() == 'url' && target.isNotEmpty) {
      final uri = Uri.tryParse(target);

      if (uri == null || !['http', 'https'].contains(uri.scheme)) {
        return;
      }

      try {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } catch (error) {
        debugPrint('Banner URL error: $error');
      }

      return;
    }

    widget.onTap();
  }

  Alignment _overlayAlignment(String position) {
    switch (position) {
      case 'top_left':
        return Alignment.topLeft;
      case 'top_right':
        return Alignment.topRight;
      case 'bottom_right':
        return Alignment.bottomRight;
      case 'center':
        return Alignment.center;
      case 'bottom_left':
      default:
        return Alignment.bottomLeft;
    }
  }

  Widget _buildBanner(HomeBanner banner) {
    return GestureDetector(
      onTap: () => _onBannerTap(banner),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            _imageUrl(banner),
            fit: BoxFit.cover,

            // Show shimmer until the image is fully loaded.
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                return child;
              }

              return const SizedBox.expand(
                child: _BannerShimmer(),
              );
            },

            errorBuilder: (context, error, stackTrace) {
              debugPrint('Banner image error: $error');

              return Container(
                color: RapidColors.surface2,
                alignment: Alignment.center,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: RapidColors.inkMuted,
                ),
              );
            },
          ),
          // Optional overlay.
          if (banner.overlayEnabled)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: banner.overlayGradient ? null : Colors.black54,
                  gradient: banner.overlayGradient
                      ? LinearGradient(
                          begin: banner.overlayPosition.startsWith('top')
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          end: banner.overlayPosition.startsWith('top')
                              ? Alignment.bottomCenter
                              : Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.65),
                            Colors.transparent,
                          ],
                        )
                      : null,
                ),
              ),
            ),

          if (banner.overlayEnabled)
            Align(
              alignment: _overlayAlignment(
                banner.overlayPosition,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (banner.badgeText != null)
                      Text(
                        banner.badgeText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 5),
                    Text(
                      banner.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (banner.subtitle != null)
                      Text(
                        banner.subtitle!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIndicators(int count) {
    if (count <= 1) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          count,
          (index) {
            final active = index == _currentIndex;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active
                    ? RapidColors.primary
                    : RapidColors.inkMuted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final banners = controller.homeBanners.toList();
      final loading = controller.isBannersLoading.value;

      if (banners.isEmpty && loading) {
        return const AspectRatio(
          aspectRatio: 358 / 168,
          child: ClipRRect(
            borderRadius: BorderRadius.all(
              Radius.circular(18),
            ),
            child: _BannerShimmer(),
          ),
        );
      }

      if (banners.isEmpty) {
        return const SizedBox.shrink();
      }

      final ratio = banners.first.aspectRatio;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: ratio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: PageView.builder(
                key: ValueKey(banners.length),
                controller: _pageController,
                itemCount: banners.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildBanner(banners[index]);
                },
              ),
            ),
          ),
          _buildIndicators(banners.length),
        ],
      );
    });
  }
}

class _BannerShimmer extends StatefulWidget {
  const _BannerShimmer();

  @override
  State<_BannerShimmer> createState() => _BannerShimmerState();
}

class _BannerShimmerState extends State<_BannerShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = RapidColors.surface2;
    final highlightColor = RapidColors.surface;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            final value = _controller.value * 2;

            return LinearGradient(
              begin: Alignment(-1 + value, 0),
              end: Alignment(0 + value, 0),
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: const [
                0.1,
                0.5,
                0.9,
              ],
            ).createShader(rect);
          },
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: baseColor,
      ),
    );
  }
}

/// "DELIVERY IN 15 MIN" (the grocery promise; "DELIVER TO" without one)
/// over the address on one line with ▾.
class _AddressButton extends StatelessWidget {
  const _AddressButton(
      {required this.host, required this.onColor, this.etaLabel});

  final ScreenHost host;
  final bool onColor;
  final String? etaLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = onColor ? Colors.white : RapidColors.ink;
    final muted =
        onColor ? Colors.white.withValues(alpha: 0.8) : RapidColors.inkMuted;
    final eyebrow = etaLabel != null
        ? l10n.groceryDeliveryIn(etaLabel!)
        : l10n.homeDeliverTo;
    return HostListener(
      host: host,
      builder: (context) {
        final label = host.deliveryAddressLabel();
        // A saved address leads with its name: "Home · Marina Walk, …".
        final name = Get.isRegistered<SessionStore>()
            ? Get.find<SessionStore>().deliveryAddressName
            : null;
        final address = label == null
            ? host.strings.chooseAddress
            : name != null
                ? '${addressLabelDisplay(l10n, name)} · ${withoutPlusCode(label)}'
                : withoutPlusCode(label);
        return Semantics(
          button: true,
          label: '$eyebrow, ${label ?? address}',
          child: ExcludeSemantics(
            child: InkWell(
              onTap: host.onAddressTap,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.micro.copyWith(
                      fontSize: 11,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: onColor ? Colors.white : RapidColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RapidTextStyles.bodyMedium
                              .weight(FontWeight.w800)
                              .copyWith(fontSize: 16, height: 1.25, color: ink),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PhosphorIcon(PhosphorIconsBold.caretDown,
                          size: 13, color: muted),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Snap to Shop, inside the search field's end — only when the server can
/// serve it (an AI key is set).
class _SnapButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AppConfigController>()) {
      return const SizedBox.shrink();
    }
    final config = Get.find<AppConfigController>();
    return Obx(
        () => config.snapToShop ? _button(context) : const SizedBox.shrink());
  }

  Widget _button(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: context.l10n.homeSnapToShop,
          child: InkWell(
            onTap: AppNav.toSnap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 42,
              height: 46,
              child: Center(
                child: PhosphorIcon(PhosphorIconsRegular.camera,
                    size: 19, color: RapidColors.ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The notifications bell with its unread badge.
class _Bell extends StatelessWidget {
  const _Bell({required this.onColor});

  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = onColor ? Colors.white : RapidColors.ink;

    Widget circle(IconData icon) => Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: onColor
                ? Colors.white.withValues(alpha: 0.18)
                : RapidColors.surface2,
            shape: BoxShape.circle,
          ),
          child: Center(child: PhosphorIcon(icon, size: 19, color: ink)),
        );

    return Semantics(
      button: true,
      label: l10n.homeNotifications,
      child: GestureDetector(
        onTap: AppNav.toNotifications,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            circle(PhosphorIconsRegular.bell),
            if (Get.isRegistered<InboxController>())
              Obx(() {
                final unread =
                    Get.find<InboxController>().unreadNotifications.value;
                if (unread == 0) return const SizedBox.shrink();
                return PositionedDirectional(
                  top: -2,
                  end: -2,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 17, minHeight: 17),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: RapidColors.accent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: RapidColors.surface, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: RapidTextStyles.micro.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: RapidColors.onAccent,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
