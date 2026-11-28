import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/money/money.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../home/widgets/module_back_bar.dart';
import '../../../core/widgets/load_error.dart';
import '../controllers/doctor_list_controller.dart';
import '../models/doctor_profile.dart';
import '../widgets/doctor_list_shimmer.dart';
import '../widgets/doctor_rating.dart';
import 'doctor_booking_sheet.dart';

const _pharmacyBlue = Color(0xFF2563EB);

class DoctorListScreen extends GetView<DoctorListController> {
  const DoctorListScreen({super.key, required this.controllerTag});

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
            // Consultations are chat-only today — the subtitle says so rather
            // than promising video.
            ModuleBackBar(
              title: l10n.doctorListTitle,
              subtitle: l10n.doctorListSubtitle,
              trailingIcon: PhosphorIconsRegular.clockCounterClockwise,
              onTrailingTap: () => AppNav.toNamed(AppRoutes.consultations),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.setSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.doctorSearchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  border:
                      const OutlineInputBorder(borderRadius: RapidRadius.brLg),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.doctors.isEmpty) {
                  return const DoctorListShimmer();
                }

                if (controller.loadError.value.isNotEmpty &&
                    controller.doctors.isEmpty) {
                  return LoadErrorPage(onRetry: controller.load);
                }

                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 24),
                    children: [
                      _buildHero(context),
                      const SizedBox(height: 16),
                      _buildSpecialtyChips(context),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(l10n.doctorAvailableNow,
                                style: RapidTextStyles.sectionTitle
                                    .copyWith(fontSize: 17)),
                          ),
                          _OnlineToggle(
                            label: l10n.doctorOnlineNow,
                            selected: controller.onlineNowOnly.value,
                            onTap: controller.onlineNowOnly.toggle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (controller.doctors.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Text(
                            controller.searchQuery.value.trim().isNotEmpty
                                ? l10n.doctorNoResults(
                                    controller.searchQuery.value.trim())
                                : controller.onlineNowOnly.value
                                    ? l10n.doctorEmptyOnline
                                    : l10n.doctorEmpty,
                            textAlign: TextAlign.center,
                            style: RapidTextStyles.body
                                .copyWith(color: RapidColors.inkMuted),
                          ),
                        )
                      else
                        for (final doctor in controller.doctors) ...[
                          _DoctorCard(doctor: doctor),
                          const SizedBox(height: 12),
                        ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                            color: RapidColors.surface2,
                            borderRadius: RapidRadius.brLg),
                        child: Row(
                          children: [
                            const PhosphorIcon(PhosphorIconsFill.sealCheck,
                                size: 20, color: _pharmacyBlue),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.doctorVerifiedNote,
                                style: RapidTextStyles.caption
                                    .copyWith(fontSize: 12.5, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_pharmacyBlue, Color(0xFF1D4ED8)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: RapidRadius.brXl,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: RapidRadius.brMd,
            ),
            child: const Center(
              child: PhosphorIcon(PhosphorIconsFill.chatCircleText,
                  size: 24, color: Colors.white),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.doctorHeroTitle,
                  style: RapidTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Obx(() {
                  final doctors = controller.doctors;
                  final online = doctors.where((d) => d.isOnline).length;
                  final fees = doctors
                      .map((d) => d.consultationFee)
                      .where((f) => f > 0)
                      .toList();
                  final cheapest = fees.isEmpty
                      ? null
                      : fees.reduce((a, b) => a < b ? a : b);
                  final parts = [
                    if (online > 0) l10n.doctorHeroOnline(online),
                    if (cheapest != null)
                      l10n.doctorHeroFrom(Money.format(cheapest)),
                  ];
                  return Text(
                    parts.isEmpty ? l10n.doctorHeroVerified : parts.join(' · '),
                    style: RapidTextStyles.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtyChips(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final specialty in DoctorListController.specialties) ...[
              _SpecialtyChip(
                label: DoctorListController.specialtyLabel(
                    context.l10n, specialty),
                isSelected: controller.selectedSpecialty.value == specialty,
                onTap: () => controller.selectSpecialty(specialty),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _OnlineToggle extends StatelessWidget {
  const _OnlineToggle(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? _pharmacyBlue.withValues(alpha: 0.1)
                : RapidColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: selected ? _pharmacyBlue : RapidColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: selected ? RapidColors.success : RapidColors.border,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: RapidTextStyles.captionBold.copyWith(
                  fontSize: 12.5,
                  color: selected ? _pharmacyBlue : RapidColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecialtyChip extends StatelessWidget {
  const _SpecialtyChip(
      {required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? _pharmacyBlue : RapidColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: isSelected ? _pharmacyBlue : RapidColors.border),
        ),
        child: Text(
          label,
          style: RapidTextStyles.bodyMedium.copyWith(
            fontSize: 13.5,
            color: isSelected ? Colors.white : RapidColors.ink,
          ),
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor});

  final DoctorProfile doctor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final qualification = doctor.qualification?.trim();
    final subtitle = [
      doctor.specialtyLabel,
      if (qualification != null && qualification.isNotEmpty) qualification,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: RapidRadius.brLg,
        border: Border.all(color: RapidColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _DoctorAvatar(url: doctor.avatarUrl),
                  if (doctor.isOnline)
                    PositionedDirectional(
                      end: -1,
                      bottom: -1,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: RapidColors.success,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: RapidColors.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.displayName,
                        style:
                            RapidTextStyles.bodyMedium.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: RapidTextStyles.caption.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (doctor.reviewCount > 0 || doctor.rating > 0) ...[
                          // Opens the doctor's reviews.
                          DoctorRating(doctor: doctor),
                          Text(' · ',
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12)),
                        ],
                        Text(l10n.doctorYearsExp(doctor.yearsExperience),
                            style:
                                RapidTextStyles.caption.copyWith(fontSize: 12)),
                        if (doctor.languagesLabel.isNotEmpty)
                          Flexible(
                            child: Text(
                              ' · ${doctor.languagesLabel}',
                              style: RapidTextStyles.caption
                                  .copyWith(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                    children: [
                      TextSpan(text: '${l10n.doctorNextPrefix} '),
                      TextSpan(
                        text: doctor.nextAvailableLabel,
                        style: RapidTextStyles.captionBold.copyWith(
                          fontSize: 12.5,
                          color: doctor.isOnline
                              ? RapidColors.success
                              : RapidColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text.rich(
                TextSpan(
                  style: RapidTextStyles.caption.copyWith(fontSize: 12.5),
                  children: [
                    TextSpan(text: '${l10n.doctorFeePrefix} '),
                    TextSpan(
                        text: doctor.feeLabel,
                        style: RapidTextStyles.priceLg.copyWith(fontSize: 15)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => DoctorBookingSheet.show(doctor),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: const BoxDecoration(
                      color: _pharmacyBlue, borderRadius: RapidRadius.brMd),
                  child: Text(
                    doctor.isOnline ? l10n.doctorConsult : l10n.doctorBook,
                    style: RapidTextStyles.bodyMedium
                        .copyWith(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoctorAvatar extends StatelessWidget {
  const _DoctorAvatar({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: PhosphorIcon(PhosphorIconsFill.userCircle,
          size: 30, color: RapidColors.inkMuted),
    );
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
          color: RapidColors.surface2, borderRadius: RapidRadius.brMd),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}
