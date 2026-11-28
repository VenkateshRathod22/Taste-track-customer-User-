import 'package:rapidmart_screens/rapidmart_screens.dart';

/// Arguments for the "See all" list screen (spec §6.4).
class ScreenSeeAllArgs {
  const ScreenSeeAllArgs({
    required this.screenKey,
    required this.sectionUid,
    this.title,
    this.version = 0,
    this.chips = const [],
  });

  final String screenKey;
  final String sectionUid;
  final String? title;

  /// Screen version, for the taps the list reports.
  final int version;

  /// store_list chip filters to offer above the list.
  final List<StoreListChip> chips;
}

/// The navigation surface the Screen Builder actions need. The app
/// implementation goes through AppNav; tests record calls.
abstract class ScreenNavigator {
  void toRestaurant(String slug);
  void toStorefront(String slug);
  void toGroceryProduct(String id);
  void toProduct(String id);
  void toDish(String id);
  void toCategory(String slug, {String? title, String? module});
  void toSeeAll(ScreenSeeAllArgs args);
  void toScreen(String key);
  void toSearch({String? query, String? category, bool official = false});
  void toModule(String module);
  void toPromotion(int id);
  void toApp(String destination);
  void openExternal(Uri url);

  /// Collection list (`/collection/:slug`, spec P2.3).
  void toCollection(String slug);

  /// Order tracking for order [id] (spec P2.5 active_order); with
  /// [rateStars], its rating opens on top with those stars picked.
  void toOrder(String id, {int? rateStars});
}

/// Maps a [ScreenAction] (spec §3) to a destination:
///
/// | type      | destination |
/// |-----------|-------------|
/// | store     | food → restaurant page; official grocery store → module.grocery; else storefront |
/// | product   | official / grocery → grocery product page; food → dish sheet; else product page |
/// | category  | category ScreenPage `category.{slug}` |
/// | section   | See-all list (§6.4) for that section on the same screen |
/// | screen    | ScreenPage(ref) |
/// | search    | search screen with `ref` query and `params.category` |
/// | module    | module ScreenPage; parcel → parcel booking flow |
/// | promotion | promotion screen |
/// | app       | existing app routes (prescriptions, wallet, orders, …) |
/// | url       | external browser (https only) |
/// | collection | collection list (`/collection/:slug`) |
/// | campaign  | the landing ScreenPage the server resolved into `params.screen`; nothing without one |
/// | order     | order tracking |
/// | none / unknown | nothing |
class ScreenActionRouter {
  ScreenActionRouter({
    required this.navigator,
    required this.screenKey,
    this.officialGrocerySlug,
  });

  final ScreenNavigator navigator;

  /// The screen the actions come from (`section` actions open its See-all).
  final String screenKey;

  /// The platform's own grocery store (bootstrap `links.official_grocery_slug`
  /// — never hard-coded, white-label builds have their own). Its store
  /// actions open the grocery module. A store action can also say so itself
  /// with `params.official = true`.
  final String? officialGrocerySlug;

  static const appDestinations = {
    'prescriptions_upload',
    'my_prescriptions',
    'doctors',
    'lab_tests',
    'parcel',
    'wallet',
    'orders',
    'help',
    'referral',
    'notifications',
    'coupons',
    'favourites',
  };

  static const modules = {'food', 'grocery', 'pharmacy', 'shops', 'parcel'};

