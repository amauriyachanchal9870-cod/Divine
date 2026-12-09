import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:divine_foundation/Controller/auth_controller.dart';
import 'package:divine_foundation/Controller/banner_controller.dart';
import 'package:divine_foundation/Controller/home_controller.dart';
import 'package:divine_foundation/Controller/notification_controller.dart';
import 'package:divine_foundation/Controller/profile_controller.dart';
import 'package:divine_foundation/Controller/wallet_controller.dart';
import 'package:divine_foundation/Model/home_model.dart';
import 'package:divine_foundation/Model/profile_model.dart';
import 'package:divine_foundation/Routes/my_routes.dart';
import 'package:divine_foundation/Screens/dashboard/home_screen.dart';
import 'package:divine_foundation/Utilities/app_string.dart';
import 'package:divine_foundation/Widget/custom_drawer/custom_profile_drawer.dart';
import 'package:divine_foundation/Widget/custom_drawer/drawer_divider.dart';
import 'package:divine_foundation/Widget/custom_drawer/drawer_logout_button.dart';
import 'package:divine_foundation/Widget/custom_drawer/drawer_menu_item.dart';
import 'package:divine_foundation/Widget/custom_drawer/drawer_profile_header.dart';
import 'package:divine_foundation/Widget/custom_drawer/drawer_section_header.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<GetPage<dynamic>> buildTestPages() => [
        GetPage(
          name: MyRouters.profileScreen,
          page: () => const Scaffold(body: Center(child: Text('ROUTE_PROFILE'))),
        ),
        GetPage(
          name: MyRouters.ngoDashboardScreen,
          page: () =>
              const Scaffold(body: Center(child: Text('ROUTE_NGO_DASHBOARD'))),
        ),
        GetPage(
          name: MyRouters.donationHistoryScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_DONATION_HISTORY'))),
        ),
        GetPage(
          name: MyRouters.activeCampaignsScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_ACTIVE_CAMPAIGNS'))),
        ),
        GetPage(
          name: MyRouters.myCampaignsScreen,
          page: () =>
              const Scaffold(body: Center(child: Text('ROUTE_MY_CAMPAIGNS'))),
        ),
        GetPage(
          name: MyRouters.followingNgosScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_FOLLOWING_NGOS'))),
        ),
        GetPage(
          name: MyRouters.bannerSupportScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_BANNER_SUPPORT'))),
        ),
        GetPage(
          name: MyRouters.myBannerRequestsScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_MY_BANNER_REQUESTS'))),
        ),
        GetPage(
          name: MyRouters.bankAccountScreen,
          page: () =>
              const Scaffold(body: Center(child: Text('ROUTE_BANK_ACCOUNT'))),
        ),
        GetPage(
          name: MyRouters.withdrawalRequestsScreen,
          page: () => const Scaffold(
              body: Center(child: Text('ROUTE_WITHDRAWAL_REQUESTS'))),
        ),
      ];

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  void seedControllers({
    required String role,
    String? name,
    String? organizationName,
    String? email,
    String? phone,
    bool? isVerified,
  }) {
    Get.put(BannerController());
    Get.put(NotificationController());
    Get.put(WalletController());

    final homeCtrl = Get.put(HomeController());
    homeCtrl.isLoading.value = false;
    homeCtrl.homeData.value = HomeData(
      user: HomeUser(
        id: 'u1',
        name: name ?? 'Aarav',
        phone: phone ?? '9876543210',
        role: role,
        walletBalance: 1500,
      ),
      banners: const [],
      campaigns: const [],
      ngos: const [],
      donationHistory: const [],
      pressAndMedia: const [],
    );

    final profileCtrl = Get.put(ProfileController());
    profileCtrl.profileData.value = ProfileData(
      id: 'u1',
      role: role,
      name: name ?? 'Aarav Sharma',
      organizationName: organizationName,
      email: email,
      phone: phone ?? '9876543210',
      isVerified: isVerified,
      verificationStatus: isVerified == true ? 'Verified' : null,
    );
  }

  testWidgets(
    'Tapping HomeScreen profile avatar opens CustomProfileDrawer from left, shows NGO sections without My Reviews/Refer/Info&Support, and Edit Profile opens ProfileScreen',
    (WidgetTester tester) async {
      seedControllers(
        role: 'ngo',
        name: 'Rahul Verma',
        organizationName: 'Divine Care Foundation',
        email: 'care@divine.org',
        phone: '9876543210',
        isVerified: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: buildTestPages(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap profile avatar at top-left of HomeScreen AppBar
      final avatarFinder = find.byType(ClipOval).first;
      await tester.tap(avatarFinder);
      await tester.pumpAndSettle();

      // CustomProfileDrawer & its reusable sub-widgets appear (not ProfileScreen directly)
      expect(find.byType(CustomProfileDrawer), findsOneWidget);
      expect(find.byType(DrawerProfileHeader), findsOneWidget);
      expect(find.byType(DrawerSectionHeader), findsNWidgets(3));
      expect(find.byType(DrawerMenuItem), findsWidgets);
      expect(find.byType(DrawerLogoutButton), findsOneWidget);
      expect(find.byType(DrawerDivider), findsNWidgets(3));
      expect(find.text('ROUTE_PROFILE'), findsNothing);

      // Drawer slides from the left edge (x == 0)
      final drawerTopLeft =
          tester.getTopLeft(find.byType(CustomProfileDrawer));
      expect(drawerTopLeft.dx, equals(0.0));

      // Duplicate open guard does nothing when already open
      final ctx = tester.element(find.byType(HomeScreen));
      CustomProfileDrawer.show(ctx);
      await tester.pump();
      expect(find.byType(CustomProfileDrawer), findsOneWidget);

      // Dynamic user info in header
      expect(find.text('Divine Care Foundation'), findsOneWidget);
      expect(find.text('Rahul Verma'), findsOneWidget);
      expect(find.text('care@divine.org'), findsOneWidget);
      expect(find.text('+91 9876543210'), findsOneWidget);
      expect(find.text('NGO'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);

      // Verify horizontal Row layout: avatar on left, Name/Email/Mobile stacked on right
      final avatarRect = tester.getRect(
        find.descendant(
          of: find.byType(DrawerProfileHeader),
          matching: find.byType(ClipOval),
        ),
      );
      final nameTopLeft = tester.getTopLeft(find.text('Divine Care Foundation'));
      final emailTopLeft = tester.getTopLeft(find.text('care@divine.org'));
      final phoneTopLeft = tester.getTopLeft(find.text('+91 9876543210'));
      expect(nameTopLeft.dx, greaterThan(avatarRect.right));
      expect(emailTopLeft.dx, equals(nameTopLeft.dx));
      expect(phoneTopLeft.dx, equals(nameTopLeft.dx));
      expect(emailTopLeft.dy, greaterThan(nameTopLeft.dy));
      expect(phoneTopLeft.dy, greaterThan(emailTopLeft.dy));

      // Required sections & items
      expect(find.text('ACTIVITIES'), findsOneWidget);
      expect(find.text('NGO Dashboard'), findsOneWidget);
      expect(find.text('Donation History'), findsOneWidget);
      expect(find.text('Raise Campaign'), findsOneWidget);
      expect(find.text('Active Campaigns'), findsOneWidget);
      expect(find.text('My Campaigns'), findsOneWidget);
      expect(find.text('Social Network'), findsOneWidget);

      expect(find.text('BANNER PROMOTION'), findsOneWidget);
      expect(find.text('Banner Support'), findsOneWidget);
      expect(find.text('My Banner Request'), findsOneWidget);

      expect(find.text('BANK & WITHDRAWAL'), findsOneWidget);
      expect(find.text('Bank Account'), findsOneWidget);
      expect(find.text('Withdrawal Requests'), findsOneWidget);

      // Explicitly excluded items & Info & Support section
      expect(find.text('My Reviews'), findsNothing);
      expect(find.text('My Review'), findsNothing);
      expect(find.text('Refer & Earn'), findsNothing);
      expect(find.text('Refer Earn'), findsNothing);
      expect(find.text('Info & Support'), findsNothing);
      expect(find.text('INFO & SUPPORT'), findsNothing);
      expect(find.text('Help & Support'), findsNothing);
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Privacy Policy'), findsNothing);
      expect(find.text('Terms & Conditions'), findsNothing);
      expect(find.text('About Us'), findsNothing);

      // Close drawer via close icon
      await tester.tap(
        find.descendant(
          of: find.byType(DrawerProfileHeader),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsNothing);
    },
  );

  testWidgets(
    'CustomProfileDrawer closes on barrier tap and back navigation, and navigates to Banner & Withdrawal screens',
    (WidgetTester tester) async {
      seedControllers(
        role: 'foundation',
        name: 'Seva Lead',
        organizationName: 'Seva Trust',
        email: null,
        phone: '9988776655',
        isVerified: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: buildTestPages(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Open drawer via profile avatar
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsOneWidget);
      expect(find.text('Foundation'), findsOneWidget);

      // Tap outside barrier on the right edge to dismiss
      await tester.tapAt(const Offset(780, 300));
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsNothing);

      // Re-open and dismiss with Navigator.maybePop (back action)
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsOneWidget);
      await Navigator.of(
        tester.element(find.byType(CustomProfileDrawer)),
      ).maybePop();
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      // Re-open and tap Banner Support
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Banner Support'));
      await tester.tap(find.text('Banner Support'));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE_BANNER_SUPPORT'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      // Re-open and tap My Banner Request
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('My Banner Request'));
      await tester.tap(find.text('My Banner Request'));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE_MY_BANNER_REQUESTS'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      // Re-open and tap Bank Account
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Bank Account'));
      await tester.tap(find.text('Bank Account'));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE_BANK_ACCOUNT'), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      // Re-open and tap Withdrawal Requests
      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Withdrawal Requests'));
      await tester.tap(find.text('Withdrawal Requests'));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE_WITHDRAWAL_REQUESTS'), findsOneWidget);
    },
  );

  testWidgets(
    'CustomProfileDrawer adapts Activities items dynamically for donor and corporate roles',
    (WidgetTester tester) async {
      seedControllers(
        role: 'donor',
        name: 'Anita Mehta',
        email: 'anita@example.com',
        phone: '9123456789',
        isVerified: false,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: buildTestPages(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();

      expect(find.text('Donor'), findsOneWidget);
      expect(find.text('Following NGOs'), findsOneWidget);
      expect(find.text('Raise Campaign'), findsOneWidget);
      expect(find.text('My Campaigns'), findsOneWidget);
      expect(find.text('NGO Dashboard'), findsNothing);
      expect(find.text('Refer & Earn'), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(DrawerProfileHeader),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CustomProfileDrawer), findsNothing);
    },
  );

  testWidgets(
    'DrawerLogoutButton sits at bottom of drawer and opens logout confirmation bottom sheet',
    (WidgetTester tester) async {
      seedControllers(
        role: 'ngo',
        name: 'Rahul Verma',
        organizationName: 'Divine Care Foundation',
        email: 'care@divine.org',
        phone: '9876543210',
        isVerified: true,
      );
      final spyAuth = _SpyAuthController();
      Get.put<AuthController>(spyAuth);

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: buildTestPages(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();

      expect(find.byType(DrawerLogoutButton), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      final menuScrollRect = tester.getRect(
        find.descendant(
          of: find.byType(CustomProfileDrawer),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final logoutY = tester.getTopLeft(find.byType(DrawerLogoutButton)).dy;
      expect(logoutY, greaterThanOrEqualTo(menuScrollRect.bottom));

      await tester.tap(find.byType(DrawerLogoutButton));
      await tester.pumpAndSettle();

      expect(find.byType(CustomProfileDrawer), findsNothing);
      expect(find.text('Are you sure you want to logout?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to logout?'), findsNothing);
      expect(spyAuth.logoutCalled, isFalse);

      await tester.tap(find.byType(ClipOval).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DrawerLogoutButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(spyAuth.logoutCalled, isTrue);
      expect(spyAuth.hadValidOverlayContext, isTrue);
    },
  );
}

class _SpyAuthController extends AuthController {
  bool logoutCalled = false;
  bool hadValidOverlayContext = false;

  @override
  Future<void> logout(BuildContext context) async {
    logoutCalled = true;
    hadValidOverlayContext =
        context.mounted && Overlay.maybeOf(context) != null;
  }
}
