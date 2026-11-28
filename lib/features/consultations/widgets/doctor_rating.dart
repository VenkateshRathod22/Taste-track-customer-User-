import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../engagement/data/review_models.dart';
import '../../engagement/screens/reviews_screen.dart';
import '../models/doctor_profile.dart';

/// Opens the doctor's reviews (`GET /api/doctors/{id}/reviews`) in the shared
/// ReviewsScreen (docs/ENGAGEMENT.md §Reviews).
void openDoctorReviews(DoctorProfile doctor) => AppNav.toNamed(
      ReviewsScreen.route,
      arguments: ReviewSubject.doctor(doctor.id, title: doctor.displayName),
    );

/// ★ 4.8 (12) on a doctor card, or ★ 4.8 · 12 reviews › with [expanded] on
/// the booking sheet. Tapping it opens the doctor's reviews once there are
/// any.
class DoctorRating extends StatelessWidget {
  const DoctorRating({
    super.key,
    required this.doctor,
    this.expanded = false,
    this.fontSize = 12,
  });

  final DoctorProfile doctor;

  /// Spells out the count ("12 reviews") and adds a chevron.
  final bool expanded;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rating = NumberFormat('0.0', locale).format(doctor.rating);
    final count = doctor.reviewCount;
    final tappable = count > 0;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(PhosphorIconsFill.star,
            size: fontSize + 1, color: RapidColors.warning),
        const SizedBox(width: 3),
        Text(rating,
            style: RapidTextStyles.captionBold.copyWith(fontSize: fontSize)),
        if (expanded) ...[
          Text(' · ',
              style: RapidTextStyles.caption.copyWith(fontSize: fontSize)),
          Text(l10n.engReviewCount(count),
              style: RapidTextStyles.caption.copyWith(
                fontSize: fontSize,
                color: tappable ? RapidColors.ink : null,
                decoration: tappable ? TextDecoration.underline : null,
              )),
          if (tappable)
            PhosphorIcon(PhosphorIconsRegular.caretRight,
                size: fontSize, color: RapidColors.inkMuted),
        ] else if (count > 0)
          Text(' (${NumberFormat.decimalPattern(locale).format(count)})',
              style: RapidTextStyles.caption.copyWith(fontSize: fontSize)),
      ],
    );

    if (!tappable) return row;
    return Semantics(
      button: true,
      label: l10n.engReviewsSeeAll(count),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openDoctorReviews(doctor),
        child: expanded
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: row,
              )
            : row,
      ),
    );
  }
}
