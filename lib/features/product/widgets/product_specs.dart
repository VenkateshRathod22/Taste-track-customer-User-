import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/i18n/l10n.dart';

/// Icons a category's specs may use (ProductSpecs::ICONS on the server).
const Map<String, IconData> kSpecIcons = {
  'ruler': PhosphorIconsRegular.ruler,
  'cpu': PhosphorIconsRegular.cpu,
  'memory': PhosphorIconsRegular.memory,
  'hard-drives': PhosphorIconsRegular.hardDrives,
  'battery-full': PhosphorIconsRegular.batteryFull,
  'monitor': PhosphorIconsRegular.monitor,
  'device-mobile': PhosphorIconsRegular.deviceMobile,
  'camera': PhosphorIconsRegular.camera,
  'wifi-high': PhosphorIconsRegular.wifiHigh,
  'bluetooth': PhosphorIconsRegular.bluetooth,
  'lightning': PhosphorIconsRegular.lightning,
  'scales': PhosphorIconsRegular.scales,
  'drop': PhosphorIconsRegular.drop,
  'thermometer': PhosphorIconsRegular.thermometer,
  'palette': PhosphorIconsRegular.palette,
  't-shirt': PhosphorIconsRegular.tShirt,
  'package': PhosphorIconsRegular.package,
  'leaf': PhosphorIconsRegular.leaf,
  'flame': PhosphorIconsRegular.flame,
  'clock': PhosphorIconsRegular.clock,
  'shield-check': PhosphorIconsRegular.shieldCheck,
  'globe': PhosphorIconsRegular.globe,
  'cube': PhosphorIconsRegular.cube,
  'tag': PhosphorIconsRegular.tag,
};

/// Key specs (UI_UX_IMPROVEMENTS §4.5): the highlighted specs as icon
/// tiles in a row that scrolls sideways.
class ProductKeySpecs extends StatelessWidget {
  const ProductKeySpecs({super.key, required this.specs});

  final List<ProductSpec> specs;

  @override
  Widget build(BuildContext context) {
    // Icon + paddings stay put; the two text lines grow with the text size.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 52 + 40 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: specs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final spec = specs[i];
          return Semantics(
            label: '${spec.name}: ${spec.display}',
            excludeSemantics: true,
            child: Container(
              width: 104,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                borderRadius: RapidRadius.brMd,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PhosphorIcon(
                    kSpecIcons[spec.icon] ?? PhosphorIconsRegular.info,
                    size: 22,
                    color: RapidColors.ink,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    spec.display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    spec.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RapidTextStyles.caption,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Every spec as a name / value table; long lists fold after [folded].
class ProductSpecTable extends StatefulWidget {
  const ProductSpecTable({super.key, required this.specs, this.folded = 6});

  final List<ProductSpec> specs;
  final int folded;

  @override
  State<ProductSpecTable> createState() => _ProductSpecTableState();
}

class _ProductSpecTableState extends State<ProductSpecTable> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final specs = widget.specs;
    final shown = _open || specs.length <= widget.folded
        ? specs
        : specs.take(widget.folded);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, spec) in shown.indexed)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: i.isEven ? RapidColors.surface2 : RapidColors.surface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(spec.name,
                      style: RapidTextStyles.caption
                          .copyWith(color: RapidColors.inkMuted)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Text(spec.display, style: RapidTextStyles.body),
                ),
              ],
            ),
          ),
        if (specs.length > widget.folded)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() => _open = !_open),
              child: Text(_open
                  ? l10n.productSpecsShowLess
                  : l10n.productSpecsShowAll(specs.length)),
            ),
          ),
      ],
    );
  }
}
