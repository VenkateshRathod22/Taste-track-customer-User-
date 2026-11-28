import 'models/product_detail.dart';

/// Why a group can't be submitted yet — shown under the group and used to
/// block the Add button.
enum OptionGroupIssue { needsPick, belowMin }

/// The option groups a product is bought with, and the customer's picks.
///
/// Shared by the dish sheet and the product page so both apply the same
/// rules `OrderPricingService::assertRequiredGroupsSatisfied` enforces
/// server-side: a required group needs a pick, `max_select` caps the picks,
/// `min_select` applies once anything in the group is picked. Optional
/// groups (add-ons) are never pre-picked — only a required single-choice
/// group starts on its first available option.
///
/// Pure Dart (no GetX) so the rules are unit-testable; controllers keep the
/// picks in an observable map and call these helpers.
class OptionSelection {
  OptionSelection(this.groups, [Map<int, Set<int>>? picks])
      : picks = {
          for (final entry in (picks ?? const <int, Set<int>>{}).entries)
            entry.key: {...entry.value},
        };

  final List<ProductOptionGroup> groups;

  /// Chosen option ids per group id.
  final Map<int, Set<int>> picks;

  /// The groups a product page / dish sheet shows: the API's option groups,
  /// plus plain variants that sit outside any group (older products: every
  /// "Size" variant becomes one required single-choice group, ids negative
  /// so they never clash with real group ids).
  static List<ProductOptionGroup> groupsFor(ProductDetail detail) {
    final grouped = <int>{
      for (final group in detail.optionGroups)
        for (final option in group.options) option.id,
    };
    final legacy = detail.variants
        .where((v) => v.optionGroupId == null && !grouped.contains(v.id))
        .toList(growable: false);

    final byName = <String, List<ProductVariant>>{};
    for (final v in legacy) {
      byName.putIfAbsent(v.name.trim(), () => []).add(v);
    }

    var syntheticId = -1;
    return [
      ...detail.optionGroups,
      for (final entry in byName.entries)
        ProductOptionGroup(
          id: syntheticId--,
          name: entry.key,
          isRequired: true,
          minSelect: 1,
          maxSelect: 1,
          options: [
            for (final v in entry.value)
              ProductOption(
                id: v.id,
                name: v.value,
                priceDelta: v.priceDelta,
                isAvailable: v.isAvailable,
                stockQty: v.stockQty,
              ),
          ],
        ),
    ];
  }

  /// Starting picks: a required single-choice group (a size) starts on its
  /// first available option; optional groups start empty.
  static Map<int, Set<int>> defaultsFor(List<ProductOptionGroup> groups) => {
        for (final group in groups)
          if (group.isRequired &&
              group.isSingleChoice &&
              group.availableOptions.isNotEmpty)
            group.id: {group.availableOptions.first.id},
      };

  Set<int> selectedIn(ProductOptionGroup group) =>
      picks[group.id] ?? const <int>{};

  /// Null when [group] is satisfied.
  OptionGroupIssue? issueFor(ProductOptionGroup group) {
    final count = selectedIn(group).length;
    if (group.isRequired && count == 0) return OptionGroupIssue.needsPick;
    if (count > 0 && count < group.effectiveMin) {
      return OptionGroupIssue.belowMin;
    }
    return null;
  }

  /// A required group with nothing left to pick (all switched off or sold
  /// out) makes the product unorderable.
  bool get hasUnfulfillableGroup =>
      groups.any((g) => g.isRequired && g.availableOptions.isEmpty);

  bool get isComplete =>
      !hasUnfulfillableGroup && groups.every((g) => issueFor(g) == null);

  /// Whether one more option can be ticked in a multi-choice [group].
  bool canPickMore(ProductOptionGroup group) {
    final max = group.maxSelect;
    return max == null || selectedIn(group).length < max;
  }

  /// The picks after tapping [option] in [group]; null when the tap changes
  /// nothing (sold out, a required radio's own choice, or the group full).
  Map<int, Set<int>>? toggle(ProductOptionGroup group, ProductOption option) {
    if (!option.isPurchasable) return null;
    final current = Set<int>.from(selectedIn(group));

    if (group.isSingleChoice) {
      if (current.contains(option.id)) {
        // A required radio group can't be emptied by tapping its choice.
        if (group.isRequired) return null;
        current.clear();
      } else {
        current
          ..clear()
          ..add(option.id);
      }
    } else if (current.contains(option.id)) {
      current.remove(option.id);
    } else {
      if (!canPickMore(group)) return null;
      current.add(option.id);
    }

    return {
      for (final entry in picks.entries)
        if (entry.key != group.id) entry.key: {...entry.value},
      group.id: current,
    };
  }

  /// Base price plus every picked option's delta.
  double unitPrice(double base) {
    var price = base;
    for (final group in groups) {
      final chosen = selectedIn(group);
      for (final option in group.options) {
        if (chosen.contains(option.id)) price += option.priceDelta;
      }
    }
    return price;
  }

  /// Picked option ids in display order — what the server reprices from.
  List<int> get selectedOptionIds => [
        for (final group in groups)
          for (final option in group.options)
            if (selectedIn(group).contains(option.id)) option.id,
      ];

  /// "Large · Extra cheese"; null when nothing is picked.
  String? get summary {
    final parts = <String>[
      for (final group in groups)
        for (final option in group.options)
          if (selectedIn(group).contains(option.id) &&
              option.name.trim().isNotEmpty)
            option.name.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Of the options with [ids], the tracked one with the least stock left;
  /// null when none of them tracks stock.
  ProductOption? limitAmong(Iterable<int> ids) {
    final wanted = ids.toSet();
    ProductOption? limit;
    for (final group in groups) {
      for (final option in group.options) {
        final left = option.stockQty;
        if (left == null || !wanted.contains(option.id)) continue;
        if (limit == null || left < limit.stockQty!) limit = option;
      }
    }
    return limit;
  }

  /// The picked option with the least tracked stock.
  ProductOption? get limitingOption => limitAmong(selectedOptionIds);
}
