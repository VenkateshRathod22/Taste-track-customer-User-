import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/catalog/option_selection.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../controllers/product_detail_controller.dart';

/// The product's option groups (Size, Pack, add-ons…) as selectable chips,
/// with the same rules as the dish sheet: a single-choice group behaves
/// like radio buttons, a multi-choice group toggles up to its maximum, and
/// optional groups start empty (nothing is charged unless picked).
class ProductVariantGroups extends StatelessWidget {
  const ProductVariantGroups({super.key, required this.controller});

  final ProductDetailController controller;

  String _rule(AppLocalizations l10n, ProductOptionGroup group) {
    final max = group.maxSelect;
    final min = group.effectiveMin;
    if (group.isSingleChoice) {
      return group.isRequired ? l10n.dishRuleChooseOne : l10n.dishRuleUpToOne;
    }
    if (max != null && min > 0 && min == max) return l10n.dishRuleChooseN(max);
    if (max != null && min > 0) return l10n.dishRuleChooseRange(min, max);
    if (max != null) return l10n.dishRuleUpToN(max);
    if (min > 1) return l10n.dishRuleAtLeastN(min);
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Obx(() {
      final groups = controller.groups;
      if (groups.isEmpty) return const SizedBox.shrink();
      // Touch the picks so chips rebuild on tap.
      controller.selections.length;
      final validate = controller.showValidation.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final group in groups) ...[
            Builder(builder: (context) {
              final issue = controller.issueFor(group);
              final highlight = validate && issue != null;
              final rule = _rule(l10n, group);
              final selected = controller.selectedIn(group);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.name.isEmpty ? l10n.productOptions : group.name,
                          style: RapidTextStyles.sectionTitle
                              .copyWith(fontSize: 15),
                        ),
                      ),
                      Text(
                        group.isRequired
                            ? l10n.commonRequired
                            : l10n.commonOptional,
                        style: RapidTextStyles.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: highlight
                              ? RapidColors.danger
                              : RapidColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  if (rule.isNotEmpty || highlight) ...[
                    const SizedBox(height: 2),
                    Text(
                      highlight
                          ? (issue == OptionGroupIssue.needsPick
                              ? l10n.dishPickRequired(group.name)
                              : l10n.dishPickAtLeast(
                                  group.effectiveMin, group.name))
                          : rule,
                      style: RapidTextStyles.caption.copyWith(
                        fontSize: 12,
                        color: highlight
                            ? RapidColors.danger
                            : RapidColors.inkMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in group.options)
                        ProductVariantChip(
                          label: option.isOutOfStock
                              ? l10n.optStockChipOut(option.name)
                              : option.name,
                          priceDelta:
                              option.isOutOfStock ? 0 : option.priceDelta,
                          selected: selected.contains(option.id),
                          // Sold out (tracked at 0), switched off, or the
                          // group is full.
                          enabled: option.isPurchasable &&
                              (selected.contains(option.id) ||
                                  group.isSingleChoice ||
                                  controller.canPickMore(group)),
                          onTap: () => controller.toggleOption(group, option),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }),
          ],
        ],
      );
    });
  }
}

class ProductVariantChip extends StatelessWidget {
  const ProductVariantChip({
    super.key,
    required this.label,
    required this.priceDelta,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final double priceDelta;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = !enabled
        ? RapidColors.inkMuted
        : selected
            ? RapidColors.onAccent
            : RapidColors.ink;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? RapidColors.accent : RapidColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? RapidColors.accent : RapidColors.border,
            ),
          ),
          child: Text(
            priceDelta > 0
                ? context.l10n
                    .productVariantPriceDelta(label, Money.format(priceDelta))
                : label,
            style: RapidTextStyles.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
              decoration: enabled ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }
}
