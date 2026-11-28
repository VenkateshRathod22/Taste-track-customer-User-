import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'favourites_repository.dart';

/// The signed-in customer's saved products and stores, shared by every heart
/// in the app (product pages and cards, storefront / restaurant headers,
/// Screen Builder cards). docs/ENGAGEMENT.md §Favourites.
///
/// Toggles are optimistic: the heart flips at once, the request runs, and a
/// failure rolls the heart back and reports through [onError]. Taps on an
/// item while its request is in flight are ignored. Loaded lazily (first
/// heart on screen, or [refresh] after sign-in) and cleared on sign-out.
class FavouritesController extends GetxService {
  FavouritesController({
    required FavouritesApi api,
    bool Function()? isSignedIn,
    this.onError,
  })  : _api = api,
        _isSignedIn = isSignedIn ?? (() => true);

  final FavouritesApi _api;
  final bool Function() _isSignedIn;

  /// Called with a failed toggle (after the rollback) — the app shows a
  /// snackbar. `added` is what the customer tried to do.
  void Function(Object error, {required bool added})? onError;

  final RxSet<int> productIds = <int>{}.obs;
  final RxSet<String> shopSlugs = <String>{}.obs;
  final RxBool loaded = false.obs;

  final Set<String> _pending = {};
  Future<void>? _loading;

  static FavouritesController? get maybe =>
      Get.isRegistered<FavouritesController>()
          ? Get.find<FavouritesController>()
          : null;

  bool get signedIn => _isSignedIn();

  bool isProduct(int id) => productIds.contains(id);

  bool isShop(String slug) => shopSlugs.contains(slug);

  /// Loads the saved ids once per session (no-op when signed out).
  Future<void> ensureLoaded() {
    if (loaded.value || !signedIn) return Future.value();
    return _loading ??= refresh().whenComplete(() => _loading = null);
  }

  Future<void> refresh() async {
    if (!signedIn) return;
    try {
      final ids = await _api.fetchIds();
      // Keep in-flight optimistic changes; the server catches up.
      productIds
        ..removeWhere((id) => !_pending.contains('product:$id'))
        ..addAll(ids.products.where((id) => !_pending.contains('product:$id')));
      shopSlugs
        ..removeWhere((s) => !_pending.contains('shop:$s'))
        ..addAll(ids.shops.where((s) => !_pending.contains('shop:$s')));
      loaded.value = true;
    } catch (error) {
      debugPrint('favourites load failed: $error');
    }
  }

  /// Flips a product's heart. Returns the new state (or the unchanged one
  /// when a request for it is already running).
  Future<bool> toggleProduct(int id) => _toggle(
      'product',
      '$id',
      productIds.contains(id),
      () => productIds.add(id),
      () => productIds.remove(id));

  Future<bool> toggleShop(String slug) => _toggle(
      'shop',
      slug,
      shopSlugs.contains(slug),
      () => shopSlugs.add(slug),
      () => shopSlugs.remove(slug));

  Future<bool> _toggle(String type, String id, bool wasOn, VoidCallback add,
      VoidCallback remove) async {
    final key = '$type:$id';
    if (_pending.contains(key)) return wasOn;
    _pending.add(key);
    final adding = !wasOn;
    adding ? add() : remove();
    try {
      if (adding) {
        await _api.add(type, id);
      } else {
        await _api.remove(type, id);
      }
      return adding;
    } catch (error) {
      // Roll back to what the server still has.
      adding ? remove() : add();
      onError?.call(error, added: adding);
      return wasOn;
    } finally {
      _pending.remove(key);
    }
  }

  /// Sign-out: forget everything (the next customer loads their own).
  void clear() {
    productIds.clear();
    shopSlugs.clear();
    _pending.clear();
    loaded.value = false;
    _loading = null;
  }
}
