import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/home_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Routes/my_routes.dart';
import '../../Screens/dashboard/main_navigation_screen.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/helper.dart';
import 'drawer_divider.dart';
import 'drawer_logout_button.dart';
import 'drawer_menu_item.dart';
import 'drawer_profile_header.dart';
import 'drawer_section_header.dart';

/// Modern left-side navigation drawer opened from the profile avatar on HomeScreen.
class CustomProfileDrawer extends StatefulWidget {
  final BuildContext? hostContext;

  const CustomProfileDrawer({super.key, this.hostContext});

  static bool _isDrawerOpen = false;
  static bool get isDrawerOpen => _isDrawerOpen;

  /// Opens the side drawer from the left with a smooth slide transition and
  /// prevents duplicate stacked drawers from rapid taps.
  static Future<void> show(BuildContext context) async {
    if (_isDrawerOpen) return;
    _isDrawerOpen = true;
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black.withValues(alpha: 0.45),
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          return _DrawerDialogShell(
            child: CustomProfileDrawer(hostContext: context),
          );
        },
        transitionBuilder:
            (dialogContext, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-1.0, 0.0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      );
    } finally {
      _isDrawerOpen = false;
    }
  }

  @override
  State<CustomProfileDrawer> createState() => _CustomProfileDrawerState();
}

class _DrawerDialogShell extends StatelessWidget {
  final Widget child;

