import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../controllers/search_controller.dart' as search;

/// Top-of-results card for a photo search: the shopper's own photo plus
/// the attributes the model read from it.
class SnapDetectedCard extends StatelessWidget {
  const SnapDetectedCard(
      {super.key, required this.controller, required this.onRefine});

  final search.SearchController controller;
  final VoidCallback onRefine;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Obx(() {
      final attributes = controller.detectedAttributes.toList();
      final bytes = controller.visualResult.value?.imageBytes;
      final fallback = controller.usedFallback.value;

      return Container(
        margin: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 0),
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          color: RapidColors.surface,
          borderRadius: RapidRadius.brLg,
          border: Border.all(color: RapidColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (fallback)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 10),
                child: Text(
                  l.snapLowConfidence,
                  style: RapidTextStyles.caption
                      .copyWith(color: RapidColors.inkMuted),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: RapidColors.surface2,
                    borderRadius: RapidRadius.brMd,
                  ),
                  child: bytes != null
                      ? Semantics(
                          image: true,
                          label: l.snapYourPhoto,
                          child: Image.memory(
                            bytes,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            errorBuilder: (_, __, ___) =>
                                const _ThumbPlaceholder(),
                          ),
                        )
                      : const _ThumbPlaceholder(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RapidBadge(
                            label: l.snapDetected,
                            icon: const PhosphorIcon(PhosphorIconsFill.sparkle,
                                size: 13),
                            variant: RapidBadgeVariant.ai,
                          ),
                          const Spacer(),
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onRefine,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PhosphorIcon(
                                    PhosphorIconsRegular.slidersHorizontal,
                                    size: 15,
                                    color: RapidColors.accentStrong,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l.snapRefine,
                                    style: RapidTextStyles.captionBold.copyWith(
                                      color: RapidColors.accentStrong,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (attributes.isEmpty)
                        Text(
                          l.snapNoDetails,
                          style: RapidTextStyles.caption
                              .copyWith(color: RapidColors.inkMuted),
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final a in attributes)
                              Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: RapidColors.accentSoft,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: RapidColors.border),
                                ),
                                child: Text(
                                  a.value,
                                  style: RapidTextStyles.micro.copyWith(
                                    color: RapidColors.ink,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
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

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PhosphorIcon(
        PhosphorIconsRegular.image,
        size: 24,
        color: RapidColors.inkMuted,
      ),
    );
  }
}
