import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart'
    show ScreenItemsPage, SectionLogging, StoreListChip;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../home/widgets/module_back_bar.dart';
import '../data/screen_repository.dart';
import '../data/screen_services.dart';
import '../host/app_screen_navigator.dart';
import '../host/customer_screen_host.dart';
import '../host/customer_screen_strings.dart';
import '../host/screen_action_router.dart';
import '../widgets/screen_paged_list.dart';
import '../widgets/screen_states.dart';

/// A Screen Builder collection (spec P2.3, `collection` action): the
/// collection's name, cover and description over its stores or products
/// from `GET /api/collections/{slug}`, paged with infinite scroll. Store
/// collections offer the store chips (open now, offers, …).
class ScreenCollectionScreen extends StatefulWidget {
  const ScreenCollectionScreen({
    super.key,
    required this.slug,
    this.services,
    this.navigator = const AppScreenNavigator(),
  });

  factory ScreenCollectionScreen.fromRoute() =>
      ScreenCollectionScreen(slug: Get.parameters['slug'] ?? '');

  final String slug;
  final ScreenServices? services;
  final ScreenNavigator navigator;

  /// The store chips the collections endpoint accepts (`chip=`).
  static List<StoreListChip> storeChips(AppLocalizations l10n) => [
        StoreListChip(key: 'open_now', label: l10n.screenChipOpenNow),
        StoreListChip(key: 'offers', label: l10n.screenChipOffers),
        StoreListChip(key: 'free_delivery', label: l10n.screenChipFreeDelivery),
        StoreListChip(key: 'top_rated', label: l10n.screenChipTopRated),
        StoreListChip(key: 'under_30', label: l10n.screenChipUnder30),
        StoreListChip(key: 'new', label: l10n.screenChipNew),
      ];

  @override
  State<ScreenCollectionScreen> createState() => _ScreenCollectionScreenState();
}

class _ScreenCollectionScreenState extends State<ScreenCollectionScreen> {
  late final ScreenServices _services;
  late final CustomerScreenHost _host;

  ScreenCollectionInfo? _info;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    _services = widget.services ?? Get.find<ScreenServices>();
    // Taps inside a collection aren't on any published screen, so they are
    // not reported; the tap that opened it already was.
    _host = CustomerScreenHost(
      screenKey: 'collection.${widget.slug}',
      repository: _services.repository,
      dismissals: _services.dismissals,
      coupons: _services.coupons,
      navigator: widget.navigator,
      strings: customerScreenStrings(l10n),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _host.strings = customerScreenStrings(context.l10n);
  }

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  Future<ScreenItemsPage?> _load(int page, String? chip) async {
    try {
      final result = await _services.repository
          .loadCollection(widget.slug, page: page, chip: chip);
      if (mounted && page == 1) setState(() => _info = result.collection);
      return result.items;
    } on ScreenLoadException catch (error) {
      if (error.notFound && mounted) setState(() => _notFound = true);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = _info;
    final Widget body;
    if (_notFound || widget.slug.isEmpty) {
      body = ListView(
        children: [
          ScreenMessageCard(
            icon: PhosphorIconsRegular.signpost,
            title: l10n.screenNotFoundTitle,
            body: l10n.screenNotFoundBody,
          ),
        ],
      );
    } else {
      body = ScreenPagedList(
        host: _host,
        load: _load,
        logging: SectionLogging(
          screen: 'collection.${widget.slug}',
          version: 0,
          section: widget.slug,
        ),
        chips: info?.kind == 'stores'
            ? ScreenCollectionScreen.storeChips(l10n)
            : const [],
        leadingSlivers: [
          if (info != null) SliverToBoxAdapter(child: _header(info)),
        ],
      );
    }
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ModuleBackBar(title: info?.name ?? ''),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _header(ScreenCollectionInfo info) {
    final cover = info.coverUrl;
    final description = info.description;
    if (cover == null && description == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cover != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 2.4,
                child: Image(
                  image: _host.imageProvider(cover),
                  fit: BoxFit.cover,
                  semanticLabel: info.name,
                  errorBuilder: (_, __, ___) =>
                      ColoredBox(color: RapidColors.surface2),
                ),
              ),
            ),
          if (description != null) ...[
            if (cover != null) const SizedBox(height: 10),
            Text(
              description,
              style: RapidTextStyles.body
                  .copyWith(fontSize: 13.5, color: RapidColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}
