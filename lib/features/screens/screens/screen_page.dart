import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show ScreenPayload, ScreenTheme, ScreenView, SectionRegistry, SectionTypes;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/catalog_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/widgets/load_error.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/home_catalog_empty_state.dart';
import '../../home/widgets/module_back_bar.dart';
import '../data/screen_deep_link.dart';
import '../data/screen_events_batcher.dart';
import '../data/screen_repository.dart';
import '../data/screen_services.dart';
import '../host/customer_screen_host.dart';
import '../host/customer_screen_strings.dart';
import '../host/screen_action_router.dart';
import '../host/app_screen_navigator.dart';
import '../widgets/home_screen_header.dart';
import '../widgets/screen_states.dart';
import '../widgets/screen_status_bar.dart';

/// Route arguments for a ScreenPage opened by key.
class ScreenPageArgs {
  const ScreenPageArgs({this.title, this.module});

  /// Title for the fallback app bar when the screen has no header_search
  /// (generated category defaults, landing pages).
  final String? title;

  /// The module a `category.*` screen was opened from.
  final String? module;
}

/// One Screen Builder screen (spec §10): `home`, `module.*`, `category.*`,
/// `page.*`.
///
/// Loading order: the last good payload cached for this
/// screen/market/zone/language renders instantly, else the bundled default
/// (`assets/screens/`), else a skeleton; the API then revalidates it with the
/// cached ETag (a 304 keeps the cache). Pull-to-refresh, a delivery-address /
/// zone change, a language change, sign-in changes and returning to the app
/// after a while all revalidate; an order placed or changing status
/// refetches screens with an active_order card.
///
/// Campaign skin (P2.4): while a skinned home / module screen is visible
/// the status bar follows the skinned header; it is restored on leaving.
///
/// [preview] (P2.9, `rapidmart://screen-preview`): the draft behind a
/// device-preview token — a "Preview — not live" banner, no disk cache,
/// no analytics.
class ScreenPage extends StatefulWidget {
  const ScreenPage({
    super.key,
    required this.screenKey,
    this.title,
    this.module,
    this.embedded = false,
    this.services,
    this.navigator = const AppScreenNavigator(),
    this.preview,
    this.previewRepository,
  });

  /// The preview route: its argument is a [ScreenPreviewLink].
  static Widget previewFromRoute() {
    final link = Get.arguments;
    if (link is! ScreenPreviewLink) return const _MissingPreview();
    return ScreenPage(screenKey: link.screen, preview: link);
  }

  /// Builds the page for a route whose `Get.arguments` may carry
  /// [ScreenPageArgs].
  factory ScreenPage.fromRoute(String screenKey) {
    final args = Get.arguments;
    return ScreenPage(
      screenKey: screenKey,
      title: args is ScreenPageArgs ? args.title : null,
      module: args is ScreenPageArgs ? args.module : null,
    );
  }

  final String screenKey;
  final String? title;
  final String? module;

  /// Inside the main shell (home tab): no back button.
  final bool embedded;

  /// Defaults to the app-wide [ScreenServices].
  final ScreenServices? services;
  final ScreenNavigator navigator;

  /// Set when the page shows a device-preview draft.
  final ScreenPreviewLink? preview;

  /// Overrides the preview repository built from [preview] (tests).
  final ScreenRepository? previewRepository;

  @override
  State<ScreenPage> createState() => _ScreenPageState();
}

class _ScreenPageState extends State<ScreenPage> with WidgetsBindingObserver {
  /// Home swaps in the header with the bell and Snap to Shop. One shared
  /// instance: ScreenView resets its sections when the registry changes.
  static final SectionRegistry _homeRegistry = SectionRegistry(
    builders: {
      SectionTypes.headerSearch: (context, section, host) =>
          HomeScreenHeader(section: section, host: host),
    },
  );

  static const _staleAfter = Duration(minutes: 2);

  late final ScreenRepository _repo;
  ScreenEventsBatcher? _events;
  late final CustomerScreenHost _host;
  final List<Worker> _workers = [];