  /// Routes [action]. [section] supplies context for `section` (title,
  /// chips) and `category` (the tile's name) actions. Returns false when the
  /// action led nowhere.
  ///
  /// [lookup] finds another section on the same screen by uid, so a banner
  /// pointing at a rail's See-all still gets the rail's title and chips.
  bool route(
    ScreenAction action, {
    ResolvedSection? section,
    ResolvedSection? Function(String uid)? lookup,
  }) {
    final ref = action.ref.trim();
    final params = action.params;
    switch (action.type) {
      case ScreenActionType.store:
        if (ref.isEmpty) return false;
        final module =
            params['module'] as String? ?? _storeModule(section, ref);
        if (module == 'food') {
          navigator.toRestaurant(ref);
        } else if (params['official'] == true ||
            (officialGrocerySlug != null && ref == officialGrocerySlug)) {
          navigator.toModule('grocery');
        } else {
          navigator.toStorefront(ref);
        }
        return true;

      case ScreenActionType.product:
        if (int.tryParse(ref) == null) return false;
        final module = params['module'] as String?;
        // Only the official store has the grocery product page (and its
        // basket); other grocers use the regular product page.
        if (params['official'] == true) {
          navigator.toGroceryProduct(ref);
        } else if (module == 'food') {
          navigator.toDish(ref);
        } else {
          navigator.toProduct(ref);
        }
        return true;

      case ScreenActionType.category:
        if (ref.isEmpty) return false;
        navigator.toCategory(
          ref,
          title: _categoryName(section, ref),
          module: params['module'] as String?,
        );
        return true;

      case ScreenActionType.section:
        if (ref.isEmpty) return false;
        final target = section?.id == ref ? section : lookup?.call(ref);
        navigator.toSeeAll(ScreenSeeAllArgs(
          screenKey: screenKey,
          sectionUid: ref,
          title: target == null ? null : sectionTitle(target),
          version: target?.logging.version ?? section?.logging.version ?? 0,
          chips: target?.dataAs<StoreListData>()?.chips ?? const [],
        ));
        return true;

      case ScreenActionType.screen:
        if (ref.isEmpty) return false;
        navigator.toScreen(ref);
        return true;

      case ScreenActionType.search:
        final category = params['category'];
        navigator.toSearch(
          query: ref.isEmpty ? null : ref,
          category: category is String && category.isNotEmpty ? category : null,
        );
        return true;

      case ScreenActionType.module:
        if (!modules.contains(ref)) return false;
        navigator.toModule(ref);
        return true;

      case ScreenActionType.promotion:
        final id = int.tryParse(ref);
        if (id == null) return false;
        navigator.toPromotion(id);
        return true;

      case ScreenActionType.app:
        if (!appDestinations.contains(ref)) return false;
        navigator.toApp(ref);
        return true;

      case ScreenActionType.url:
        final uri = Uri.tryParse(ref);
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          return false;
        }
        navigator.openExternal(uri);
        return true;

      case ScreenActionType.collection:
        if (!_slug.hasMatch(ref)) return false;
        navigator.toCollection(ref);
        return true;

      case ScreenActionType.campaign:
        // The resolver puts the campaign's landing screen key in
        // params.screen (P2.4); a campaign without one goes nowhere.
        final landing = params['screen'];
        if (landing is! String || !_screenKey.hasMatch(landing.trim())) {
          return false;
        }
        navigator.toScreen(landing.trim());
        return true;

      case ScreenActionType.order:
        if (int.tryParse(ref) == null) return false;
        final rate = params['rate'];
        navigator.toOrder(ref,
            rateStars: rate is int && rate >= 1 && rate <= 5 ? rate : null);
        return true;

      case ScreenActionType.none:
      case ScreenActionType.unknown:
        return false;
    }
  }

  static final _slug = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');
  static final _screenKey =
      RegExp(r'^[a-z][a-z0-9_-]*(\.[A-Za-z0-9][A-Za-z0-9_-]*)?$');

  /// The section's own title, for the See-all app bar.
  static String? sectionTitle(ResolvedSection section) {
    final data = section.data;
    return switch (data) {
      StoreRailData(:final title) => title,
      StoreListData(:final title) => title,
      ProductRailData(:final title) => title,
      CategoryGridData(:final title) => title,
      OrderAgainData(:final title) => title,
      _ => null,
    };
  }

  static String? _categoryName(ResolvedSection? section, String slug) {
    final items = section?.dataAs<CategoryGridData>()?.items;
    if (items == null) return null;
    for (final item in items) {
      if (item.slug == slug && item.name.isNotEmpty) return item.name;
    }
    return null;
  }

  /// Store cards always carry `params.module`; this covers hand-written
  /// actions by finding the card in the section.
  static String? _storeModule(ResolvedSection? section, String slug) {
    final data = section?.data;
    final stores = switch (data) {
      StoreRailData(:final items) => items,
      StoreListData(:final items) => items,
      OrderAgainData(:final stores) => stores,
      _ => const <StoreCardData>[],
    };
    for (final store in stores) {
      if (store.slug == slug && store.module.isNotEmpty) return store.module;
    }
    return null;
  }
}
