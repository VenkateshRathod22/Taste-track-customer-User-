/// What `GET /api/bootstrap` returns: the market the customer is shopping in
/// (currency format, locales, timezone, phone rules), the resolved zone, the
/// modules that are live, and the branding. Fetched at startup and again
/// whenever the delivery address changes.
class AppBootstrap {
  const AppBootstrap({
    required this.market,
    this.zone,
    this.modules = const [],
    this.branding = const AppBranding(),
    this.languages = const [],
    this.links = const AppLinksConfig(),
    this.snapToShop = false,
  });

  final MarketInfo market;
  final Map<String, dynamic>? zone;

  /// Module slugs that are open for ordering (`grocery`, `food`, …).
  final List<String> modules;
  final AppBranding branding;

  /// Operator-enabled languages, when the backend sends them. Empty when the
  /// field is absent (older backend) — callers should then fall back to
  /// offering every language the app bundles.
  final List<BootstrapLanguage> languages;

  /// Share-link origin, URL scheme and the official grocery store's slug
  /// (docs/ENGAGEMENT.md §Links) — never hard-coded in a white-label build.
  final AppLinksConfig links;

  /// Snap to Shop is on and the server has an AI key for it
  /// (`features.snap_to_shop`). Off when absent: the camera entry points
  /// stay hidden rather than open a search that can only fail.
  final bool snapToShop;

