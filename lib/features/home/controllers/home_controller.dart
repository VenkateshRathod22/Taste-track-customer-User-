import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_customer/features/home/data/home_repository.dart';
import 'package:rapidmart_customer/features/home/model/hoome_banner_model.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../notifications/data/inbox_controller.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_client.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../screens/data/screen_services.dart';
import '../../sellers/controllers/sellers_controller.dart';
import '../../sellers/data/sellers.dart';
import '../widgets/address_picker_sheet.dart';
import '../widgets/home_catalog_empty_state.dart';

/// Shell-level state the Screen Builder pages share: the delivery address
/// line, whether it resolved to a zone, and what happens when it changes
/// (screens refetch for the new zone, baskets are checked against it).
///
/// The home feed itself is the `home` screen (ScreenPage) — this controller
/// no longer loads banners or catalog rails.
class HomeController extends GetxController {
  /// The saved delivery address line, or null when none has been chosen.
  /// Null — not a placeholder string — is what "unset" means.
  final deliveryLabel = RxnString();
  final hasDeliveryZone = false.obs;

  ZoneRepository get _zones => Get.find<ZoneRepository>();
  SessionStore get _session => Get.find<SessionStore>();

  late final ApiClient _api = ApiClient();

  late final HomeRepository _homeRepository = HomeRepository(apiClient: _api);

  /// Zone the carts were last checked against — the out-of-zone prompt only
  /// runs when the zone actually changes.
  int? _cartsCheckedForZoneId;

  /// The address line for headers, or the localized "Set delivery location"
  /// prompt when nothing is set. Reads [deliveryLabel], so it is reactive
  /// inside an `Obx`.
  String get deliveryLabelText {
    final label = deliveryLabel.value?.trim() ?? '';
    return label.isEmpty ? l10n.homeSetDeliveryLocation : label;
  }

  /// Distinguishes unset location vs outside coverage vs empty zone catalog.
  HomeCatalogEmptyKind get catalogEmptyKind {
    if (hasDeliveryZone.value) return HomeCatalogEmptyKind.noStores;

    final unset = (deliveryLabel.value?.trim() ?? '').isEmpty;
    return unset
        ? HomeCatalogEmptyKind.noLocation
        : HomeCatalogEmptyKind.outsideZone;
  }

  @override
  void onInit() {
    super.onInit();

    refreshDeliveryLabel();

    // Fetch home promotional banners.
    unawaited(fetchHomeBanners());

    _cartsCheckedForZoneId = _zones.activeZone?.id;

    if (Get.isRegistered<InboxController>()) {
      Get.find<InboxController>().refreshCounts();
    }
  }

  /// The controller is permanent: on sign-out drop what it remembered about
  /// the previous account so the next one starts clean.
  void resetForSignOut() {
    _cartsCheckedForZoneId = null;
    refreshDeliveryLabel();
  }

  void refreshDeliveryLabel() {
    final saved = _session.deliveryLabel?.trim() ?? '';
    deliveryLabel.value = saved.isEmpty ? null : saved;
    hasDeliveryZone.value = _zones.activeZone != null;
  }

  /// Call after the user picks/changes a delivery address so every open
  /// screen refetches for the newly resolved zone.
  Future<void> onDeliveryLocationChanged() async {
    refreshDeliveryLabel();
    ScreenServices.maybe?.contextChanged();
    if (Get.isRegistered<SellersController>()) {
      await Get.find<SellersController>().loadShops();
    }
    _scheduleCartZoneCheck();
  }

  void openAddressPicker() => AddressPickerSheet.show();

  /// `/api/shops/{slug}` with the store's zone id (which [Seller] doesn't
  /// carry). Null when the store can't be fetched.
  Future<({Seller seller, int? zoneId})?> _fetchStoreWithZone(
      String slug) async {
    try {
      final response = await _api.get('/api/shops/$slug');
      final data = response['data'];
      if (data is! Map) return null;
      final json = Map<String, dynamic>.from(data);
      final zone = json['zone'];
      final zoneId = zone is Map ? (zone['id'] as num?)?.toInt() : null;
      return (seller: Seller.fromJson(json), zoneId: zoneId);
    } catch (_) {
      return null;
    }
  }

  /// Callers of [onDeliveryLocationChanged] usually close a sheet or pop a
  /// route right after it returns, so the prompt waits for that to settle
  /// instead of racing their navigation.
  void _scheduleCartZoneCheck() {
    final zoneId = _zones.activeZone?.id;
    if (zoneId == null || zoneId == _cartsCheckedForZoneId) return;
    _cartsCheckedForZoneId = zoneId;
    Future<void>(() async {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (Get.isBottomSheetOpen != true && Get.isDialogOpen != true) break;
      }
      if (_zones.activeZone?.id != zoneId) return;
      await _checkCartsAgainstZone();
    });
  }

  /// After a zone change, baskets from stores that don't serve the new zone
  /// can't be checked out. Ask before dropping them rather than keeping them
  /// silently.
  Future<void> _checkCartsAgainstZone() async {
    final zoneId = _zones.activeZone?.id;
    if (zoneId == null || !Get.isRegistered<CartController>()) return;
    final cart = Get.find<CartController>();
    final baskets =
        cart.carts.where((c) => c.kind != ShopKind.grocery).toList();
    if (baskets.isEmpty) return;

    final lookups = await Future.wait(
      baskets.map((b) async => (b, await _fetchStoreWithZone(b.rawId))),
    );
    final outside = [
      for (final (basket, store) in lookups)
        // Unknown store (lookup failed) is left alone — we can't tell.
        if (store != null && store.zoneId != null && store.zoneId != zoneId)
          basket,
    ];
    if (outside.isEmpty) return;

    final names = outside
        .map((b) => b.shopName.trim())
        .where((n) => n.isNotEmpty)
        // Arabic-script list separator for any RTL language (ar, ur); the
        // Latin comma otherwise.
        .join(RapidLanguages.isRtlCode(Get.locale?.languageCode) ? '، ' : ', ');
    final strings = l10n;
    final remove = await Get.dialog<bool>(
      AlertDialog(
        title: Text(strings.homeCartOutOfZoneTitle),
        content: Text(strings.homeCartOutOfZoneBody(
            names.isEmpty ? '${outside.length}' : names)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(strings.homeCartOutOfZoneKeep),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(strings.homeCartOutOfZoneRemove),
          ),
        ],
      ),
    );
    if (remove == true) {
      for (final basket in outside) {
        cart.clearShop(basket.shopId);
      }
    }
  }

  // Home promotional banners
  final RxList<HomeBanner> homeBanners = <HomeBanner>[].obs;

  final RxBool isBannersLoading = false.obs;

  final RxnString bannerError = RxnString();

  /// Fetch home promotional banners from API.
  Future<void> fetchHomeBanners() async {
    if (isBannersLoading.value) return;

    isBannersLoading.value = true;
    bannerError.value = null;

    try {
      final result = await _homeRepository.fetchHomeBanners();

      homeBanners.assignAll(result);

      debugPrint(
        'HOME BANNERS LOADED: ${homeBanners.length}',
      );
    } catch (error, stackTrace) {
      bannerError.value = error.toString();

      debugPrint('HOME BANNERS ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isBannersLoading.value = false;
    }
  }

  /// Refresh banners manually.
  Future<void> refreshHomeBanners() async {
    await fetchHomeBanners();
  }
}
