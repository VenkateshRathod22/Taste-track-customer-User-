import 'package:flutter/material.dart' hide SearchController;
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../controllers/search_controller.dart';

class SnapRefineSheet extends StatefulWidget {
  const SnapRefineSheet(
      {super.key, required this.controller, required this.onClose});

  final SearchController controller;
  final VoidCallback onClose;

  @override
  State<SnapRefineSheet> createState() => _SnapRefineSheetState();
}

class _SnapRefineSheetState extends State<SnapRefineSheet> {
  late final SearchController _search = widget.controller;
  late final double _ceiling = _highestPrice;
  late double _maxPrice =
      (_search.snapMaxPrice.value ?? _ceiling).clamp(0, _ceiling).toDouble();

  double get _highestPrice {
    final prices = _search.apiProducts.map((p) => p.priceValue ?? 0);
    final top = prices.isEmpty ? 0.0 : prices.reduce((a, b) => a > b ? a : b);
    return top <= 0 ? 1 : top.ceilToDouble();
  }

  int get _matching =>
      _search.apiProducts.where((p) => (p.priceValue ?? 0) <= _maxPrice).length;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Stack(
      children: [
        GestureDetector(
          onTap: widget.onClose,
          // Scrim: black in both themes (ink turns light in dark mode).
          child: Container(color: Colors.black.withValues(alpha: 0.45)),
        ),
        Align(
          alignment: AlignmentDirectional.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 24),
            decoration: BoxDecoration(
              color: RapidColors.surface,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(RapidRadius.xl),
                topEnd: Radius.circular(RapidRadius.xl),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: RapidColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l.snapRefineTitle,
                      style: RapidTextStyles.heading
                          .copyWith(fontSize: 18, color: RapidColors.ink)),
                  const SizedBox(height: 4),
                  Text(
                    l.snapRefineSubtitle,
                    style: RapidTextStyles.caption
                        .copyWith(color: RapidColors.inkMuted),
                  ),
                  if (_search.detectedAttributes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      l.snapWhatWeSaw,
                      style: RapidTextStyles.micro.copyWith(
                          letterSpacing: 0.5, color: RapidColors.inkMuted),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final attr in _search.detectedAttributes)
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: RapidColors.surface2,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: RapidColors.border),
                            ),
                            child: Text(
                              attr.label.isEmpty
                                  ? attr.value
                                  : l.snapAttributeLine(attr.label, attr.value),
                              style: RapidTextStyles.captionBold.copyWith(
                                  color: RapidColors.ink, fontSize: 13),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l.snapMaxPrice,
                        style: RapidTextStyles.micro.copyWith(
                            letterSpacing: 0.5, color: RapidColors.inkMuted),
                      ),
                      Text(
                        Money.format(_maxPrice, decimals: 0),
                        style: RapidTextStyles.price
                            .copyWith(fontSize: 14, color: RapidColors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: _maxPrice,
                    min: 0,
                    max: _ceiling,
                    activeColor: RapidColors.primary,
                    onChanged: (v) => setState(() => _maxPrice = v),
                  ),
                  const SizedBox(height: 8),
                  RapidButton(
                    label: l.snapShowMatches(_matching),
                    onPressed: () {
                      _search.snapMaxPrice.value =
                          _maxPrice >= _ceiling ? null : _maxPrice;
                      widget.onClose();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
