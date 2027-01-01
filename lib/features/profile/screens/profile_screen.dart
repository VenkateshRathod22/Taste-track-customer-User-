import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:rapidmart_customer/features/sellers/controllers/seller_credit_controller.dart';
import 'package:rapidmart_customer/features/sellers/data/seller_credit_repository.dart';
import 'package:rapidmart_customer/features/sellers/screens/credit_wallets_screen.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import '../../parcel/screens/parcel_history_screen.dart';
import '../../support/screens/support_tickets_screen.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/logout_action.dart';
import '../../account/screens/account_deletion_screen.dart';
import '../../../core/models/auth_user.dart';
import '../../../core/i18n/l10n.dart';
import '../../account/widgets/guest_sign_in_card.dart';
import '../../notifications/data/inbox_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/money/money.dart';
import '../../engagement/screens/favourites_screen.dart';
import '../../engagement/screens/my_coupons_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  AuthUser? get _user => Get.find<AuthRepository>().user;

  /// First letters of the first two name parts, e.g. "Alex Park" -> "AP".
  String get _initials {
    final name = _user?.name.trim() ?? '';
    if (name.isEmpty) return '?';
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String _contactLine(AppLocalizations l10n) {
    final parts = [
      if (_user?.email != null && _user!.email!.isNotEmpty) _user!.email!,
      if (_user?.phone != null && _user!.phone!.isNotEmpty) _user!.phone!,
    ];
    return parts.isEmpty ? l10n.profileAddContact : parts.join(' · ');
  }

  static final _sectionLabel = RapidTextStyles.micro.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.72,
  );

  @override
  Widget build(BuildContext context) {
    // Guest mode: sign-in card plus what works without an account.
    return GetBuilder<AuthRepository>(
      builder: (auth) =>
          auth.isLoggedIn ? _buildSignedIn(context) : _buildGuest(context),
    );
  }

  Widget _buildGuest(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const GuestSignInCard(
              margin: EdgeInsets.fromLTRB(16, 16, 16, 18),
            ),
            _buildSectionLabel(l10n.settingsSectionSupport),
            _ProfileList(
              children: [
                _ProfileRow(
                  icon: PhosphorIconsRegular.translate,
                  label: l10n.settingsLanguage,
                  onTap: () => AppNav.toNamed(AppRoutes.profileLanguage),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.question,
                  label: l10n.helpTitle,
                  onTap: () => AppNav.toNamed(AppRoutes.profileHelp),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignedIn(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: RapidColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            GetBuilder<AuthRepository>(builder: (_) => _buildHeader(l10n)),
            // Account deletion waiting out its grace period: offer to keep it.
            GetBuilder<AuthRepository>(builder: (auth) {
              final scheduled = auth.user?.deletionScheduledFor;
              if (scheduled == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Material(
                  color: RapidColors.dangerSoft,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => AppNav.toNamed(AppRoutes.accountDeletion),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          PhosphorIcon(PhosphorIconsRegular.clock,
                              color: RapidColors.danger),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.accountDeletePendingBody(
                                  formatDeletionDate(scheduled)),
                              style: RapidTextStyles.body,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(l10n.accountDeleteCancelButton,
                              style: RapidTextStyles.captionBold
                                  .copyWith(color: RapidColors.danger)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            _buildWalletCard(l10n),
            _buildSectionLabel(l10n.profileShopping),
            _ProfileList(
              children: [
                _ProfileRow(
                  icon: PhosphorIconsRegular.package,
                  label: l10n.profileMyOrders,
                  onTap: () => AppNav.toNamed(AppRoutes.profileOrders),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.heart,
                  label: l10n.engFavourites,
                  onTap: () => AppNav.toNamed(FavouritesScreen.route),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.ticket,
                  label: l10n.engCouponsTitle,
                  onTap: () => AppNav.toNamed(MyCouponsScreen.route),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.prescription,
                  label: l10n.rxListTitle,
                  onTap: AppNav.toPrescriptions,
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.stethoscope,
                  label: l10n.consultListTitle,
                  onTap: () => AppNav.toNamed(AppRoutes.consultations),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.flask,
                  label: l10n.labBookingsTitle,
                  onTap: () => AppNav.toNamed(AppRoutes.labBookings),
                ),
                // History stays reachable even where the parcel module is
                // switched off — past parcels still matter.
                _ProfileRow(
                  icon: PhosphorIconsRegular.moped,
                  label: l10n.parcelHistoryTitle,
                  onTap: () => Get.to(() => const ParcelHistoryScreen()),
                ),

                // //! add option Credit request screen
                // _ProfileRow(
                //   icon: PhosphorIconsRegular.creditCard,
                //   label: l10n.creditRequestsTitle,
                //   onTap: () => AppNav.toNamed(
                //     AppRoutes.profileCreditRequests,
                //   ),
                // ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.wallet,
                  label: l10n.creditWalletsTitle,
                  onTap: () => Get.to(
                    () => const CreditWalletsScreen(),
                    binding: BindingsBuilder(() {
                      if (!Get.isRegistered<SellerCreditRepository>()) {
                        Get.put<SellerCreditRepository>(
                          SellerCreditRepository(),
                          permanent: true,
                        );
                      }

                      if (!Get.isRegistered<SellerCreditController>()) {
                        Get.put<SellerCreditController>(
                          SellerCreditController(
                            repository: Get.find<SellerCreditRepository>(),
                          ),
                          permanent: true,
                        );
                      }
                    }),
                  ),
                ),

                Obx(() {
                  final unread =
                      Get.find<InboxController>().unreadMessages.value;
                  return _ProfileRow(
                    icon: PhosphorIconsRegular.chatCircle,
                    label: l10n.profileMessages,
                    hint: unread > 0
                        ? context.l10n.profileMessagesNew(unread)
                        : null,
                    onTap: () => AppNav.toMessages(),
                  );
                }),
              ],
            ),
            _buildSectionLabel(l10n.profileAccount),
            _ProfileList(
              children: [
                _ProfileRow(
                  icon: PhosphorIconsRegular.identificationCard,
                  label: "KYC",
                  onTap: () => AppNav.toNamed(AppRoutes.profileKyc),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.mapPin,
                  label: l10n.profileAddresses,
                  onTap: () => AppNav.toNamed(AppRoutes.profileAddresses),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.wallet,
                  label: l10n.paymentWallet,
                  onTap: () => AppNav.toNamed(AppRoutes.wallet),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.gift,
                  label: context.l10n.profileInviteFriends,
                  onTap: () => AppNav.toNamed(AppRoutes.walletReferral),
                ),
              ],
            ),
            _buildSectionLabel(l10n.settingsSectionSupport),
            _ProfileList(
              children: [
                _ProfileRow(
                  icon: PhosphorIconsRegular.question,
                  label: l10n.helpTitle,
                  onTap: () => AppNav.toNamed(AppRoutes.profileHelp),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.lifebuoy,
                  label: l10n.supportTicketsTitle,
                  onTap: () => Get.to(() => const SupportTicketsScreen()),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.gear,
                  label: l10n.settingsTitle,
                  onTap: () => AppNav.toNamed(AppRoutes.profileSettings),
                ),
                _ProfileRow(
                  icon: PhosphorIconsRegular.signOut,
                  label: l10n.settingsLogOut,
                  danger: true,
                  showChevron: false,
                  onTap: () => confirmAndLogout(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: RapidColors.accentSoft,
              shape: BoxShape.circle,
              image: _user?.avatar?.isNotEmpty == true
                  ? DecorationImage(
                      image: NetworkImage(_user!.avatar!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: _user?.avatar?.isNotEmpty == true
                ? null
                : Text(
                    _initials,
                    style: RapidTextStyles.heading.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: RapidColors.primary,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _user?.name.isNotEmpty == true
                      ? _user!.name
                      : l10n.profileYourAccount,
                  style: RapidTextStyles.display.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 2),
                Text(
                  _contactLine(l10n),
                  style: RapidTextStyles.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: AppNav.toEditProfile,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: RapidColors.surface2,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: PhosphorIcon(PhosphorIconsRegular.pencilSimple,
                    size: 18, color: RapidColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Always a dark card with light text — `RapidColors.ink` flips to a light
  /// colour in dark mode, which would put white text on near-white.
  static const _walletCardColor = Color(0xFF0E1B15);

  Widget _buildWalletCard(AppLocalizations l10n) {
    // The card opens the wallet (balance and history); Top up goes straight
    // to adding money.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
      child: Material(
        color: _walletCardColor,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => AppNav.toNamed(AppRoutes.wallet),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: RapidColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileWalletBalance.toUpperCase(),
                        style: RapidTextStyles.caption.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0x99FFFFFF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Obx(() {
                        final wallet = Get.find<WalletController>();
                        final balance = wallet.isLoading.value
                            ? (_user?.walletBalance ?? 0)
                            : wallet.balance.value;
                        return Text(
                          Money.format(balance),
                          style: RapidTextStyles.price.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => AppNav.toNamed(AppRoutes.walletTopUp),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.walletTopUp,
                      style: RapidTextStyles.captionBold.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _walletCardColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Text(label.toUpperCase(), style: _sectionLabel),
    );
  }
}

class _ProfileList extends StatelessWidget {
  const _ProfileList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: RapidColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RapidColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: RapidColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
    this.danger = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final bool danger;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? RapidColors.danger : RapidColors.ink;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: danger ? RapidColors.dangerSoft : RapidColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: PhosphorIcon(icon, size: 17, color: color),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: RapidTextStyles.bodyMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Text(
                    hint!,
                    style: RapidTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ),
              if (showChevron)
                PhosphorIcon(context.forwardCaret,
                    size: 14, color: RapidColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
