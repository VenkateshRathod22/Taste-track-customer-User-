import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/catalog/models/product_detail.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/widgets/load_error.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../controllers/dish_customize_controller.dart';
import '../widgets/dish_customize_shimmer.dart';
import '../widgets/food_colors.dart';
import '../widgets/food_primary_cta.dart';

/// Dish customize — one section per option group (radio for single-choice,
/// checkboxes otherwise), notes, qty, add CTA.
///
/// Presented as a modal bottom sheet via [DishCustomizeSheet], or as a full
/// route for deep links (`asSheet: false`).
class DishCustomizeScreen extends StatelessWidget {
  const DishCustomizeScreen({
    super.key,
    required this.controller,
    this.asSheet = false,
  });

  final DishCustomizeController controller;
  final bool asSheet;

  static const _heroHeight = 230.0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.product.value == null) {
        return Scaffold(
          backgroundColor: FoodColors.surface,
          body: Stack(
            children: [
              const Positioned.fill(child: DishCustomizeShimmer()),
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: DishCustomizeCloseButton(
                  onTap: AppNav.back,
                  useSafeArea: !asSheet,
                ),
              ),
            ],
          ),
        );
      }

      final detail = controller.product.value;
      if (detail == null) {
        return Scaffold(
          backgroundColor: FoodColors.surface,
          appBar: AppBar(
            backgroundColor: FoodColors.surface,
            leading: const IconButton(
              icon: PhosphorIcon(PhosphorIconsRegular.x),
              onPressed: AppNav.back,
            ),
          ),
          body: controller.loadFailed.value
              ? LoadErrorPage(onRetry: controller.loadProduct)
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      controller.error.value.isNotEmpty
                          ? controller.error.value
                          : context.l10n.dishNotFound,
                      textAlign: TextAlign.center,
                      style:
                          RapidTextStyles.body.copyWith(color: FoodColors.ink),
                    ),
                  ),
                ),
        );
      }

      final groups = controller.groups;

      return Scaffold(
        backgroundColor: FoodColors.surface,
        resizeToAvoidBottomInset: !asSheet,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHero(detail)),
            SliverToBoxAdapter(child: _buildInfo(detail)),
            for (final group in groups)
              SliverToBoxAdapter(
                  child: _GroupSection(
                controller: controller,
                group: group,
              )),
            SliverToBoxAdapter(child: _buildNotesField(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
        bottomNavigationBar: _buildAddBar(context),
      );
    });
  }

  Widget _buildHero(ProductDetail detail) {
    final imageUrl = detail.imageUrls.isNotEmpty
        ? detail.imageUrls.first
        : detail.summary.imageUrl;

    final placeholder = Center(
      child: PhosphorIcon(
        PhosphorIconsRegular.image,
        size: 60,
        color: FoodColors.muted,
      ),
    );

    return SizedBox(
      height: _heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: FoodColors.field,
            child: imageUrl != null
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => placeholder,
                  )
                : placeholder,
          ),
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: DishCustomizeCloseButton(
              onTap: AppNav.back,
              useSafeArea: !asSheet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(ProductDetail detail) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.summary.title,
            style: RapidTextStyles.displayLg.copyWith(
              fontSize: 22,
              color: FoodColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail.summary.price,
            style: RapidTextStyles.priceLg.copyWith(color: FoodColors.ink),
          ),
          if (detail.description != null && detail.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              detail.description!,
              style: RapidTextStyles.body.copyWith(
                color: FoodColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
      child: TextField(
        onChanged: controller.setNotes,
        maxLines: 1,
        maxLength: 255,
        textAlignVertical: TextAlignVertical.center,
        style:
            RapidTextStyles.body.copyWith(fontSize: 14, color: FoodColors.ink),
        decoration: InputDecoration(
          counterText: '',
          hintText: context.l10n.dishNoteHint,
          hintStyle: RapidTextStyles.body.copyWith(
            color: FoodColors.muted,
            fontSize: 13.5,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            child: PhosphorIcon(
              PhosphorIconsRegular.notePencil,
              size: 18,
              color: FoodColors.muted,
            ),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 36, minHeight: 36),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          filled: true,
          fillColor: FoodColors.field,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildAddBar(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FoodColors.surface,
        border: Border(top: BorderSide(color: FoodColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Obx(() {
            final notice = controller.stockNotice.value;
            final noticeText = notice == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      notice,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.caption
                          .copyWith(color: FoodColors.danger),
                    ),
                  );
            if (controller.cartQty > 0) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (noticeText != null) noticeText,
                  _CartQtyBar(
                    qty: controller.cartQty,
                    onIncrement: controller.incrementCartQty,
                    onDecrement: controller.decrementCartQty,
                  ),
                ],
              );
            }
            final blocked = controller.hasUnfulfillableGroup;
            // Kept tappable while choices are missing so the tap can point
            // at the group that still needs a pick.
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!blocked && noticeText != null) noticeText,
                if (blocked)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.l10n.dishUnavailableNow,
                      textAlign: TextAlign.center,
                      style: RapidTextStyles.caption
                          .copyWith(color: FoodColors.danger),
                    ),
                  ),
                Row(
                  children: [
                    if (!blocked) ...[
                      // Quantity of the new line (stock / cart limits apply).
                      SizedBox(
                        width: 132,
                        child: _CartQtyBar(
                          qty: controller.qty.value,
                          onIncrement: controller.incrementQty,
                          onDecrement: controller.decrementQty,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FoodPrimaryCta(
                        label: context.l10n.dishAddItem,
                        amount: Money.format(controller.totalPrice),
                        enabled: !blocked,
                        onPressed: blocked ? null : controller.addToOrder,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// One option group: header with its rule, then the options.
class _GroupSection extends StatelessWidget {
  const _GroupSection({required this.controller, required this.group});

  final DishCustomizeController controller;
  final ProductOptionGroup group;

  String _rule(AppLocalizations l10n) {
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
      // Touch the reactive map so the section rebuilds on every pick.
      controller.selections.length;
      final selected = controller.selectedIn(group);
      final issue = controller.issueFor(group);
      final highlight = controller.showValidation.value && issue != null;
      final rule = _rule(l10n);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    group.name,
                    style: RapidTextStyles.sectionTitle.copyWith(
                      fontSize: 16,
                      color: FoodColors.ink,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: highlight
                        ? FoodColors.danger.withValues(alpha: 0.12)
                        : FoodColors.field,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    group.isRequired
                        ? l10n.commonRequired
                        : l10n.commonOptional,
                    style: RapidTextStyles.micro.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: highlight ? FoodColors.danger : FoodColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (rule.isNotEmpty || highlight)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Text(
                highlight
                    ? (issue == DishGroupIssue.needsPick
                        ? l10n.dishPickRequired(group.name)
                        : l10n.dishPickAtLeast(group.effectiveMin, group.name))
                    : rule,
                style: RapidTextStyles.caption.copyWith(
                  fontSize: 12.5,
                  color: highlight ? FoodColors.danger : FoodColors.muted,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: group.options.map((option) {
                final isSelected = selected.contains(option.id);
                final enabled = option.isPurchasable &&
                    (isSelected ||
                        group.isSingleChoice ||
                        controller.canPickMore(group));
                final left = option.stockQty;
                final price = option.priceDelta > 0
                    ? '+${Money.format(option.priceDelta)}'
                    : null;
                final lowStock = left != null && left > 0 && left <= 5
                    ? l10n.optStockLeft(left)
                    : null;
                return _OptionRow(
                  label: option.name,
                  priceLabel: option.isOutOfStock
                      ? l10n.optStockOutOfStock
                      : !option.isAvailable
                          ? l10n.dishOptionUnavailable
                          : (price == null
                              ? lowStock
                              : lowStock == null
                                  ? price
                                  : '$price · $lowStock'),
                  selected: isSelected,
                  radio: group.isSingleChoice,
                  enabled: enabled,
                  onTap: () => controller.toggleOption(group, option),
                );
              }).toList(),
            ),
          ),
        ],
      );
    });
  }
}

class _CartQtyBar extends StatelessWidget {
  const _CartQtyBar({
    required this.qty,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int qty;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: FoodColors.field,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _StepperButton(icon: PhosphorIconsBold.minus, onTap: onDecrement),
          Expanded(
            child: Center(
              child: Text(
                '$qty',
                style: RapidTextStyles.bodyMedium.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: FoodColors.ink,
                ),
              ),
            ),
          ),
          _StepperButton(icon: PhosphorIconsBold.plus, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: FoodColors.surface,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: PhosphorIcon(icon, size: 16, color: FoodColors.ink),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.priceLabel,
    required this.selected,
    required this.radio,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String? priceLabel;
  final bool selected;
  final bool radio;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: radio ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: radio ? null : BorderRadius.circular(6),
                  color: selected ? FoodColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? FoodColors.primary : FoodColors.border,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Center(
                        child: radio
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: RapidColors.onPrimary,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : PhosphorIcon(
                                PhosphorIconsBold.check,
                                size: 13,
                                color: RapidColors.onPrimary,
                              ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: RapidTextStyles.body.copyWith(
                    fontSize: 14.5,
                    color: FoodColors.ink,
                  ),
                ),
              ),
              if (priceLabel != null)
                Text(
                  priceLabel!,
                  style: RapidTextStyles.caption.copyWith(
                    fontSize: 13.5,
                    color: FoodColors.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
