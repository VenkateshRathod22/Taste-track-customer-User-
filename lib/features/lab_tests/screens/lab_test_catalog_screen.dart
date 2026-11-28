import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/lab_test_controller.dart';
import '../models/lab_test.dart';
import '../models/lab_test_package.dart';
import '../widgets/lab_test_catalog_shimmer.dart';
import '../../../core/money/money.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class LabTestCatalogScreen extends GetView<LabTestController> {
  const LabTestCatalogScreen({super.key, required this.controllerTag});

  /// Per-page controller tag (see the route's binding in app_pages.dart).
  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ModuleBackBar(
              title: l10n.labCatalogTitle,
              subtitle: l10n.labCatalogSubtitle,
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.tests.isEmpty) {
                  return const LabTestCatalogShimmer();
                }

                if (controller.loadError.value.isNotEmpty &&
                    controller.tests.isEmpty &&
                    controller.packages.isEmpty) {
                  return LoadErrorPage(onRetry: controller.load);
                }

                final packages = controller.filteredPackages;
                final tests = controller.filteredTests;
                final query = controller.searchQuery.value.trim();
                final catalogEmpty =
                    controller.tests.isEmpty && controller.packages.isEmpty;

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 100),
                    children: [
                      _SearchField(onChanged: controller.setSearch),
                      const SizedBox(height: 14),
                      if (query.isEmpty) ...[
                        _buildHomeCollectionBanner(context),
                        const SizedBox(height: 22),
                      ],
                      if (catalogEmpty)
                        _EmptyNote(text: l10n.labEmptyCatalog)
                      else if (packages.isEmpty && tests.isEmpty)
                        _EmptyNote(text: l10n.labNoResults(query))
                      else ...[
                        if (packages.isNotEmpty) ...[
                          Text(l10n.labPopularPackages,
                              style: RapidTextStyles.sectionTitle
                                  .copyWith(fontSize: 17)),
                          const SizedBox(height: 12),
                          _buildPackages(packages),
                          const SizedBox(height: 24),
                        ],
                        if (tests.isNotEmpty) ...[
                          Text(l10n.labIndividualTests,
                              style: RapidTextStyles.sectionTitle
                                  .copyWith(fontSize: 17)),
                          const SizedBox(height: 12),
                          for (final test in tests) ...[
                            _TestRow(controller: controller, test: test),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ],
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        if (!controller.hasSelection) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
            child: RapidButton(
              label: l10n.labChooseSlotCount(controller.selectionCount),
              onPressed: () => AppNav.toLabTestSlot(controllerTag),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHomeCollectionBanner(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: RapidColors.successSoft, borderRadius: RapidRadius.brLg),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: RapidColors.success, borderRadius: RapidRadius.brMd),
            child: const Center(
                child: PhosphorIcon(PhosphorIconsFill.houseLine,
                    size: 20, color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.labHomeCollectionTitle,
                    style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(l10n.labHomeCollectionBody,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackages(List<LabTestPackage> packages) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: packages.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) =>
            _PackageCard(controller: controller, package: packages[index]),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
      decoration: BoxDecoration(
          color: RapidColors.surface2, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          PhosphorIcon(PhosphorIconsRegular.magnifyingGlass,
              size: 18, color: RapidColors.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _text,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                widget.onChanged(value);
                setState(() {});
              },
              style: RapidTextStyles.body.copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: context.l10n.labSearchHint,
                hintStyle: RapidTextStyles.body
                    .copyWith(fontSize: 14, color: RapidColors.inkMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          if (_text.text.isNotEmpty)
            IconButton(
              onPressed: _clear,
              tooltip: context.l10n.commonClear,
              icon: PhosphorIcon(PhosphorIconsRegular.x,
                  size: 16, color: RapidColors.inkMuted),
            ),
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: RapidTextStyles.body.copyWith(color: RapidColors.inkMuted),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.controller, required this.package});

  final LabTestController controller;
  final LabTestPackage package;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.selectedPackageIds.contains(package.id);

      return Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: RapidRadius.brLg,
          border: Border.all(
              color: isSelected ? _pharmacyBlue : RapidColors.border,
              width: isSelected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (package.badgeLabel != null)
              Text(
                package.badgeLabel!,
                style: RapidTextStyles.captionBold.copyWith(
                    fontSize: 10.5, color: _pharmacyBlue, letterSpacing: 0.3),
              ),
            const SizedBox(height: 4),
            Text(
              package.name,
              style: RapidTextStyles.bodyMedium.copyWith(fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: package.tests.isEmpty
                    ? null
                    : () => _showPackageTests(context, package),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (package.testCount > 0)
                      Text(
                        _packageSummary(context, package),
                        style: RapidTextStyles.captionBold
                            .copyWith(fontSize: 11.5, color: _pharmacyBlue),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Expanded(
                      child: Text(
                        package.description ?? '',
                        style: RapidTextStyles.caption
                            .copyWith(fontSize: 11.5, height: 1.3),
                        maxLines: package.testCount > 0 ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _MiniChip(
                    icon: PhosphorIconsRegular.drop,
                    label: package.fastingLabel),
                if (package.reportTurnaround != null)
                  _MiniChip(
                      icon: PhosphorIconsRegular.clock,
                      label:
                          context.l10n.labReportIn(package.reportTurnaround!)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(Money.format(package.price),
                    style: RapidTextStyles.priceLg.copyWith(fontSize: 16)),
                if (package.compareAtPrice != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    Money.format(package.compareAtPrice!),
                    style: RapidTextStyles.caption.copyWith(
                        decoration: TextDecoration.lineThrough, fontSize: 12),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    final problem = controller.togglePackage(package.id);
                    if (problem != null) {
                      RapidToast.warning(problem);
                    }
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? _pharmacyBlue : RapidColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _pharmacyBlue),
                    ),
                    child: Text(
                      isSelected
                          ? context.l10n.labAdded
                          : context.l10n.commonAdd,
                      style: RapidTextStyles.captionBold.copyWith(
                        fontSize: 12,
                        color: isSelected ? Colors.white : _pharmacyBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// "6 tests · Save $12.00".
String _packageSummary(BuildContext context, LabTestPackage package) {
  final l10n = context.l10n;
  final count = l10n.labPackageTestCount(package.testCount);
  final savings = package.savings;
  return savings != null && savings >= 0.005
      ? '$count · ${l10n.labPackageSave(Money.format(savings))}'
      : count;
}

/// The package's tests, from a tap on its card.
void _showPackageTests(BuildContext context, LabTestPackage package) {
  final l10n = context.l10n;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(package.name, style: RapidTextStyles.sectionTitle),
            const SizedBox(height: 4),
            Text(_packageSummary(sheetContext, package),
                style: RapidTextStyles.caption),
            if (package.testsTotal != null &&
                package.testsTotal! > package.price)
              Text(
                l10n.labPackageSeparately(Money.format(package.testsTotal!)),
                style: RapidTextStyles.caption.copyWith(fontSize: 12),
              ),
            const SizedBox(height: 8),
            for (final test in package.tests)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const PhosphorIcon(PhosphorIconsRegular.flask,
                    size: 18, color: _pharmacyBlue),
                title: Text(test.name, style: RapidTextStyles.body),
              ),
          ],
        ),
      ),
    ),
  );
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: RapidColors.surface2,
          borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 11, color: RapidColors.inkMuted),
          const SizedBox(width: 3),
          Text(label, style: RapidTextStyles.micro.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}

class _TestRow extends StatelessWidget {
  const _TestRow({required this.controller, required this.test});

  final LabTestController controller;
  final LabTest test;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.selectedTestIds.contains(test.id);
      // Already in a selected package: can't be added on its own too.
      final inPackage = controller.packageCovering(test.id);

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: RapidRadius.brLg,
          border: Border.all(
              color: isSelected ? _pharmacyBlue : RapidColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(test.name,
                      style: RapidTextStyles.bodyMedium.copyWith(fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(
                    inPackage != null
                        ? context.l10n.labIncludedIn(inPackage.name)
                        : '${test.parametersLabel} · ${test.fastingLabel}',
                    style: RapidTextStyles.caption.copyWith(
                        fontSize: 12,
                        color: inPackage != null ? _pharmacyBlue : null),
                  ),
                ],
              ),
            ),
            Text(Money.format(test.price),
                style: RapidTextStyles.priceLg.copyWith(fontSize: 15)),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: inPackage != null
                  ? null
                  : () => controller.toggleTest(test.id),
              child: Opacity(
                opacity: inPackage != null ? 0.4 : 1,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isSelected ? _pharmacyBlue : RapidColors.surface,
                    borderRadius: RapidRadius.brSm,
                    border: Border.all(color: _pharmacyBlue),
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      isSelected
                          ? PhosphorIconsBold.check
                          : PhosphorIconsBold.plus,
                      size: 15,
                      color: isSelected ? Colors.white : _pharmacyBlue,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
