import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_screens/rapidmart_screens.dart' show SectionLogging;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../home/widgets/module_back_bar.dart';
import '../data/screen_services.dart';
import '../host/app_screen_navigator.dart';
import '../host/customer_screen_host.dart';
import '../host/customer_screen_strings.dart';
import '../host/screen_action_router.dart';
import '../widgets/screen_paged_list.dart';

/// "See all" for a data-backed section (spec §6.4): the full matched list
/// of stores, products or categories, paged with infinite scroll. store
/// lists offer their chips (open now, offers, …) as multi-select filters.
class ScreenSeeAllScreen extends StatefulWidget {
  const ScreenSeeAllScreen({
    super.key,
    required this.args,
    this.services,
    this.navigator = const AppScreenNavigator(),
  });

  factory ScreenSeeAllScreen.fromRoute() {
    final args = Get.arguments;
    return ScreenSeeAllScreen(
      args: args is ScreenSeeAllArgs
          ? args
          : ScreenSeeAllArgs(
              screenKey: Get.parameters['screen'] ?? 'home',
              sectionUid: Get.parameters['section'] ?? '',
            ),
    );
  }

  final ScreenSeeAllArgs args;
  final ScreenServices? services;
  final ScreenNavigator navigator;

  @override
  State<ScreenSeeAllScreen> createState() => _ScreenSeeAllScreenState();
}

class _ScreenSeeAllScreenState extends State<ScreenSeeAllScreen> {
  late final ScreenServices _services;
  late final CustomerScreenHost _host;
  String? _title;

  ScreenSeeAllArgs get _args => widget.args;

  @override
  void initState() {
    super.initState();
    _services = widget.services ?? Get.find<ScreenServices>();
    _host = CustomerScreenHost(
      screenKey: _args.screenKey,
      repository: _services.repository,
      events: _services.events,
      dismissals: _services.dismissals,
      coupons: _services.coupons,
      navigator: widget.navigator,
      strings: customerScreenStrings(l10n),
    );
    _title = _args.title;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ModuleBackBar(title: _title ?? ''),
            Expanded(
              child: ScreenPagedList(
                host: _host,
                chips: _args.chips,
                // Taps on the list are reported against the section they
                // came from.
                logging: SectionLogging(
                  screen: _args.screenKey,
                  version: _args.version,
                  section: _args.sectionUid,
                ),
                load: (page, chip) => _services.repository.loadItems(
                  _args.screenKey,
                  _args.sectionUid,
                  page: page,
                  chip: chip,
                ),
                onPage: (page) {
                  if (_title == null && page.title != null) {
                    setState(() => _title = page.title);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