  const _DrawerDialogShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double drawerWidth = (screenWidth * 0.82).clamp(280.0, 340.0);

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -250) {
            Navigator.of(context).maybePop();
          }
        },
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: drawerWidth,
            height: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(24),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomProfileDrawerState extends State<CustomProfileDrawer> {
  bool _isNavigating = false;

  void _closeAndExecute(VoidCallback action) {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.of(context).pop();
    action();
  }

  void _navigateToRoute(String routeName) {
    _closeAndExecute(() {
      Get.toNamed(routeName);
    });
  }

  String _formatRoleLabel(String role) {
    final normalized = role.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'null') return '';
    if (normalized == 'ngo') return 'NGO';
    if (normalized == 'foundation') return 'Foundation';
    if (normalized == 'corporate') return 'Corporate';
    if (normalized == 'donor') return 'Donor';
    return '${normalized[0].toUpperCase()}${normalized.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController? profileController =
        Get.isRegistered<ProfileController>()
            ? Get.find<ProfileController>()
            : Get.put(ProfileController());
    final HomeController? homeController =
        Get.isRegistered<HomeController>() ? Get.find<HomeController>() : null;

    return Container(
      color: AppTheme.whiteColor,
      child: Obx(() {
        final p = profileController?.profileData.value;
        final homeUser = homeController?.user;
        final String role = (p?.role ?? homeUser?.role ?? '').trim().toLowerCase();
        final bool isDonor = role == 'donor';
        final bool isCorporate = role == 'corporate';
        final bool isNgo = role == 'ngo' || role == 'foundation';
        final bool isOrg = isNgo || isCorporate;

        final String orgName = (p?.organizationName ?? '').trim();
        final String personName = (p?.name ?? homeUser?.name ?? '').trim();

        final String displayName = isOrg
            ? (orgName.isNotEmpty
                ? orgName
                : (personName.isNotEmpty
                    ? personName
                    : AppString.divineUser.tr))
            : (personName.isNotEmpty
                ? personName
                : (orgName.isNotEmpty
                    ? orgName
                    : AppString.divineUser.tr));

        final String? secondaryName = (isOrg &&
                orgName.isNotEmpty &&
                personName.isNotEmpty &&
                orgName != personName)
            ? personName
            : null;

        final String? email = (p?.email != null &&
                p!.email!.trim().isNotEmpty &&
                p.email!.trim().toLowerCase() != 'null')
            ? p.email!.trim()
            : null;

        final String rawPhone = (p?.phone ?? homeUser?.phone ?? '').trim();
        final String? formattedPhone =
            (rawPhone.isNotEmpty && rawPhone.toLowerCase() != 'null')
                ? formatPhoneWithCountryCode(rawPhone)
                : null;

        final String profilePhoto =
            p?.profilePhoto ?? p?.logo ?? homeUser?.profilePhoto ?? '';
        final String verificationStatus = (p?.verificationStatus ?? '').trim();
        final bool isVerified = p?.isVerified == true ||
            verificationStatus.toLowerCase() == 'verified';

        return Column(
          children: [
            DrawerProfileHeader(
              displayName: displayName,
              secondaryName: secondaryName,
              email: email,
              phone: formattedPhone,
              roleLabel: _formatRoleLabel(role),
              profilePhoto: profilePhoto,
              isVerified: isVerified,
              verificationStatus: verificationStatus,
              onCloseTap: () => Navigator.of(context).maybePop(),
              onEditProfileTap: () => _navigateToRoute(MyRouters.profileScreen),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 12, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DrawerSectionHeader(title: AppString.activities.tr),
                    if (isNgo)
                      DrawerMenuItem(
                        title: 'NGO Dashboard',
                        icon: Icons.dashboard_outlined,
                        onTap: () =>
                            _navigateToRoute(MyRouters.ngoDashboardScreen),
                      ),
                    DrawerMenuItem(
                      title: AppString.donationHistory.tr,
                      icon: Icons.volunteer_activism_outlined,
                      onTap: () =>
                          _navigateToRoute(MyRouters.donationHistoryScreen),
                    ),
                    if (!isCorporate)
                      DrawerMenuItem(
                        title: 'Raise Campaign'.tr,
                        icon: Icons.add_circle_outline_rounded,
                        onTap: () => _closeAndExecute(() {
                          if (mainNavKey.currentState != null) {
                            mainNavKey.currentState!.changeTab(2);
                          } else {
                            Get.toNamed(MyRouters.raiseCampaignWizardScreen);
                          }
                        }),
                      ),
                    DrawerMenuItem(
                      title: AppString.activeCampaigns.tr,
                      icon: Icons.campaign_outlined,
                      onTap: () =>
                          _navigateToRoute(MyRouters.activeCampaignsScreen),
                    ),
                    if (!isCorporate)
                      DrawerMenuItem(
                        title: AppString.myCampaigns.tr,
                        icon: Icons.folder_copy_outlined,
                        onTap: () =>
                            _navigateToRoute(MyRouters.myCampaignsScreen),
                      ),
                    DrawerMenuItem(
                      title: (!isDonor && isNgo)
                          ? AppString.socialNetwork.tr
                          : AppString.followingNgos.tr,
                      icon: Icons.people_outline_rounded,
                      onTap: () =>
                          _navigateToRoute(MyRouters.followingNgosScreen),
                    ),
                    const DrawerDivider(),
                    const DrawerSectionHeader(title: 'Banner Promotion'),
                    DrawerMenuItem(
                      title: AppString.bannerSupport.tr,
                      icon: Icons.campaign_rounded,
                      iconColor: const Color(0xFF7C3AED),
                      iconBackgroundColor: const Color(0xFFEDE9FE),
                      onTap: () =>
                          _navigateToRoute(MyRouters.bannerSupportScreen),
                    ),
                    DrawerMenuItem(
                      title: AppString.myBannerRequest.tr,
                      icon: Icons.photo_library_outlined,
                      iconColor: const Color(0xFFD97706),
                      iconBackgroundColor: const Color(0xFFFEF3C7),
                      onTap: () =>
                          _navigateToRoute(MyRouters.myBannerRequestsScreen),
                    ),
                    const DrawerDivider(),
                    const DrawerSectionHeader(title: 'Bank & Withdrawal'),
                    DrawerMenuItem(
                      title: 'Bank Account',
                      icon: Icons.account_balance_outlined,
                      iconColor: const Color(0xFF16A34A),
                      iconBackgroundColor: const Color(0xFFDCFCE7),
                      onTap: () =>
                          _navigateToRoute(MyRouters.bankAccountScreen),
                    ),
                    DrawerMenuItem(
                      title: 'Withdrawal Requests',
                      icon: Icons.receipt_long_outlined,
                      iconColor: AppTheme.primaryDeepBlue,
                      iconBackgroundColor: AppTheme.blueLightBg,
                      onTap: () => _navigateToRoute(
                        MyRouters.withdrawalRequestsScreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const DrawerDivider(margin: EdgeInsets.symmetric(horizontal: 16)),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: DrawerLogoutButton(
                  onTap: () {
                    final logoutContext =
                        widget.hostContext ?? Get.context ?? context;
                    _closeAndExecute(() {
                      DrawerLogoutButton.showConfirmationSheet(logoutContext);
                    });
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