  /// Campaign skin of the payload on screen (ScreenView.onThemeChanged).
  ScreenTheme? _theme;

  /// The skin's status-bar style is in force (to restore on leaving).
  bool _skinApplied = false;

  ScreenPayload? _payload;
  ScreenSource? _source;
  Object? _error;
  bool _loading = false;
  String? _shownFor;
  String? _language;
  DateTime? _fetchedAt;
  int _generation = 0;

  String get _key => widget.screenKey;

  bool get _isPreview => widget.preview != null;

  bool get _isHome => _key == 'home';
  bool get _isModule => _key.startsWith('module.');
  bool get _isCategory => _key.startsWith('category.');
  String get _categorySlug => _isCategory ? _key.substring(9) : '';

  @override
  void initState() {
    super.initState();
    final preview = widget.preview;
    final services = widget.services ??
        (preview == null ? Get.find<ScreenServices>() : ScreenServices.maybe);
    if (preview != null) {
      _repo = widget.previewRepository ??
          ScreenRepository.preview(
            token: preview.token,
            baseUrl: () => preview.apiBase,
            language: preview.language,
            sendAuth: preview.sendAuth,
          );
    } else {
      _repo = services!.repository;
      _events = services.events;
    }
    // Preview: no analytics, no persisted dismissals, no coupon memory.
    _host = CustomerScreenHost(
      screenKey: _key,
      repository: _repo,
      events: _events,
      dismissals: preview == null ? services?.dismissals : null,
      coupons: preview == null ? services?.coupons : null,
      navigator: widget.navigator,
      module: widget.module,
      strings: customerScreenStrings(l10n),
    );
    _host.sectionLookup = (uid) => _payload?.sectionById(uid);
    if (preview == null && services != null) {
      _workers
        ..add(ever(services.contextVersion, (_) => _reload()))
        ..add(ever(services.ordersVersion, (_) => _ordersChanged()));
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _host.strings = customerScreenStrings(context.l10n);
    final language = Localizations.localeOf(context).languageCode;
    if (_language == null) {
      _language = language;
      _load();
    } else if (_language != language) {
      _language = language;
      _reload();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final worker in _workers) {
      worker.dispose();
    }
    if (_skinApplied) {
      SystemChrome.setSystemUIOverlayStyle(_standardStyle);
    }
    _host.dispose();
    _events?.flush();
    super.dispose();
  }

  /// An order was placed or changed status. The ETag doesn't cover the
  /// customer's orders, so refetch without `If-None-Match` — on home (where
  /// the card appears) and on any screen already showing one.
  void _ordersChanged() {
    if (!mounted) return;
    final showsOrder =
        _payload?.sections.any((s) => s.type == SectionTypes.activeOrder) ??
            false;
    if (_isHome || showsOrder) _load(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final fetched = _fetchedAt;
    final contextMoved = _shownFor != _repo.context.cacheKey(_key);
    if (contextMoved ||
        fetched == null ||
        DateTime.now().difference(fetched) > _staleAfter) {
      contextMoved ? _reload() : _load();
    }
  }

  /// Context changed (zone, language, session): show what's cached for the
  /// new context, then revalidate.
  void _reload() {
    _shownFor = null;
    _load();
  }

  Future<void> _load({bool userRefresh = false, bool force = false}) async {
    final generation = ++_generation;
    final cacheKey = _repo.context.cacheKey(_key);

    if (_shownFor != cacheKey) {
      final strings = _bundledStrings(context.l10n);
      final snapshot = await _repo.cached(_key) ??
          await _repo.bundled(_key, strings: strings);
      if (!mounted || generation != _generation) return;
      _shownFor = cacheKey;
      if (snapshot != null) {
        _show(snapshot);
      } else {
        // Never keep showing another zone's / language's screen.
        setState(() {
          _payload = null;
          _source = null;
        });
      }
    }

    setState(() {
      _loading = true;
      if (!userRefresh) _error = null;
    });
    try {
      final snapshot = await _repo.refresh(_key, force: force);
      if (!mounted || generation != _generation) return;
      _fetchedAt = DateTime.now();
      setState(() {
        _error = null;
        _loading = false;
        // A 304 against what is already on screen changes nothing — keeping
        // the same payload object keeps ScreenView's loaded lazy sections.
        if (!(snapshot.notModified && _source == ScreenSource.cache)) {
          _show(snapshot, rebuild: false);
        }
      });
    } on ScreenLoadException catch (error) {
      if (!mounted || generation != _generation) return;
      if (error.notFound && ScreenRepository.bundledKeys.contains(_key)) {
        // Home, the module homes and Offers always exist in the app: with
        // nothing published, the bundled default is the screen.
        if (!_isPreview) unawaited(_repo.cache.remove(cacheKey));
        final fallback =
            await _repo.bundled(_key, strings: _bundledStrings(context.l10n));
        if (!mounted || generation != _generation) return;
        setState(() {
          _loading = false;
          _error = fallback == null ? error : null;
          if (fallback != null) _show(fallback, rebuild: false);
        });
        return;
      }
      setState(() {
        _loading = false;
        _error = error;
        if (error.notFound) {
          _payload = null;
          _source = null;
        }
      });
      if (error.notFound) {
        if (!_isPreview) unawaited(_repo.cache.remove(cacheKey));
      } else if (userRefresh && _payload != null) {
        RapidToast.error(context.l10n.screenRefreshFailed);
      }
    }
  }

  /// The localized copy the bundled defaults reference as `@@name`.
  static Map<String, String> _bundledStrings(AppLocalizations l10n) => {
        'homeModuleFood': l10n.homeModuleFood,
        'homeModuleFoodSubtitle': l10n.homeModuleFoodSubtitle,
        'homeModuleGrocery': l10n.homeModuleGrocery,
        'homeModuleGrocerySubtitle': l10n.homeModuleGrocerySubtitle,
        'homeModulePharmacy': l10n.homeModulePharmacy,
        'homeModulePharmacySubtitle': l10n.homeModulePharmacySubtitle,
        'homeModuleShops': l10n.homeModuleShops,
        'homeModuleShopsSubtitle': l10n.homeModuleShopsSubtitle,
        'homeModuleParcel': l10n.homeModuleParcel,
        'homeModuleParcelSubtitle': l10n.homeModuleParcelSubtitle,
        'homeWhatDoYouNeed': l10n.homeWhatDoYouNeed,
        'homeSearchEverything': l10n.homeSearchEverything,
        'foodSearchHint': l10n.foodSearchHint,
        'grocerySearchHint': l10n.grocerySearchHint,
        'pharmacySearchHint': l10n.pharmacySearchHint,
        'shopsSearchHint': l10n.shopsSearchHint,
        'navOffers': l10n.navOffers,
        'offersSearchHint': l10n.offersSearchHint,
      };

  void _show(ScreenSnapshot snapshot, {bool rebuild = true}) {
    void apply() {
      _payload = snapshot.payload;
      _source = snapshot.source;
    }

    CustomerScreenHost.rememberStoreStatuses(snapshot.payload.sections);
    rebuild ? setState(apply) : apply();
  }

  Future<void> _refresh() => _load(userRefresh: true);

  // ── build ───────────────────────────────────────────────────────────────

  String _fallbackTitle() {
    final title = widget.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    if (_isCategory) {
      final known = Get.isRegistered<CatalogRepository>()
          ? Get.find<CatalogRepository>().findBySlug(_categorySlug)
          : null;
      if (known != null) return known.label;
      final words = _categorySlug.split('-').where((w) => w.isNotEmpty);
      return words
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
    return '';
  }

  /// Home and module screens need a delivery zone, as before: without one
  /// they show the "set your location" / "outside coverage" states. A
  /// preview token carries its own zone.
  bool get _needsZone => !_isPreview && (_isHome || _isModule);

  // ── campaign skin: status bar ───────────────────────────────────────────

  /// The app's own status-bar style, kept from the last build (dispose
  /// can't look up the theme).
  SystemUiOverlayStyle _standardStyle =
      ScreenStatusBar.standard(Brightness.light);

  /// The skin's status-bar style while this page is what the customer sees
  /// (the current route, and the visible tab of the main shell), else null.
  SystemUiOverlayStyle? _skinStyle(BuildContext context) {
    if (!(_isHome || _isModule)) return null;
    final style = ScreenStatusBar.forTheme(_theme);
    if (style == null) return null;
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (!current || !Visibility.of(context)) return null;
    return style;
  }

  /// AnnotatedRegion applies the skin's style; nothing resets it when an
  /// unannotated page or tab takes over, so put the app style back then.
  void _syncStatusBar(SystemUiOverlayStyle? skin) {
    if (skin != null) {
      _skinApplied = true;
    } else if (_skinApplied) {
      _skinApplied = false;
      final standard = _standardStyle;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => SystemChrome.setSystemUIOverlayStyle(standard));
    }
  }

  void _themeChanged(ScreenTheme? theme) {
    if (!mounted || theme == _theme) return;
    setState(() => _theme = theme);
  }

  HomeCatalogEmptyKind? _zoneState() {
    if (!_needsZone || _repo.context.zoneId != null) return null;
    final label = Get.isRegistered<HomeController>()
        ? (Get.find<HomeController>().deliveryLabel.value?.trim() ?? '')
        : '';
    return label.isEmpty
        ? HomeCatalogEmptyKind.noLocation
        : HomeCatalogEmptyKind.outsideZone;
  }

  @override
  Widget build(BuildContext context) {
    final payload = _payload;
    final zoneState = _zoneState();

    Widget body;
    if (payload == null) {
      body = _bareState(context);
    } else {
      final shown = zoneState == null
          ? payload
          : ScreenPayload(
              screen: payload.screen,
              version: payload.version,
              theme: payload.theme,
              sections: [
                for (final s in payload.sections)
                  if (s.type == SectionTypes.headerSearch) s,
              ],
            );
      final hasHeader =
          shown.sections.any((s) => s.type == SectionTypes.headerSearch);
      final content = shown.sections
          .where((s) => s.type != SectionTypes.headerSearch)
          .toList();
      final trailing = <Widget>[];
      if (zoneState != null) {
        trailing.add(SliverToBoxAdapter(
          child: HomeCatalogEmptyState(
            kind: zoneState,
            onChangeLocation: _host.onAddressTap,
            locationLabel: _host.deliveryAddressLabel() ?? '',
          ),
        ));
      } else if (_source == ScreenSource.bundled && _loading) {
        trailing.add(const SliverToBoxAdapter(child: ScreenLoadingSkeleton()));
      } else if (_source == ScreenSource.bundled && _error != null) {
        trailing.add(SliverToBoxAdapter(
            child: LoadErrorInline(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                onRetry: () => _load(userRefresh: true))));
      } else if (content.isEmpty && !_loading) {
        trailing.add(SliverToBoxAdapter(child: _emptyState(context)));
      }

      body = ScreenView(
        payload: identical(shown, payload) ? payload : shown,
        host: _host,
        registry: _isHome ? _homeRegistry : null,
        onRefresh: _refresh,
        topSafeArea: true,
        bottomPadding: widget.embedded ? 16 : 32,
        leadingSlivers: [
          if (!hasHeader && !widget.embedded)
            SliverToBoxAdapter(child: _fallbackBar(context)),
        ],
        trailingSlivers: trailing,
        onThemeChanged: _themeChanged,
      );
    }

    if (_isPreview) body = _withPreviewBanner(context, body);

    _standardStyle = ScreenStatusBar.standard(Theme.of(context).brightness);
    final skin = _skinStyle(context);
    _syncStatusBar(skin);
    final page = Scaffold(backgroundColor: RapidColors.surface, body: body);
    return skin == null
        ? page
        : AnnotatedRegion<SystemUiOverlayStyle>(value: skin, child: page);
  }

  Widget _withPreviewBanner(BuildContext context, Widget body) {
    final l10n = context.l10n;
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            color: RapidColors.ink,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 2, 4, 2),
                child: Row(
                  children: [
                    PhosphorIcon(PhosphorIconsBold.eye,
                        size: 16, color: RapidColors.surface),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.screenPreviewBanner,
                        style: RapidTextStyles.captionBold
                            .copyWith(fontSize: 13, color: RapidColors.surface),
                      ),
                    ),
                    Text(
                      _key,
                      style: RapidTextStyles.caption.copyWith(
                          fontSize: 12,
                          color: RapidColors.surface.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: l10n.commonClose,
                      visualDensity: VisualDensity.compact,
                      icon: PhosphorIcon(PhosphorIconsBold.x,
                          size: 16, color: RapidColors.surface),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: body,
          ),
        ),
      ],
    );
  }

  Widget _fallbackBar(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ModuleBackBar(
          title: _fallbackTitle(),
          trailingIcon: PhosphorIconsRegular.magnifyingGlass,
          onTrailingTap: () => _host.onSearchTap(null),
        ),
      );

  /// No payload at all: skeleton while loading, else not-found / error.
  Widget _bareState(BuildContext context) {
    final error = _error;
    final Widget child;
    if (_isPreview && error is ScreenLoadException && error.previewInvalid) {
      child = ScreenMessageCard(
        icon: PhosphorIconsRegular.clockCountdown,
        title: context.l10n.screenPreviewInvalidTitle,
        body: context.l10n.screenPreviewInvalidBody,
      );
    } else if (error is ScreenLoadException && error.notFound) {
      child = _notFound(context);
    } else if (error != null && !_loading) {
      child = LoadErrorPage(onRetry: () => _load(userRefresh: true));
    } else {
      child = const ScreenLoadingSkeleton();
    }
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        color: RapidColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (!widget.embedded) _fallbackBar(context),
            child,
          ],
        ),
      ),
    );
  }

  Widget _notFound(BuildContext context) {
    final l10n = context.l10n;
    return ScreenMessageCard(
      icon: PhosphorIconsRegular.signpost,
      title: l10n.screenNotFoundTitle,
      body: l10n.screenNotFoundBody,
      actions: [
        RapidButton(
          label: l10n.commonSearch,
          expand: false,
          onPressed: () => _host.onSearchTap(null),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = context.l10n;
    if (_needsZone) {
      return HomeCatalogEmptyState(
        kind: HomeCatalogEmptyKind.noStores,
        onChangeLocation: _host.onAddressTap,
        locationLabel: _host.deliveryAddressLabel() ?? '',
      );
    }
    if (_key == ScreenRepository.offersKey) {
      return ScreenMessageCard(
        icon: PhosphorIconsRegular.sealPercent,
        title: l10n.offersEmptyTitle,
        body: l10n.offersEmptyBody,
      );
    }
    final actions = <Widget>[];
    if (_isCategory && widget.module == 'grocery') {
      actions.add(RapidButton(
        label: l10n.screenBrowseAisle,
        expand: false,
        onPressed: () =>
            AppNav.toGroceryAisle(_categorySlug, title: widget.title),
      ));
    } else if (_isCategory) {
      actions.add(RapidButton(
        label: l10n.screenSearchCategory,
        expand: false,
        onPressed: () => _host.onSearchTap(null),
      ));
    }
    return ScreenMessageCard(
      icon: PhosphorIconsRegular.storefront,
      title: l10n.screenEmptyTitle,
      body: l10n.screenEmptyBody,
      actions: actions,
    );
  }
}

/// The preview route opened without a link (should not happen).
class _MissingPreview extends StatelessWidget {
  const _MissingPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const ModuleBackBar(title: ''),
            ScreenMessageCard(
              icon: PhosphorIconsRegular.clockCountdown,
              title: l10n.screenPreviewInvalidTitle,
              body: l10n.screenPreviewInvalidBody,
            ),
          ],
        ),
      ),
    );
  }
}
