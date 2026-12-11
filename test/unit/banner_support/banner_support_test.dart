import 'dart:convert';
import 'dart:io';
import 'package:divine_foundation/Controller/banner_request_controller.dart';
import 'package:divine_foundation/Controller/banner_support_controller.dart';
import 'package:divine_foundation/Model/banner_support/banner_campaign_model.dart';
import 'package:divine_foundation/Model/banner_support/banner_location_model.dart';
import 'package:divine_foundation/Model/banner_support/banner_request_model.dart';
import 'package:divine_foundation/Model/banner_support/banner_user_role.dart';
import 'package:divine_foundation/Model/banner_support/support_plan_model.dart';
import 'package:divine_foundation/Model/banner_support/user_support_model.dart';
import 'package:divine_foundation/Routes/my_routes.dart';
import 'package:divine_foundation/Screens/banner_request/create_banner_request_screen.dart';
import 'package:divine_foundation/Screens/banner_request/my_banner_requests_screen.dart';
import 'package:divine_foundation/Screens/banner_request/select_banner_location_screen.dart';
import 'package:divine_foundation/Screens/banner_support/banner_support_screen.dart';
import 'package:divine_foundation/Screens/banner_support/my_banner_supports_screen.dart';
import 'package:divine_foundation/Screens/banner_support/support_summary_screen.dart';
import 'package:divine_foundation/Services/banner_support/banner_image_crop_service.dart';
import 'package:divine_foundation/Services/banner_support/banner_mock_data_service.dart';
import 'package:divine_foundation/Services/banner_support/banner_request_service.dart';
import 'package:divine_foundation/Services/banner_support/banner_support_service.dart';
import 'package:divine_foundation/Utilities/app_string.dart';
import 'package:divine_foundation/Widget/banner_support/banner_location_tile.dart';
import 'package:divine_foundation/Widget/banner_support/banner_request_card.dart';
import 'package:divine_foundation/Widget/banner_support/role_promo_banner_card.dart';
import 'package:divine_foundation/Widget/banner_support/support_plan_card.dart';
import 'package:divine_foundation/Widget/banner_support/support_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Get.reset();
    SharedPreferences.setMockInitialValues({'role': 'ngo', 'loginUserID': 'ngo_1'});
    BannerMockDataService.instance.resetAll();
  });

  group('Role Parsing & Promo Banners', () {
    test('Maps donor, ngo, and corporate roles accurately', () {
      expect(parseBannerUserRole('donor'), BannerUserRole.individual);
      expect(parseBannerUserRole('individual'), BannerUserRole.individual);
      expect(parseBannerUserRole('ngo'), BannerUserRole.ngo);
      expect(parseBannerUserRole('corporate'), BannerUserRole.corporate);
      expect(parseBannerUserRole(null), BannerUserRole.individual);
    });

    test('Returns distinct role-specific promo banners', () {
      final mock = BannerMockDataService.instance;
      final ind = mock.getRolePromoBanner(BannerUserRole.individual);
      final ngo = mock.getRolePromoBanner(BannerUserRole.ngo);
      final corp = mock.getRolePromoBanner(BannerUserRole.corporate);

      expect(ind.role, BannerUserRole.individual);
      expect(ind.title.toLowerCase(), contains('campaign'));
      expect(ngo.role, BannerUserRole.ngo);
      expect(ngo.title.toLowerCase(), contains('initiatives'));
      expect(corp.role, BannerUserRole.corporate);
      expect(corp.title.toLowerCase(), contains('csr'));
    });
  });

  group('UserSupportModel Date-Based Status Logic', () {
    UserSupportModel buildSupport({
      required DateTime start,
      required DateTime end,
      int total = 2,
      int used = 0,
    }) {
      return UserSupportModel(
        id: 'sup_1',
        userId: 'u_1',
        planId: 'plan_std',
        planName: 'Standard Support',
        tier: SupportPlanTier.standard,
        amount: 8000,
        durationDays: 30,
        totalRequests: total,
        usedRequests: used,
        startDate: start,
        endDate: end,
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'MOCK-TXN-1',
        purchasedAt: start,
      );
    }

    test('Calculates Active, Upcoming, and Expired accurately', () {
      final ref = DateTime(2026, 11, 11);

      final active = buildSupport(
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 20),
      );
      expect(active.calculateStatus(ref), SupportStatus.active);

      final upcoming = buildSupport(
        start: DateTime(2026, 11, 15),
        end: DateTime(2026, 11, 30),
      );
      expect(upcoming.calculateStatus(ref), SupportStatus.upcoming);

      final expired = buildSupport(
        start: DateTime(2026, 10, 1),
        end: DateTime(2026, 10, 15),
      );
      expect(expired.calculateStatus(ref), SupportStatus.expired);
    });

    test('Eligibility checks active status and remaining capacity', () {
      final now = DateTime.now();
      final activeWithQuota = buildSupport(
        start: now.subtract(const Duration(days: 1)),
        end: now.add(const Duration(days: 10)),
        total: 2,
        used: 1,
      );
      expect(activeWithQuota.remainingRequests, 1);
      expect(activeWithQuota.isEligibleForNewRequest, isTrue);

      final activeExhausted = buildSupport(
        start: now.subtract(const Duration(days: 1)),
        end: now.add(const Duration(days: 10)),
        total: 1,
        used: 1,
      );
      expect(activeExhausted.remainingRequests, 0);
      expect(activeExhausted.isEligibleForNewRequest, isFalse);

      final upcomingWithQuota = buildSupport(
        start: now.add(const Duration(days: 5)),
        end: now.add(const Duration(days: 20)),
        total: 1,
        used: 0,
      );
      expect(upcomingWithQuota.isEligibleForNewRequest, isFalse);
    });
  });

  group('MockBannerSupportService Purchase & Usage Tracking', () {
    test('Supports multiple purchases without resetting prior counts', () async {
      final service = MockBannerSupportService();
      final plans = await service.fetchSupportPlans();
      expect(plans.length, 3);
      expect(plans[0].amount, 5000);
      expect(plans[1].amount, 8000);
      expect(plans[2].amount, 15000);

      final initialSupports = await service.fetchPurchasedSupports(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
      );
      final usedBefore = initialSupports.firstWhere((s) => s.id == 'sup_mock_1').usedRequests;
      expect(usedBefore, 1);

      // Buy Basic Support via Wallet (mock wallet starts at 12,500)
      final newPurchase = await service.purchaseSupport(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
        plan: plans[0],
        paymentMethod: SupportPaymentMethod.wallet,
      );
      expect(newPurchase.planName, 'Basic Support');
      expect(newPurchase.usedRequests, 0);
      expect(newPurchase.remainingRequests, 1);
      expect(await service.fetchWalletBalance(), 7500.0);

      // Attempting to buy Standard (8,000) with 7,500 wallet balance throws
      expect(
        () => service.purchaseSupport(
          userId: 'ngo_1',
          role: BannerUserRole.ngo,
          displayName: 'Divine NGO',
          plan: plans[1],
          paymentMethod: SupportPaymentMethod.wallet,
        ),
        throwsA(isA<SupportPurchaseException>()),
      );

      // Gateway failure simulation throws safely
      expect(
        () => service.purchaseSupport(
          userId: 'ngo_1',
          role: BannerUserRole.ngo,
          displayName: 'Divine NGO',
          plan: plans[2],
          paymentMethod: SupportPaymentMethod.paymentGateway,
          simulateGatewayFailure: true,
        ),
        throwsA(isA<SupportPurchaseException>()),
      );

      // Gateway success creates another distinct support record & preserves older counts
      final premiumPurchase = await service.purchaseSupport(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
        plan: plans[2],
        paymentMethod: SupportPaymentMethod.paymentGateway,
      );
      expect(premiumPurchase.totalRequests, 3);

      final afterSupports = await service.fetchPurchasedSupports(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
      );
      expect(
        afterSupports.firstWhere((s) => s.id == 'sup_mock_1').usedRequests,
        usedBefore,
      );
    });
  });

  group('MockBannerRequestService & Campaign Filtering', () {
    test('Filters owned NGO campaigns and excludes external NGOs', () async {
      final reqService = MockBannerRequestService();
      final campaigns = await reqService.fetchOwnedNgoCampaigns(ngoId: 'ngo_1');

      expect(campaigns, isNotEmpty);
      expect(campaigns.every((c) => c.ownerNgoId == 'ngo_1'), isTrue);
      expect(campaigns.any((c) => c.id == 'camp_other_ngo'), isFalse);
    });

    test('Returns all 6 configured banner locations', () async {
      final reqService = MockBannerRequestService();
      final locs = await reqService.fetchBannerLocations();
      expect(locs.length, 6);
      expect(locs.map((l) => l.name), contains('Home Screen (Top Banner)'));
      expect(locs.map((l) => l.name), contains('Profile Page'));
    });

    test('Submitting a request sets Pending Approval and decrements quota', () async {
      final supService = MockBannerSupportService();
      final reqService = MockBannerRequestService();
      final plans = await supService.fetchSupportPlans();
      final support = await supService.purchaseSupport(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
        plan: plans[0],
        paymentMethod: SupportPaymentMethod.paymentGateway,
      );
      final locations = await reqService.fetchBannerLocations();
      final campaigns = await reqService.fetchOwnedNgoCampaigns(ngoId: 'ngo_1');

      final created = await reqService.submitBannerRequest(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        support: support,
        bannerFor: BannerForType.campaign,
        campaign: campaigns.first,
        location: locations.first,
        bannerTitle: 'Clean Water Drive',
        localImagePath: '/tmp/dummy_banner.png',
      );

      expect(created.status, BannerRequestStatus.pendingApproval);
      expect(created.bannerTitle, 'Clean Water Drive');

      final updatedSupports = await supService.fetchPurchasedSupports(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        displayName: 'Divine NGO',
      );
      final matched = updatedSupports.firstWhere((s) => s.id == support.id);
      expect(matched.usedRequests, 1);
      expect(matched.remainingRequests, 0);
    });
  });

  group('BannerImageCropService Validation', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('banner_crop_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('Validates JPG/PNG format and 2 MB size cap', () async {
      final cropService = BannerImageCropService();

      final validPng = File('${tempDir.path}/valid.png')
        ..writeAsBytesSync(List<int>.filled(1024, 1));
      expect(cropService.validatePickedFile(validPng).isValid, isTrue);

      final validJpg = File('${tempDir.path}/valid.jpg')
        ..writeAsBytesSync(List<int>.filled(2048, 2));
      expect(cropService.validatePickedFile(validJpg).isValid, isTrue);

      final invalidGif = File('${tempDir.path}/invalid.gif')
        ..writeAsBytesSync(List<int>.filled(512, 3));
      final gifResult = cropService.validatePickedFile(invalidGif);
      expect(gifResult.isValid, isFalse);
      expect(gifResult.errorMessage, contains('JPG or PNG'));

      final oversized = File('${tempDir.path}/large.jpg')
        ..writeAsBytesSync(List<int>.filled((2 * 1024 * 1024) + 100, 4));
      final sizeResult = cropService.validatePickedFile(oversized);
      expect(sizeResult.isValid, isFalse);
      expect(sizeResult.errorMessage, contains('2 MB'));
    });
  });

  group('Controller Role Rules & Validation', () {
    test('BannerSupportController filters All, Active, Expired accurately', () async {
      final ctrl = BannerSupportController(
        supportService: MockBannerSupportService(),
      );
      await ctrl.loadInitialData();

      expect(ctrl.allSupportsCount, 4);
      expect(ctrl.activeSupportsCount, 2);
      expect(ctrl.expiredSupportsCount, 1);

      ctrl.setSupportFilter(SupportFilterTab.active);
      expect(ctrl.filteredSupports.every((s) => s.status == SupportStatus.active), isTrue);

      ctrl.setSupportFilter(SupportFilterTab.expired);
      expect(ctrl.filteredSupports.every((s) => s.status == SupportStatus.expired), isTrue);
    });

    test('ApiBannerSupportService parses /banner-support/plans JSON dynamically without static plans', () async {
      final sampleResponse = {
        'status': true,
        'role': 'ngo',
        'roleLabel': 'NGO / Organization',
        'heroTitle': 'Custom API Title Ignored For Top Banner',
        'heroSubtitle': 'Custom API Subtitle',
        'walletBalance': 2470,
        'availableBalance': 2470,
        'plans': [
          {
            '_id': '6b12cff53b53e63345ac42fb',
            'planId': 'PLAN-PREMIUM',
            'name': 'Premium Support',
            'slug': 'premium',
            'amount': 15000,
            'durationDays': 60,
            'bannerRequestLimit': 3,
            'iconType': 'diamond',
            'accentColor': '#6D28D9',
            'description': '60 Days visibility with 3 Banner Request slots for maximum reach.',
            'displayOrder': 3,
            'isActive': true,
            'durationLabel': '60 Days',
            'requestLimitLabel': '3 Banner Requests',
            'amountFormatted': '₹15,000',
          },
          {
            '_id': '6b12cff53b53e63345ac42f9',
            'planId': 'PLAN-BASIC',
            'name': 'Basic Support',
            'slug': 'basic',
            'amount': 5000,
            'durationDays': 15,
            'bannerRequestLimit': 1,
            'iconType': 'megaphone',
            'accentColor': '#7C3AED',
            'description': '15 Days visibility with 1 Banner Request slot across app screens.',
            'displayOrder': 1,
            'isActive': true,
            'durationLabel': '15 Days',
            'requestLimitLabel': '1 Banner Request',
            'amountFormatted': '₹5,000',
          },
          {
            '_id': 'inactive_id',
            'planId': 'PLAN-INACTIVE',
            'name': 'Hidden Plan',
            'slug': 'hidden',
            'amount': 9999,
            'durationDays': 10,
            'bannerRequestLimit': 1,
            'displayOrder': 2,
            'isActive': false,
          },
        ],
      };

      final apiService = ApiBannerSupportService(
        getFetcher: (_) async => jsonEncode(sampleResponse),
      );
      final ctrl = BannerSupportController(supportService: apiService);
      await ctrl.loadInitialData();

      // Top banner remains static per role
      expect(ctrl.promoBanner.value?.title, 'Promote your NGO, campaigns or initiatives');

      // Plans are strictly from API, active-only, sorted by displayOrder
      expect(ctrl.supportPlans.length, 2);
      expect(ctrl.supportPlans[0].id, '6b12cff53b53e63345ac42f9');
      expect(ctrl.supportPlans[0].planId, 'PLAN-BASIC');
      expect(ctrl.supportPlans[0].bannerRequestsLimit, 1);
      expect(ctrl.supportPlans[0].iconType, 'megaphone');
      expect(ctrl.supportPlans[0].accentColor, '#7C3AED');
      expect(ctrl.supportPlans[0].effectiveAmountFormatted, '₹5,000');
      expect(ctrl.supportPlans[1].planId, 'PLAN-PREMIUM');
      expect(ctrl.supportPlans[1].bannerRequestsLimit, 3);
      expect(ctrl.mockWalletBalance.value, 2470.0);
    });

    test('ApiBannerSupportService does not fallback to static plans when API fails', () async {
      final failingService = ApiBannerSupportService(
        getFetcher: (_) async => jsonEncode({'status': false, 'message': 'Server unavailable'}),
      );
      final ctrl = BannerSupportController(supportService: failingService);
      await ctrl.loadInitialData();

      expect(ctrl.supportPlans, isEmpty);
      expect(ctrl.selectedPlan.value, isNull);
      expect(ctrl.errorMessage.value, 'Server unavailable');
      // Static promo banner still present
      expect(ctrl.promoBanner.value, isNotNull);
    });

    test('ApiBannerSupportService parses /banner-support/my-supports JSON and counts dynamically', () async {
      final requestedUrls = <String>[];
      final sampleResponse = {
        'status': true,
        'counts': {'all': 3, 'active': 2, 'upcoming': 1, 'expired': 0},
        'count': 3,
        'supports': [
          {
            '_id': '674f2b000000000000000002',
            'supportId': 'SUP-87236487',
            'planName': 'Basic Support',
            'amount': 5000,
            'durationDays': 15,
            'totalRequestsAllowed': 1,
            'usedRequests': 1,
            'remainingRequests': 0,
            'requestsSummary': '1 / 1',
            'status': 'Active',
            'validTillFormatted': '04 Nov 2026',
            'canCreateRequest': false,
          },
          {
            '_id': '674f2b000000000000000003',
            'supportId': 'SUP-87236488',
            'planName': 'Standard Support',
            'amount': 8000,
            'durationDays': 30,
            'totalRequestsAllowed': 2,
            'usedRequests': 0,
            'remainingRequests': 2,
            'requestsSummary': '0 / 2',
            'status': 'Upcoming',
            'validTillFormatted': '21 Nov 2026',
            'canCreateRequest': false,
          },
        ],
      };

      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          requestedUrls.add(url);
          if (url.contains('my-supports')) {
            return jsonEncode(sampleResponse);
          }
          return jsonEncode({'status': true, 'plans': []});
        },
      );

      final ctrl = BannerSupportController(supportService: apiService);
      await ctrl.fetchPurchasedSupports();

      expect(requestedUrls.last, endsWith('/banner-support/my-supports?status=all'));
      expect(ctrl.allSupportsCount, 3);
      expect(ctrl.activeSupportsCount, 2);
      expect(ctrl.upcomingSupportsCount, 1);
      expect(ctrl.expiredSupportsCount, 0);
      expect(ctrl.purchasedSupports.length, 2);

      final first = ctrl.purchasedSupports[0];
      expect(first.id, '674f2b000000000000000002');
      expect(first.supportId, 'SUP-87236487');
      expect(first.totalRequests, 1);
      expect(first.usedRequests, 1);
      expect(first.remainingRequests, 0);
      expect(first.effectiveRequestsSummary, '1 / 1');
      expect(first.status, SupportStatus.active);
      expect(first.validTillFormatted, '04 Nov 2026');
      expect(first.isEligibleForNewRequest, isFalse);

      final second = ctrl.purchasedSupports[1];
      expect(second.status, SupportStatus.upcoming);
      expect(second.tier, SupportPlanTier.standard);

      await ctrl.setSupportFilter(SupportFilterTab.upcoming);
      expect(requestedUrls.last, endsWith('/banner-support/my-supports?status=upcoming'));
    });

    test('ApiBannerSupportService clears supports on API failure without static fallback', () async {
      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          if (url.contains('my-supports')) {
            return jsonEncode({'status': false, 'message': 'Supports fetch failed'});
          }
          return jsonEncode({'status': true, 'plans': []});
        },
      );

      final ctrl = BannerSupportController(supportService: apiService);
      await ctrl.fetchPurchasedSupports();

      expect(ctrl.purchasedSupports, isEmpty);
      expect(ctrl.supportsErrorMessage.value, 'Supports fetch failed');
    });

    test('ApiBannerSupportService calls POST /banner-support/purchase with planId & Wallet and updates state dynamically', () async {
      String? capturedUrl;
      Map<String, dynamic>? capturedBody;

      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          if (url.contains('my-supports')) {
            return jsonEncode({
              'status': true,
              'counts': {'all': 1, 'active': 1, 'upcoming': 0, 'expired': 0},
              'count': 1,
              'supports': [],
            });
          }
          return jsonEncode({
            'status': true,
            'role': 'ngo',
            'walletBalance': 7470,
            'plans': [
              {
                '_id': '6b12cff53b53e63345ac42f9',
                'planId': 'PLAN-BASIC',
                'name': 'Basic Support',
                'slug': 'basic',
                'amount': 5000,
                'durationDays': 15,
                'bannerRequestLimit': 1,
                'iconType': 'megaphone',
                'displayOrder': 1,
                'isActive': true,
              },
            ],
          });
        },
        postFetcher: (url, body) async {
          capturedUrl = url;
          capturedBody = body;
          return jsonEncode({
            'status': true,
            'message':
                'Support Successful! Thank you for supporting our NGO. Your support has been activated.',
            'data': {
              'supportId': 'SUP-72490463',
              'transactionId': 'NGO4672490441',
              'userId': '6ad991a22e1cdf25909e31a9',
              'userRole': 'ngo',
              'planId': '6b12cff53b53e63345ac42f9',
              'planCode': 'PLAN-BASIC',
              'planName': 'Basic Support',
              'amount': 5000,
              'durationDays': 15,
              'totalRequestsAllowed': 1,
              'usedRequests': 0,
              'paymentMethod': 'Wallet',
              'paymentStatus': 'Success',
              'startDate': '2026-12-05T04:58:44.899Z',
              'endDate': '2026-12-20T04:58:44.899Z',
              'status': 'Active',
              '_id': '6b139a043b53e63345ac4724',
              'createdAt': '2026-12-05T04:58:44.905Z',
              'bannerRequestLimit': 1,
              'remainingRequests': 1,
              'requestsSummary': '0 / 1',
              'validFromFormatted': '05 Dec 2026',
              'validTillFormatted': '20 Dec 2026',
              'canCreateRequest': true,
              'supportOption': 'Basic Support',
              'durationLabel': '15 Days',
              'bannerRequests': 1,
              'amountPaid': 5000,
              'amountPaidFormatted': '₹5,000',
              'transactionIdDisplay': '#NGO4672490441',
              'remainingWalletBalance': 2470,
            },
          });
        },
      );

      final ctrl = BannerSupportController(supportService: apiService);
      await ctrl.loadInitialData();

      expect(ctrl.mockWalletBalance.value, 7470);
      expect(ctrl.selectedPlan.value?.planId, 'PLAN-BASIC');

      final success = await ctrl.processPayment();

      expect(success, isTrue);
      expect(capturedUrl, endsWith('/banner-support/purchase'));
      expect(capturedBody, {'planId': 'PLAN-BASIC', 'paymentMethod': 'Wallet'});
      expect(ctrl.mockWalletBalance.value, 2470);
      final purchased = ctrl.lastPurchasedSupport.value;
      expect(purchased, isNotNull);
      expect(purchased!.supportId, 'SUP-72490463');
      expect(purchased.transactionId, 'NGO4672490441');
      expect(purchased.effectiveTransactionIdDisplay, '#NGO4672490441');
      expect(purchased.effectiveAmountFormatted, '₹5,000');
      expect(purchased.isMockRecord, isFalse);
      expect(
        purchased.purchaseMessage,
        'Support Successful! Thank you for supporting our NGO. Your support has been activated.',
      );
    });

    test('ApiBannerSupportService fetches /banner-support/summary?planId=... dynamically and clears on failure', () async {
      String? requestedSummaryUrl;
      bool shouldFail = false;

      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          if (url.contains('summary')) {
            requestedSummaryUrl = url;
            if (shouldFail) {
              return jsonEncode({'status': false, 'message': 'Summary unavailable'});
            }
            return jsonEncode({
              'status': true,
              'data': {
                'planId': '6b12cff53b53e63345ac42f9',
                'planCode': 'PLAN-BASIC',
                'planName': 'Basic Support',
                'iconType': 'megaphone',
                'durationDays': 15,
                'durationLabel': '15 Days',
                'bannerRequestLimit': 1,
                'amount': 5000,
                'amountFormatted': '₹5,000',
                'paymentMethod': 'Wallet',
                'availableBalance': 2470,
                'hasSufficientBalance': false,
                'shortfall': 2530,
                'scheduledStatus': 'Upcoming',
                'willQueueAsUpcoming': true,
                'startDate': '2026-12-21T00:00:00.000Z',
                'endDate': '2027-01-05T00:00:00.000Z',
                'validFromFormatted': '21 Dec 2026',
                'validTillFormatted': '05 Jan 2027',
              },
            });
          }
          return jsonEncode({'status': true, 'plans': []});
        },
      );

      final ctrl = BannerSupportController(supportService: apiService);
      await ctrl.fetchSupportSummary(planId: '6b12cff53b53e63345ac42f9');

      expect(
        requestedSummaryUrl,
        endsWith('/banner-support/summary?planId=6b12cff53b53e63345ac42f9'),
      );
      final summary = ctrl.supportSummary.value;
      expect(summary, isNotNull);
      expect(summary!.planName, 'Basic Support');
      expect(summary.planCode, 'PLAN-BASIC');
      expect(summary.availableBalance, 2470);
      expect(summary.hasSufficientBalance, isFalse);
      expect(summary.shortfall, 2530);
      expect(summary.scheduledStatus, 'Upcoming');
      expect(summary.willQueueAsUpcoming, isTrue);
      expect(summary.effectiveValidityRange, '21 Dec 2026 - 05 Jan 2027');
      expect(ctrl.mockWalletBalance.value, 2470);
      expect(ctrl.isWalletBalanceSufficient, isFalse);

      // Failure clears summary without falling back to static data
      shouldFail = true;
      await ctrl.fetchSupportSummary(planId: '6b12cff53b53e63345ac42f9');
      expect(ctrl.supportSummary.value, isNull);
      expect(ctrl.summaryErrorMessage.value, 'Summary unavailable');
    });

    test('BannerRequestController restricts BannerFor by user role', () async {
      // Donor
      SharedPreferences.setMockInitialValues({'role': 'donor', 'loginUserID': 'donor_1'});
      final donorCtrl = BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      );
      await donorCtrl.syncRoleContext();
      expect(donorCtrl.allowedBannerForOptions, [BannerForType.link]);
      expect(donorCtrl.selectedBannerFor.value, BannerForType.link);

      // Corporate
      SharedPreferences.setMockInitialValues({'role': 'corporate', 'loginUserID': 'corp_1'});
      final corpCtrl = BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      );
      await corpCtrl.syncRoleContext();
      expect(corpCtrl.allowedBannerForOptions, [BannerForType.link]);

      // NGO
      SharedPreferences.setMockInitialValues({'role': 'ngo', 'loginUserID': 'ngo_1'});
      final ngoCtrl = BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      );
      await ngoCtrl.syncRoleContext();
      expect(
        ngoCtrl.allowedBannerForOptions,
        [BannerForType.campaign, BannerForType.link, BannerForType.myProfile],
      );
    });

    test('URL validation checks valid http/https URLs only', () {
      final ctrl = BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      );
      expect(ctrl.isValidUrl('https://divinefoundation.org'), isTrue);
      expect(ctrl.isValidUrl('http://example.com/campaign'), isTrue);
      expect(ctrl.isValidUrl('ftp://example.com'), isFalse);
      expect(ctrl.isValidUrl('not-a-url'), isFalse);
      expect(ctrl.isValidUrl('https://has space.com'), isFalse);
    });

    test('ApiBannerRequestService parses /banner-support/requests JSON and counts dynamically', () async {
      final requestedUrls = <String>[];
      final sampleResponse = {
        'status': true,
        'counts': {'all': 4, 'pending': 1, 'live': 2, 'rejected': 1, 'expired': 0},
        'count': 4,
        'requests': [
          {
            '_id': '674f4d000000000000000005',
            'requestId': 'BREQ-554120',
            'title': 'Health & Nutrition',
            'imageUrl': 'http://195.35.20.150:8000/uploads/banner_4.png',
            'status': 'Rejected',
            'rejectionReason': 'Image quality not clear',
            'location': 'home_top',
            'locationLabel': 'Home Screen (Top Banner)',
            'requestedAtFormatted': '25 Oct 2026',
            'validityRangeFormatted': '20 Oct - 04 Nov 2026',
          },
        ],
      };

      final apiService = ApiBannerRequestService(
        getFetcher: (url) async {
          requestedUrls.add(url);
          return jsonEncode(sampleResponse);
        },
      );

      final ctrl = BannerRequestController(
        requestService: apiService,
        supportService: MockBannerSupportService(),
      );
      await ctrl.fetchBannerRequests();

      expect(requestedUrls.last, endsWith('/banner-support/requests?status=all'));
      expect(ctrl.allRequestsCount, 4);
      expect(ctrl.pendingRequestsCount, 1);
      expect(ctrl.liveRequestsCount, 2);
      expect(ctrl.rejectedRequestsCount, 1);
      expect(ctrl.expiredRequestsCount, 0);
      expect(ctrl.bannerRequests.length, 1);

      final req = ctrl.bannerRequests.first;
      expect(req.id, '674f4d000000000000000005');
      expect(req.requestId, 'BREQ-554120');
      expect(req.bannerTitle, 'Health & Nutrition');
      expect(req.networkImageUrl, 'http://195.35.20.150:8000/uploads/banner_4.png');
      expect(req.status, BannerRequestStatus.rejected);
      expect(req.rejectionReason, 'Image quality not clear');
      expect(req.location.id, 'home_top');
      expect(req.location.name, 'Home Screen (Top Banner)');
      expect(req.requestedAtFormatted, '25 Oct 2026');
      expect(req.validityRangeFormatted, '20 Oct - 04 Nov 2026');
      expect(req.hasBannerFor, isFalse);
      expect(req.targetReferenceOrNull, isNull);
      expect(req.supportPlanName, isEmpty);

      await ctrl.setRequestFilter(BannerRequestFilterTab.rejected);
      expect(requestedUrls.last, endsWith('/banner-support/requests?status=rejected'));
    });

    test('ApiBannerRequestService clears requests on API failure without static fallback', () async {
      final apiService = ApiBannerRequestService(
        getFetcher: (_) async => jsonEncode({'status': false, 'message': 'Requests fetch failed'}),
      );

      final ctrl = BannerRequestController(
        requestService: apiService,
        supportService: MockBannerSupportService(),
      );
      await ctrl.fetchBannerRequests();

      expect(ctrl.bannerRequests, isEmpty);
      expect(ctrl.requestsErrorMessage.value, 'Requests fetch failed');
    });

    test('ApiBannerRequestService.fetchOwnedNgoCampaigns filters only logged-in user Active campaigns', () async {
      String? requestedUrl;
      final apiService = ApiBannerRequestService(
        getFetcher: (url) async {
          requestedUrl = url;
          return jsonEncode({
            'status': true,
            'myCampaigns': [
              {
                '_id': 'camp_active_1',
                'userId': 'ngo_1',
                'title': 'Clean Water Initiative',
                'goal': '50000',
                'raised': '10000',
                'status': 'Active',
                'isActive': true,
                'verificationStatus': 'approved',
                'imageUrl': 'http://195.35.20.150:8000/uploads/water.png',
              },
              {
                '_id': 'camp_ongoing_map_user',
                'userId': {'_id': 'ngo_1', 'name': 'Amit Textiles'},
                'title': 'Education Ongoing Drive',
                'goal': '50000',
                'raised': '5000',
                'status': 'Ongoing',
                'isActive': true,
                'verificationStatus': 'approved',
              },
              {
                '_id': 'camp_pending_status',
                'userId': 'ngo_1',
                'title': 'Pending Verification Drive',
                'goal': '50000',
                'raised': '10000',
                'status': 'Pending',
              },
              {
                '_id': 'camp_completed',
                'userId': 'ngo_1',
                'title': 'Completed Drive',
                'goal': '50000',
                'raised': '10000',
                'status': 'Completed',
              },
              {
                '_id': 'camp_goal_reached',
                'userId': 'ngo_1',
                'title': 'Goal Reached Drive',
                'goal': '10000',
                'raised': '10000',
                'status': 'Active',
              },
            ],
          });
        },
      );

      final campaigns = await apiService.fetchOwnedNgoCampaigns(ngoId: 'ngo_1');

      expect(requestedUrl, endsWith('/donor/my-campaigns'));
      expect(campaigns.length, 3);
      expect(campaigns.map((c) => c.id), [
        'camp_active_1',
        'camp_ongoing_map_user',
        'camp_pending_status',
      ]);
      expect(campaigns.every((c) => c.isActive), isTrue);
    });

    test('ApiBannerRequestService.submitBannerRequest uploads image & sends POST /banner-support/requests payload', () async {
      final tempFile = File('${Directory.systemTemp.path}/banner_api_submit.png')
        ..writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      addTearDown(() {
        if (tempFile.existsSync()) tempFile.deleteSync();
      });

      String? capturedUrl;
      Map<String, dynamic>? capturedBody;

      final apiService = ApiBannerRequestService(
        imageUploader: (_) async =>
            'http://195.35.20.150:8000/uploads/file_1796394000_123.png',
        postFetcher: (url, body) async {
          capturedUrl = url;
          capturedBody = body;
          return jsonEncode({
            'status': true,
            'message':
                'Banner Request Submitted! Your banner request has been successfully submitted for admin approval.',
            'data': {
              '_id': '674f4d000000000000000005',
              'requestId': 'BREQ-554120',
              'bannerFor': 'Campaign',
              'campaignTitle': 'Clean Water Initiative',
              'location': 'home_top',
              'locationLabel': 'Home Screen (Top Banner)',
              'title': 'Clean Water Initiative',
              'status': 'Pending Approval',
              'requestedAtFormatted': '25 Oct 2026',
              'remainingRequests': 0,
            },
          });
        },
      );

      final now = DateTime.now();
      final support = UserSupportModel(
        id: '674f2b000000000000000002',
        supportId: 'SUP-87236487',
        userId: 'ngo_1',
        planId: 'plan_basic',
        planName: 'Basic Support',
        tier: SupportPlanTier.basic,
        amount: 5000,
        durationDays: 15,
        totalRequests: 1,
        usedRequests: 0,
        startDate: now,
        endDate: now.add(const Duration(days: 15)),
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'NGO123',
        purchasedAt: now,
        isMockRecord: false,
      );
      const campaign = BannerCampaignModel(
        id: '674f3c000000000000000004',
        ownerNgoId: 'ngo_1',
        title: 'Clean Water Initiative',
        targetAmount: 240000,
        status: 'Active',
      );
      const location = BannerLocationModel(
        id: 'loc_home_top',
        name: 'Home Screen (Top Banner)',
        iconKey: 'home',
        aspectRatio: 2.2,
        aspectRatioLabel: '11:5',
        recommendedSize: '1100 x 500 px',
      );

      final created = await apiService.submitBannerRequest(
        userId: 'ngo_1',
        role: BannerUserRole.ngo,
        support: support,
        bannerFor: BannerForType.campaign,
        campaign: campaign,
        location: location,
        bannerTitle: 'Clean Water Initiative',
        redirectLink: 'https://www.example.com',
        localImagePath: tempFile.path,
      );

      expect(capturedUrl, endsWith('/banner-support/requests'));
      expect(capturedBody, {
        'supportId': '674f2b000000000000000002',
        'bannerFor': 'Campaign',
        'campaignId': '674f3c000000000000000004',
        'location': 'home_top',
        'imageUrl': 'http://195.35.20.150:8000/uploads/file_1796394000_123.png',
        'title': 'Clean Water Initiative',
        'redirectLink': 'https://www.example.com',
      });
      expect(created.id, '674f4d000000000000000005');
      expect(created.requestId, 'BREQ-554120');
      expect(created.status, BannerRequestStatus.pendingApproval);
      expect(created.campaignTitle, 'Clean Water Initiative');
      expect(created.location.name, 'Home Screen (Top Banner)');
    });
  });

  group('Widget Rendering Verification', () {
    testWidgets('SupportPlanCard & RolePromoBannerCard & SupportStatusCard & BannerRequestCard render cleanly',
        (tester) async {
      final now = DateTime.now();
      const plan = SupportPlanModel(
        id: 'p1',
        name: 'Basic Support',
        amount: 5000,
        durationDays: 15,
        bannerRequestsLimit: 1,
        tier: SupportPlanTier.basic,
      );
      final support = UserSupportModel(
        id: 's1',
        userId: 'u1',
        planId: 'p1',
        planName: 'Basic Support',
        tier: SupportPlanTier.basic,
        amount: 5000,
        durationDays: 15,
        totalRequests: 1,
        usedRequests: 1,
        startDate: now.subtract(const Duration(days: 2)),
        endDate: now.add(const Duration(days: 13)),
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'MOCK-TXN-1',
        purchasedAt: now,
      );
      final request = BannerRequestModel(
        id: 'r1',
        userId: 'u1',
        userRole: BannerUserRole.ngo,
        supportId: 's1',
        supportPlanName: 'Basic Support',
        bannerFor: BannerForType.campaign,
        campaignTitle: 'Clean Water Initiative',
        location: const BannerLocationModel(
          id: 'loc1',
          name: 'Home Screen (Top Banner)',
          iconKey: 'home',
        ),
        bannerTitle: 'Support Green India',
        submittedAt: now,
        status: BannerRequestStatus.rejected,
        rejectionReason: 'Image quality not clear',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  RolePromoBannerCard(
                    banner: BannerMockDataService.instance
                        .getRolePromoBanner(BannerUserRole.corporate),
                  ),
                  SupportPlanCard(
                    plan: plan,
                    isSelected: true,
                    onTap: () {},
                  ),
                  SupportStatusCard(support: support),
                  BannerRequestCard(request: request),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Corporate CSR'), findsOneWidget);
      expect(find.text('Basic Support'), findsNWidgets(2));
      expect(find.text('Requests: 1 / 1'), findsOneWidget);
      expect(find.text('Support Green India'), findsOneWidget);
      expect(find.text('Reason: Image quality not clear'), findsOneWidget);
    });

    testWidgets('Full Banner Support purchase flow navigates through Summary -> Payment Success -> My Supports',
        (tester) async {
      Get.put(BannerSupportController(supportService: MockBannerSupportService()));
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const BannerSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify NGO promotional banner & 3 support plans
      expect(find.text('Promote your NGO, campaigns or initiatives'), findsOneWidget);
      expect(find.text('Basic Support'), findsOneWidget);
      expect(find.text('Standard Support'), findsOneWidget);
      expect(find.text('Premium Support'), findsOneWidget);

      // Select Standard Support and tap Proceed to Support
      await tester.tap(find.text('Standard Support'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proceed to Support'));
      await tester.pumpAndSettle();

      // Verify Support Summary screen
      expect(find.text('Support Summary'), findsOneWidget);
      expect(find.text('30 Days'), findsOneWidget);
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Payment Gateway'), findsOneWidget);

      // Tap Proceed to Payment (Wallet has 12,500 >= 8,000)
      await tester.tap(find.textContaining('Proceed to Payment'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Verify Payment Success screen
      expect(find.text('Support Successful!'), findsOneWidget);
      expect(find.text('Create Banner Request'), findsOneWidget);
      expect(find.text('View My Supports'), findsOneWidget);

      // Tap View My Supports
      await tester.tap(find.text('View My Supports'));
      await tester.pumpAndSettle();

      expect(find.text('My Banner Supports'), findsOneWidget);
      expect(find.textContaining('All Supports (5)'), findsOneWidget);
      expect(find.textContaining('Active (3)'), findsOneWidget);
    });

    testWidgets('BannerSupportScreen renders dynamic API plans and keeps static top banner',
        (tester) async {
      final apiService = ApiBannerSupportService(
        getFetcher: (_) async => jsonEncode({
          'status': true,
          'role': 'ngo',
          'walletBalance': 2470,
          'plans': [
            {
              '_id': '6b12cff53b53e63345ac42f9',
              'planId': 'PLAN-BASIC',
              'name': 'Starter Dynamic Plan',
              'slug': 'basic',
              'amount': 4500,
              'durationDays': 14,
              'bannerRequestLimit': 2,
              'iconType': 'megaphone',
              'accentColor': '#7C3AED',
              'description': 'Dynamic API plan description',
              'displayOrder': 1,
              'isActive': true,
              'durationLabel': '14 Days',
              'requestLimitLabel': '2 Banner Requests',
              'amountFormatted': '₹4,500',
            },
          ],
        }),
      );
      Get.put(BannerSupportController(supportService: apiService));

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const BannerSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Static top banner
      expect(find.text('Promote your NGO, campaigns or initiatives'), findsOneWidget);
      // Dynamic plan values
      expect(find.text('Starter Dynamic Plan'), findsOneWidget);
      expect(find.text('₹4,500'), findsOneWidget);
      expect(find.text('14 Days'), findsOneWidget);
      expect(find.text('2 Banner Requests'), findsOneWidget);
    });

    testWidgets('MyBannerSupportsScreen renders dynamic API supports, tab counts, and detail sheet without fake fields',
        (tester) async {
      final requestedUrls = <String>[];
      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          requestedUrls.add(url);
          if (url.contains('my-supports')) {
            if (url.endsWith('status=upcoming')) {
              return jsonEncode({
                'status': true,
                'counts': {'all': 3, 'active': 2, 'upcoming': 1, 'expired': 0},
                'count': 1,
                'supports': [
                  {
                    '_id': '674f2b000000000000000003',
                    'supportId': 'SUP-99887766',
                    'planName': 'Premium Support',
                    'amount': 15000,
                    'durationDays': 60,
                    'totalRequestsAllowed': 3,
                    'usedRequests': 0,
                    'remainingRequests': 3,
                    'requestsSummary': '0 / 3',
                    'status': 'Upcoming',
                    'validTillFormatted': '10 Dec 2026',
                    'canCreateRequest': false,
                  },
                ],
              });
            }
            return jsonEncode({
              'status': true,
              'counts': {'all': 3, 'active': 2, 'upcoming': 1, 'expired': 0},
              'count': 1,
              'supports': [
                {
                  '_id': '674f2b000000000000000002',
                  'supportId': 'SUP-87236487',
                  'planName': 'Basic Support',
                  'amount': 5000,
                  'durationDays': 15,
                  'totalRequestsAllowed': 1,
                  'usedRequests': 1,
                  'remainingRequests': 0,
                  'requestsSummary': '1 / 1',
                  'status': 'Active',
                  'validTillFormatted': '04 Nov 2026',
                  'canCreateRequest': false,
                },
              ],
            });
          }
          return jsonEncode({'status': true, 'plans': []});
        },
      );
      Get.put(BannerSupportController(supportService: apiService));

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const MyBannerSupportsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Dynamic tab counts from API
      expect(find.text('All Supports (3)'), findsOneWidget);
      expect(find.text('Active (2)'), findsOneWidget);
      expect(find.text('Upcoming (1)'), findsOneWidget);
      expect(find.text('Expired (0)'), findsOneWidget);

      // Dynamic card details
      expect(find.text('Basic Support'), findsOneWidget);
      expect(find.text('₹5,000 | 15 Days'), findsOneWidget);
      expect(find.text('#SUP-87236487'), findsOneWidget);
      expect(find.text('Valid till: 04 Nov 2026'), findsOneWidget);
      expect(find.text('Requests: 1 / 1'), findsOneWidget);

      // Tap card with canCreateRequest: false -> opens details sheet
      await tester.tap(find.text('Basic Support'));
      await tester.pumpAndSettle();
      expect(find.text('Support ID'), findsOneWidget);
      expect(find.text('SUP-87236487'), findsOneWidget);
      expect(find.text('Payment Method'), findsNothing);
      expect(find.text('Transaction ID'), findsNothing);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Switch to Upcoming tab and verify API query param
      await tester.tap(find.text('Upcoming (1)'));
      await tester.pumpAndSettle();
      expect(requestedUrls.last, endsWith('/banner-support/my-supports?status=upcoming'));
      expect(find.text('Premium Support'), findsOneWidget);
      expect(find.text('#SUP-99887766'), findsOneWidget);
    });

    testWidgets('CreateBannerRequestScreen hides entire Banner For section for Individual / Donor roles',
        (tester) async {
      for (final role in ['donor', 'individual']) {
        Get.reset();
        Get.testMode = true;
        SharedPreferences.setMockInitialValues({'role': role, 'loginUserID': '${role}_1'});
        Get.put(BannerRequestController(
          requestService: MockBannerRequestService(),
          supportService: MockBannerSupportService(),
        ));
        await tester.pumpWidget(
          GetMaterialApp(
            translations: AppTranslations(),
            locale: const Locale('en', 'US'),
            getPages: MyRouters.route,
            home: const CreateBannerRequestScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Banner For', findRichText: true), findsNothing);
        expect(find.text('Link'), findsNothing);
        expect(find.text('Campaign'), findsNothing);
        expect(find.text('My Profile'), findsNothing);
        expect(
          find.textContaining('Destination Link', findRichText: true),
          findsOneWidget,
        );
      }

      // Corporate continues showing Banner For with Link option
      Get.reset();
      Get.testMode = true;
      SharedPreferences.setMockInitialValues({'role': 'corporate', 'loginUserID': 'corp_1'});
      Get.put(BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      ));
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const CreateBannerRequestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Banner For', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Link'), findsOneWidget);
      expect(find.text('Campaign'), findsNothing);
      expect(find.text('My Profile'), findsNothing);
    });

    testWidgets('CreateBannerRequestScreen shows all 3 Banner For options for NGO and preserves title across location selection',
        (tester) async {
      SharedPreferences.setMockInitialValues({'role': 'ngo', 'loginUserID': 'ngo_1'});
      Get.put(BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      ));
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const CreateBannerRequestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Campaign'), findsOneWidget);
      expect(find.text('Link'), findsOneWidget);
      expect(find.text('My Profile'), findsOneWidget);

      // Enter banner title
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter banner title'),
        'Annual Charity Gala',
      );
      await tester.pumpAndSettle();

      // Open Select Banner Location screen
      await tester.tap(find.text('Choose banner location'));
      await tester.pumpAndSettle();
      expect(find.text('Select Banner Location'), findsOneWidget);
      expect(find.text('Campaigns Page'), findsOneWidget);

      // Select Campaigns Page and tap Select
      await tester.tap(find.text('Campaigns Page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      // Confirm returned to CreateBannerRequestScreen with both title & location preserved
      expect(find.text('Campaigns Page'), findsOneWidget);
      expect(find.text('Annual Charity Gala'), findsOneWidget);
    });

    testWidgets('MyBannerRequestsScreen filters Pending, Live, and Rejected tabs with uniform font size and horizontal scroll',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put(BannerRequestController(
        requestService: MockBannerRequestService(),
        supportService: MockBannerSupportService(),
      ));
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const MyBannerRequestsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      const tabLabels = [
        'All (4)',
        'Pending (1)',
        'Live (2)',
        'Rejected (1)',
        'Expired (0)',
      ];
      final fontSizes = <double?>[];
      for (final label in tabLabels) {
        final finder = find.text(label);
        expect(finder, findsOneWidget);
        fontSizes.add(tester.widget<Text>(finder).style?.fontSize);
      }
      expect(fontSizes.toSet(), equals(<double?>{11.5}));

      // Confirm tabs sit inside a horizontal SingleChildScrollView and can scroll on narrow screens
      final horizontalScrollFinder = find.byWidgetPredicate(
        (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      );
      expect(horizontalScrollFinder, findsOneWidget);
      await tester.ensureVisible(find.text('Expired (0)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Health & Nutrition'), findsOneWidget);
      expect(find.text('Support Green India'), findsNothing);
    });

    testWidgets('MyBannerRequestsScreen displays dynamic API requests, counts, and hides missing fields without static fallbacks',
        (tester) async {
      final requestedUrls = <String>[];
      final apiService = ApiBannerRequestService(
        getFetcher: (url) async {
          requestedUrls.add(url);
          if (url.contains('status=rejected')) {
            return jsonEncode({
              'status': true,
              'counts': {'all': 4, 'pending': 1, 'live': 2, 'rejected': 1, 'expired': 0},
              'count': 1,
              'requests': [
                {
                  '_id': '674f4d000000000000000005',
                  'requestId': 'BREQ-554120',
                  'title': 'Health & Nutrition',
                  'imageUrl': '',
                  'status': 'Rejected',
                  'rejectionReason': 'Image quality not clear',
                  'location': 'home_top',
                  'locationLabel': 'Home Screen (Top Banner)',
                  'requestedAtFormatted': '25 Oct 2026',
                  'validityRangeFormatted': '20 Oct - 04 Nov 2026',
                },
              ],
            });
          }
          return jsonEncode({
            'status': true,
            'counts': {'all': 4, 'pending': 1, 'live': 2, 'rejected': 1, 'expired': 0},
            'count': 1,
            'requests': [
              {
                '_id': '674f4d000000000000000005',
                'requestId': 'BREQ-554120',
                'title': 'Health & Nutrition',
                'imageUrl': '',
                'status': 'Rejected',
                'rejectionReason': 'Image quality not clear',
                'location': 'home_top',
                'locationLabel': 'Home Screen (Top Banner)',
                'requestedAtFormatted': '25 Oct 2026',
                'validityRangeFormatted': '20 Oct - 04 Nov 2026',
              },
            ],
          });
        },
      );

      Get.put(BannerRequestController(
        requestService: apiService,
        supportService: MockBannerSupportService(),
      ));
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const MyBannerRequestsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(requestedUrls.first, endsWith('/banner-support/requests?status=all'));
      expect(find.text('All (4)'), findsOneWidget);
      expect(find.text('Pending (1)'), findsOneWidget);
      expect(find.text('Live (2)'), findsOneWidget);
      expect(find.text('Rejected (1)'), findsOneWidget);
      expect(find.text('Expired (0)'), findsOneWidget);

      expect(find.text('Health & Nutrition'), findsOneWidget);
      expect(find.text('#BREQ-554120'), findsOneWidget);
      expect(find.text('Home Screen (Top Banner)'), findsOneWidget);
      expect(find.text('Requested: 25 Oct 2026'), findsOneWidget);
      expect(find.text('Reason: Image quality not clear'), findsOneWidget);

      // Tap Rejected tab to verify ?status=rejected query
      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      expect(requestedUrls.last, endsWith('/banner-support/requests?status=rejected'));

      // Tap request card to open details bottom sheet
      await tester.tap(find.text('Health & Nutrition'));
      await tester.pumpAndSettle();

      expect(find.text('#BREQ-554120'), findsWidgets);
      expect(find.text('20 Oct - 04 Nov 2026'), findsOneWidget);
      expect(find.text('25 Oct 2026'), findsOneWidget);
      // Missing API fields are hidden (never shown as static labels/values)
      expect(find.text('Banner For'), findsNothing);
      expect(find.text('Target'), findsNothing);
      expect(find.text('Support Plan'), findsNothing);
      expect(find.text('Redirect Link'), findsNothing);
    });

    testWidgets('SupportSummaryScreen purchases via POST API on Wallet & opens Razorpay gateway then calls purchase API on Payment Gateway',
        (tester) async {
      final requestedUrls = <String>[];
      final postedBodies = <Map<String, dynamic>>[];
      final gatewayCalls = <Map<String, dynamic>>[];

      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          requestedUrls.add(url);
          if (url.contains('summary')) {
            return jsonEncode({
              'status': true,
              'data': {
                'planId': '6b12cff53b53e63345ac42f9',
                'planCode': 'PLAN-BASIC',
                'planName': 'Basic Support',
                'iconType': 'megaphone',
                'durationDays': 15,
                'durationLabel': '15 Days',
                'bannerRequestLimit': 1,
                'amount': 5000,
                'amountFormatted': '₹5,000',
                'paymentMethod': 'Wallet',
                'availableBalance': 2470,
                'hasSufficientBalance': false,
                'shortfall': 2530,
                'scheduledStatus': 'Upcoming',
                'willQueueAsUpcoming': true,
                'startDate': '2026-12-21T00:00:00.000Z',
                'endDate': '2027-01-05T00:00:00.000Z',
                'validFromFormatted': '21 Dec 2026',
                'validTillFormatted': '05 Jan 2027',
              },
            });
          }
          if (url.contains('my-supports')) {
            return jsonEncode({
              'status': true,
              'counts': {'all': 1, 'active': 1, 'upcoming': 0, 'expired': 0},
              'count': 1,
              'supports': [],
            });
          }
          return jsonEncode({
            'status': true,
            'role': 'ngo',
            'walletBalance': 2470,
            'plans': [
              {
                '_id': '6b12cff53b53e63345ac42f9',
                'planId': 'PLAN-BASIC',
                'name': 'Basic Support',
                'slug': 'basic',
                'amount': 5000,
                'durationDays': 15,
                'bannerRequestLimit': 1,
                'iconType': 'megaphone',
                'displayOrder': 1,
                'isActive': true,
                'durationLabel': '15 Days',
                'amountFormatted': '₹5,000',
              },
            ],
          });
        },
        postFetcher: (url, body) async {
          postedBodies.add(body);
          return jsonEncode({
            'status': true,
            'message':
                'Support Successful! Thank you for supporting our NGO. Your support has been activated.',
            'data': {
              'supportId': 'SUP-72490463',
              'transactionId': body['transactionId'] ?? 'NGO4672490441',
              'transactionIdDisplay': '#${body['transactionId'] ?? 'NGO4672490441'}',
              'userId': '6ad991a22e1cdf25909e31a9',
              'planId': '6b12cff53b53e63345ac42f9',
              'planCode': 'PLAN-BASIC',
              'planName': 'Basic Support',
              'amount': 5000,
              'amountPaidFormatted': '₹5,000',
              'durationDays': 15,
              'durationLabel': '15 Days',
              'totalRequestsAllowed': 1,
              'usedRequests': 0,
              'paymentMethod': body['paymentMethod'],
              'status': 'Active',
              'startDate': '2026-12-05T04:58:44.899Z',
              'endDate': '2026-12-20T04:58:44.899Z',
              'remainingWalletBalance': 0,
            },
          });
        },
      );

      final ctrl = Get.put(BannerSupportController(supportService: apiService));
      await ctrl.loadInitialData();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: SupportSummaryScreen(
            gatewayCheckoutLauncher: ({
              required amountInRupees,
              required description,
              required userEmail,
              required userPhone,
              required onSuccess,
              required onFailure,
            }) {
              gatewayCalls.add({
                'amount': amountInRupees,
                'description': description,
              });
              onSuccess('pay_rzp_123456');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify summary API called dynamically and all API fields displayed
      expect(
        requestedUrls.any(
          (u) => u.endsWith('/banner-support/summary?planId=6b12cff53b53e63345ac42f9'),
        ),
        isTrue,
      );
      expect(find.text('Basic Support'), findsOneWidget);
      expect(find.text('15 Days'), findsOneWidget);
      expect(find.text('21 Dec 2026 - 05 Jan 2027'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Queued as Upcoming (starts 21 Dec 2026)'), findsOneWidget);
      expect(find.text('Available Balance: ₹2,470'), findsOneWidget);
      expect(
        find.textContaining('Shortfall: ₹2,530'),
        findsOneWidget,
      );

      // Switch to Payment Gateway (wallet is 2470 < 5000)
      await tester.ensureVisible(find.text('Payment Gateway'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Payment Gateway'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Proceed to Payment'));
      await tester.pumpAndSettle();

      // Verify Razorpay checkout launched with plan amount and purchase API called after success
      expect(gatewayCalls.length, 1);
      expect(gatewayCalls.first['amount'], 5000);
      expect(postedBodies.length, 1);
      expect(postedBodies.first, {
        'planId': 'PLAN-BASIC',
        'paymentMethod': 'Online',
        'transactionId': 'pay_rzp_123456',
      });
      // Wallet balance must NOT be deducted when purchasing via Payment Gateway
      expect(ctrl.mockWalletBalance.value, 2470);

      // Navigated to Payment Success screen displaying API fields (no "(Demo)")
      expect(find.text('Transaction ID'), findsOneWidget);
      expect(find.text('Transaction ID (Demo)'), findsNothing);
      expect(find.text('#pay_rzp_123456'), findsOneWidget);
      expect(find.text('₹5,000'), findsOneWidget);
      expect(find.text('15 Days'), findsOneWidget);
    });

    testWidgets('SupportSummaryScreen shows error and Retry with no static fallback when summary API fails',
        (tester) async {
      final apiService = ApiBannerSupportService(
        getFetcher: (url) async {
          if (url.contains('summary')) {
            return jsonEncode({'status': false, 'message': 'Summary service offline'});
          }
          return jsonEncode({
            'status': true,
            'plans': [
              {
                '_id': '6b12cff53b53e63345ac42f9',
                'planId': 'PLAN-BASIC',
                'name': 'Static Fallback Should Not Show',
                'amount': 5000,
                'durationDays': 15,
                'bannerRequestLimit': 1,
                'isActive': true,
              },
            ],
          });
        },
      );

      final ctrl = Get.put(BannerSupportController(supportService: apiService));
      await ctrl.fetchPlansAndPromo();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const SupportSummaryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Summary service offline'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Static Fallback Should Not Show'), findsNothing);
    });

    testWidgets('CreateBannerRequestScreen selects active support dynamically, allows changing support, filters active campaigns, and submits via POST API',
        (tester) async {
      SharedPreferences.setMockInitialValues({'role': 'ngo', 'loginUserID': 'ngo_1'});
      final tempFile = File('${Directory.systemTemp.path}/banner_flow_test.png')
        ..writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      addTearDown(() {
        if (tempFile.existsSync()) tempFile.deleteSync();
      });

      Map<String, dynamic>? submittedPayload;

      final apiSupportService = ApiBannerSupportService(
        getFetcher: (url) async {
          if (url.contains('my-supports')) {
            return jsonEncode({
              'status': true,
              'counts': {'all': 3, 'active': 2, 'upcoming': 0, 'expired': 1},
              'count': 3,
              'supports': [
                {
                  '_id': 'sup_active_1',
                  'supportId': 'SUP-101',
                  'planName': 'Basic Support',
                  'amount': 5000,
                  'durationDays': 15,
                  'totalRequestsAllowed': 1,
                  'usedRequests': 0,
                  'remainingRequests': 1,
                  'status': 'Active',
                  'validTillFormatted': '15 Dec 2026',
                  'canCreateRequest': true,
                },
                {
                  '_id': 'sup_active_2',
                  'supportId': 'SUP-202',
                  'planName': 'Standard Support',
                  'amount': 8000,
                  'durationDays': 30,
                  'totalRequestsAllowed': 2,
                  'usedRequests': 0,
                  'remainingRequests': 2,
                  'status': 'Active',
                  'validTillFormatted': '30 Dec 2026',
                  'canCreateRequest': true,
                },
                {
                  '_id': 'sup_expired_3',
                  'supportId': 'SUP-303',
                  'planName': 'Expired Plan',
                  'amount': 5000,
                  'durationDays': 15,
                  'totalRequestsAllowed': 1,
                  'usedRequests': 0,
                  'remainingRequests': 1,
                  'status': 'Expired',
                  'validTillFormatted': '01 Jan 2025',
                  'canCreateRequest': false,
                },
              ],
            });
          }
          return jsonEncode({'status': true, 'plans': []});
        },
      );

      final apiRequestService = ApiBannerRequestService(
        imageUploader: (_) async =>
            'http://195.35.20.150:8000/uploads/banner_flow_uploaded.png',
        getFetcher: (url) async {
          if (url.contains('banner-support/locations')) {
            return jsonEncode({
              'status': true,
              'count': 6,
              'locations': [
                {
                  'id': 'home_top',
                  'label': 'Home Screen (Top Banner)',
                  'screen': 'home',
                },
                {
                  'id': 'campaigns_page',
                  'label': 'Campaigns Page',
                  'screen': 'campaigns',
                },
                {
                  'id': 'fundraisers_page',
                  'label': 'Fundraisers Page',
                  'screen': 'fundraisers',
                },
                {
                  'id': 'ngos_page',
                  'label': 'NGOs Page',
                  'screen': 'ngos',
                },
                {
                  'id': 'discover_page',
                  'label': 'Discover Page',
                  'screen': 'discover',
                },
                {
                  'id': 'profile_page',
                  'label': 'Profile Page',
                  'screen': 'profile',
                },
              ],
            });
          }
          if (url.contains('my-campaigns')) {
            return jsonEncode({
              'status': true,
              'myCampaigns': [
                {
                  '_id': 'camp_active_1',
                  'userId': 'ngo_1',
                  'title': 'Clean Water Initiative',
                  'goal': '240000',
                  'raised': '20000',
                  'status': 'Active',
                  'isActive': true,
                },
                {
                  '_id': 'camp_pending_2',
                  'userId': 'ngo_1',
                  'title': 'Ongoing Pending Drive',
                  'goal': '50000',
                  'raised': '10000',
                  'status': 'Pending',
                  'isActive': true,
                },
                {
                  '_id': 'camp_completed_3',
                  'userId': 'ngo_1',
                  'title': 'Completed Drive',
                  'goal': '50000',
                  'raised': '10000',
                  'status': 'Completed',
                  'isActive': true,
                },
                {
                  '_id': 'camp_goal_reached_4',
                  'userId': 'ngo_1',
                  'title': 'Goal Reached Drive',
                  'goal': '40000',
                  'raised': '40000',
                  'status': 'Active',
                  'isActive': true,
                },
              ],
            });
          }
          return jsonEncode({
            'status': true,
            'counts': {'all': 0, 'pending': 0, 'live': 0, 'rejected': 0, 'expired': 0},
            'count': 0,
            'requests': [],
          });
        },
        postFetcher: (url, body) async {
          submittedPayload = body;
          return jsonEncode({
            'status': true,
            'message': 'Submitted!',
            'data': {
              '_id': 'req_new_1',
              'requestId': 'BREQ-999111',
              'bannerFor': body['bannerFor'],
              'campaignTitle': 'Clean Water Initiative',
              'location': body['location'],
              'locationLabel': 'Home Screen (Top Banner)',
              'title': body['title'],
              'status': 'Pending Approval',
            },
          });
        },
      );

      final ctrl = Get.put(BannerRequestController(
        requestService: apiRequestService,
        supportService: apiSupportService,
      ));

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const CreateBannerRequestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // First active support auto-selected; Expired Plan never shown
      expect(find.text('Basic Support'), findsOneWidget);
      expect(find.text('Valid till: 15 Dec 2026'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);

      // Tap Change and pick Standard Support (sup_active_2)
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      expect(find.text('Expired Plan'), findsNothing);
      await tester.tap(find.text('Standard Support'));
      await tester.pumpAndSettle();

      expect(ctrl.selectedSupport.value?.id, 'sup_active_2');
      expect(find.text('Standard Support'), findsOneWidget);
      expect(find.text('Remaining Requests: 2 of 2'), findsOneWidget);

      // Select Campaign from SelectCampaignScreen (ongoing campaigns shown, completed/goal-reached excluded)
      await tester.tap(find.text('Choose a campaign'));
      await tester.pumpAndSettle();
      expect(find.text('Select Campaign'), findsOneWidget);
      expect(find.text('Clean Water Initiative'), findsOneWidget);
      expect(find.text('Ongoing Pending Drive'), findsOneWidget);
      expect(find.text('Completed Drive'), findsNothing);
      expect(find.text('Goal Reached Drive'), findsNothing);

      await tester.tap(find.text('Clean Water Initiative'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      expect(find.text('Clean Water Initiative'), findsOneWidget);
      expect(ctrl.selectedCampaign.value?.id, 'camp_active_1');

      // Select Home Screen (Top Banner) location
      await tester.tap(find.text('Choose banner location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home Screen (Top Banner)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      // Provide cropped banner image, title, and optional redirect link
      ctrl.croppedImageFile.value = tempFile;
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(TextFormField, 'Enter banner title'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter banner title'),
        'Clean Water Banner',
      );
      await tester.pumpAndSettle();

      // Submit banner request
      await tester.tap(find.text('Submit for Approval'));
      await tester.pumpAndSettle();

      expect(submittedPayload, {
        'supportId': 'sup_active_2',
        'bannerFor': 'Campaign',
        'campaignId': 'camp_active_1',
        'location': 'home_top',
        'imageUrl': 'http://195.35.20.150:8000/uploads/banner_flow_uploaded.png',
        'title': 'Clean Water Banner',
      });
      expect(find.text('Banner Request Submitted!'), findsOneWidget);
    });

    test('ApiBannerRequestService.fetchBannerLocations calls /banner-support/locations and parses id, label, and screen dynamically', () async {
      String? requestedUrl;
      final apiService = ApiBannerRequestService(
        getFetcher: (url) async {
          requestedUrl = url;
          return jsonEncode({
            'status': true,
            'count': 6,
            'locations': [
              {'id': 'home_top', 'label': 'Home Screen (Top Banner)', 'screen': 'home'},
              {'id': 'campaigns_page', 'label': 'Campaigns Page', 'screen': 'campaigns'},
              {'id': 'fundraisers_page', 'label': 'Fundraisers Page', 'screen': 'fundraisers'},
              {'id': 'ngos_page', 'label': 'NGOs Page', 'screen': 'ngos'},
              {'id': 'discover_page', 'label': 'Discover Page', 'screen': 'discover'},
              {'id': 'profile_page', 'label': 'Profile Page', 'screen': 'profile'},
            ],
          });
        },
      );

      final locs = await apiService.fetchBannerLocations();
      expect(requestedUrl, endsWith('/banner-support/locations'));
      expect(locs, hasLength(6));
      expect(locs.first.id, 'home_top');
      expect(locs.first.name, 'Home Screen (Top Banner)');
      expect(locs.first.iconKey, 'home');
      expect(locs.first.aspectRatio, 2.2);
      expect(locs.first.aspectRatioLabel, '11:5');
      expect(locs[1].id, 'campaigns_page');
      expect(locs[1].name, 'Campaigns Page');
      expect(locs[1].iconKey, 'campaigns');
      expect(locs[1].aspectRatioLabel, '16:9');
      expect(locs.last.id, 'profile_page');
      expect(locs.last.iconKey, 'profile');
    });

    testWidgets('SelectBannerLocationScreen loads dynamic API locations, handles retry, and confirms selection without changing UI',
        (tester) async {
      bool shouldFailLocations = true;
      final apiRequestService = ApiBannerRequestService(
        getFetcher: (url) async {
          if (url.contains('banner-support/locations')) {
            if (shouldFailLocations) {
              return jsonEncode({'status': false, 'message': 'Unable to fetch locations'});
            }
            return jsonEncode({
              'status': true,
              'count': 2,
              'locations': [
                {'id': 'home_top', 'label': 'Home Screen (Top Banner)', 'screen': 'home'},
                {'id': 'discover_page', 'label': 'Discover Page', 'screen': 'discover'},
              ],
            });
          }
          return jsonEncode({'status': true, 'requests': [], 'myCampaigns': []});
        },
      );

      final ctrl = Get.put(BannerRequestController(
        requestService: apiRequestService,
        supportService: MockBannerSupportService(),
      ));

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          home: const SelectBannerLocationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Initial calls failed -> error state with Retry button shown
      expect(find.text('Unable to fetch locations'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Tap Retry -> succeeds and renders BannerLocationTile widgets
      shouldFailLocations = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(BannerLocationTile), findsNWidgets(2));
      expect(find.text('Home Screen (Top Banner)'), findsOneWidget);
      expect(find.text('Discover Page'), findsOneWidget);

      await tester.tap(find.text('Discover Page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      expect(ctrl.selectedLocation.value?.id, 'discover_page');
      expect(ctrl.selectedLocation.value?.name, 'Discover Page');
      expect(ctrl.selectedLocation.value?.iconKey, 'discover');
    });
  });
}