  factory AppBootstrap.fromJson(Map<String, dynamic> json) {
    final rawModules = json['modules'];
    final rawLanguages = json['languages'];
    final features = json['features'];
    return AppBootstrap(
      market: MarketInfo.fromJson(
        Map<String, dynamic>.from(json['market'] as Map? ?? const {}),
      ),
      zone: json['zone'] is Map
          ? Map<String, dynamic>.from(json['zone'] as Map)
          : null,
      modules: rawModules is List
          ? rawModules.whereType<String>().toList(growable: false)
          : const [],
      branding: AppBranding.fromJson(
        Map<String, dynamic>.from(json['branding'] as Map? ?? const {}),
      ),
      languages: rawLanguages is List
          ? rawLanguages
              .whereType<Map>()
              .map((e) => BootstrapLanguage.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList(growable: false)
          : const [],
      links: AppLinksConfig.fromJson(
        Map<String, dynamic>.from(json['links'] as Map? ?? const {}),
      ),
      snapToShop: features is Map && features['snap_to_shop'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'market': market.toJson(),
        'zone': zone,
        'modules': modules,
        'branding': branding.toJson(),
        'languages': languages.map((e) => e.toJson()).toList(),
        'links': links.toJson(),
        'features': {'snap_to_shop': snapToShop},
      };

  bool isModuleOpen(String slug) => modules.isEmpty || modules.contains(slug);
}

/// One operator-enabled language, as `/api/bootstrap` describes it.
///
/// Distinct from [RapidLanguage] (`rapidmart_ui`), which is what the app
/// actually *bundles* translations for — this is only used to filter that
/// bundled list down to what the operator has turned on.
class BootstrapLanguage {
  const BootstrapLanguage({
    required this.code,
    required this.name,
    required this.native,
    this.dir = 'ltr',
    this.isDefault = false,
  });

  final String code;
  final String name;
  final String native;
  final String dir;
  final bool isDefault;

  bool get isRtl => dir == 'rtl';

  factory BootstrapLanguage.fromJson(Map<String, dynamic> json) {
    final code = json['code'] as String? ?? '';
    return BootstrapLanguage(
      code: code,
      name: json['name'] as String? ?? code,
      native: json['native'] as String? ?? code,
      dir: json['dir'] as String? ?? 'ltr',
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'native': native,
        'dir': dir,
        'is_default': isDefault,
      };
}

/// A country-level market with exactly one currency.
class MarketInfo {
  const MarketInfo({
    required this.id,
    required this.code,
    required this.name,
    required this.countryCode,
    required this.currencyCode,
    required this.currencySymbol,
    this.symbolSuffix = false,
    this.decimals = 2,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.defaultLocale = 'en',
    this.supportedLocales = const ['en'],
    this.timezone = 'UTC',
    this.phonePrefix,
    this.phoneDigits,
    this.distanceUnit = 'km',
    this.taxInclusive = true,
    this.codEnabled = true,
  });

  /// The market used before the first bootstrap response arrives — matches
  /// the backend's own fallback so the two never disagree.
  static const fallback = MarketInfo(
    id: 0,
    code: 'US',
    name: 'Default market',
    countryCode: 'US',
    currencyCode: 'USD',
    currencySymbol: r'$',
  );

  final int id;
  final String code;
  final String name;
  final String countryCode;
  final String currencyCode;
  final String currencySymbol;
  final bool symbolSuffix;
  final int decimals;
  final String thousandsSeparator;
  final String decimalSeparator;
  final String defaultLocale;
  final List<String> supportedLocales;
  final String timezone;
  final String? phonePrefix;
  final int? phoneDigits;
  final String distanceUnit;
  final bool taxInclusive;
  final bool codEnabled;

  factory MarketInfo.fromJson(Map<String, dynamic> json) {
    final currency =
        Map<String, dynamic>.from(json['currency'] as Map? ?? const {});
    final phone = Map<String, dynamic>.from(json['phone'] as Map? ?? const {});
    final locales = json['supported_locales'];
    return MarketInfo(
      id: json['id'] as int? ?? 0,
      code: json['code'] as String? ?? fallback.code,
      name: json['name'] as String? ?? fallback.name,
      countryCode: json['country_code'] as String? ?? fallback.countryCode,
      currencyCode: currency['code'] as String? ?? fallback.currencyCode,
      currencySymbol: currency['symbol'] as String? ?? fallback.currencySymbol,
      symbolSuffix: currency['position'] == 'suffix',
      decimals: currency['decimals'] as int? ?? 2,
      thousandsSeparator: currency['thousands_separator'] as String? ?? ',',
      decimalSeparator: currency['decimal_separator'] as String? ?? '.',
      defaultLocale: json['default_locale'] as String? ?? 'en',
      supportedLocales: locales is List
          ? locales.whereType<String>().toList(growable: false)
          : const ['en'],
      timezone: json['timezone'] as String? ?? 'UTC',
      phonePrefix: phone['prefix'] as String?,
      phoneDigits: phone['digits'] as int?,
      distanceUnit: json['distance_unit'] as String? ?? 'km',
      taxInclusive: json['tax_inclusive'] as bool? ?? true,
      codEnabled: json['cod_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'country_code': countryCode,
        'currency': {
          'code': currencyCode,
          'symbol': currencySymbol,
          'position': symbolSuffix ? 'suffix' : 'prefix',
          'decimals': decimals,
          'thousands_separator': thousandsSeparator,
          'decimal_separator': decimalSeparator,
        },
        'default_locale': defaultLocale,
        'supported_locales': supportedLocales,
        'timezone': timezone,
        'phone': {'prefix': phonePrefix, 'digits': phoneDigits},
        'distance_unit': distanceUnit,
        'tax_inclusive': taxInclusive,
        'cod_enabled': codEnabled,
      };
}

class AppBranding {
  const AppBranding({
    this.siteTitle = 'Taste Tracke',
    this.primaryColor = '#E8590C',
    this.theme = 'orange',
    this.supportEmail,
    this.supportPhone,
    this.supportWhatsapp,
    this.logoUrl,
    this.logoDarkUrl,
    this.logoMarkUrl,
    this.faviconUrl,
  });

  final String siteTitle;
  final String primaryColor;
  final String theme;

  /// Operator's support contacts from the admin site config. Either may be
  /// missing, in which case the matching help action is hidden.
  final String? supportEmail;
  final String? supportPhone;

  /// Optional WhatsApp support number (international format).
  final String? supportWhatsapp;

  /// Operator's uploaded logos (absolute URLs), null when none uploaded.
  /// [logoUrl] is for light backgrounds; [logoDarkUrl] is only set when a
  /// separate dark-background logo exists — use [logoFor] to pick one.
  final String? logoUrl;
  final String? logoDarkUrl;

  /// Square icon/mark.
  final String? logoMarkUrl;

  /// Web only; parsed so the cached payload stays complete.
  final String? faviconUrl;

  /// The logo to draw on a dark ([onDark]) or light background: the dark
  /// variant falls back to the regular logo when none was uploaded.
  String? logoFor({required bool onDark}) =>
      onDark ? (logoDarkUrl ?? logoUrl) : logoUrl;

  factory AppBranding.fromJson(Map<String, dynamic> json) => AppBranding(
        siteTitle: json['site_title'] as String? ?? 'Taste Tracke',
        primaryColor: json['primary_color'] as String? ?? '#E8590C',
        theme: json['theme'] as String? ?? 'orange',
        supportEmail: _blankToNull(json['support_email']),
        supportPhone: _blankToNull(json['support_phone']),
        supportWhatsapp: _blankToNull(json['support_whatsapp']),
        logoUrl: _stringOrNull(json['logo_url']),
        logoDarkUrl: _stringOrNull(json['logo_dark_url']),
        logoMarkUrl: _stringOrNull(json['logo_mark_url']),
        faviconUrl: _stringOrNull(json['favicon_url']),
      );

  static String? _blankToNull(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// Only a non-empty string counts — anything else (null, numbers, maps
  /// from a malformed payload) means "not uploaded".
  static String? _stringOrNull(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Map<String, dynamic> toJson() => {
        'site_title': siteTitle,
        'primary_color': primaryColor,
        'theme': theme,
        'support_email': supportEmail,
        'support_phone': supportPhone,
        'support_whatsapp': supportWhatsapp,
        'logo_url': logoUrl,
        'logo_dark_url': logoDarkUrl,
        'logo_mark_url': logoMarkUrl,
        'favicon_url': faviconUrl,
      };
}

/// `links` from `/api/bootstrap`: where share links point and which store is
/// the platform's own grocery (it opens the grocery module).
class AppLinksConfig {
  const AppLinksConfig({
    this.baseUrl,
    this.scheme = 'rapidmart',
    this.officialGrocerySlug,
  });

  /// Public origin of share links (`https://example.com`), null when the
  /// backend didn't send one.
  final String? baseUrl;
  final String scheme;
  final String? officialGrocerySlug;

  factory AppLinksConfig.fromJson(Map<String, dynamic> json) {
    String? clean(Object? v) {
      final text = v?.toString().trim() ?? '';
      return text.isEmpty ? null : text;
    }

    return AppLinksConfig(
      baseUrl: clean(json['base_url'])?.replaceAll(RegExp(r'/+$'), ''),
      scheme: clean(json['scheme']) ?? 'rapidmart',
      officialGrocerySlug: clean(json['official_grocery_slug']),
    );
  }

  Map<String, dynamic> toJson() => {
        'base_url': baseUrl,
        'scheme': scheme,
        'official_grocery_slug': officialGrocerySlug,
      };
}
