import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:divine_foundation/Model/home_model.dart';
import 'package:divine_foundation/Model/screen_banner_model.dart';
import 'package:divine_foundation/Routes/my_routes.dart';
import 'package:divine_foundation/Utilities/banner_redirect_helper.dart';
import 'package:divine_foundation/Widget/banner_slider_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    BannerRedirectHelper.canLaunchOverride = null;
    BannerRedirectHelper.launchOverride = null;
    Get.reset();
  });

  group('HomeModel Banner Parsing', () {
    test('handles empty, null, and missing banners safely', () {
      final emptyData = HomeData.fromJson(<String, dynamic>{});
      expect(emptyData.banners, isEmpty);

      final nullBanners = HomeData.fromJson(<String, dynamic>{'banners': null});
      expect(nullBanners.banners, isEmpty);
    });

    test('parses multiple banners and filters null or invalid items', () {
      final data = HomeData.fromJson(<String, dynamic>{
        'banners': [
          {
            'bannerId': 'b1',
            'title': 'Banner One',
            'imageUrl': 'https://example.com/1.png',
            'linkUrl': '/donate',
          },
          null,
          'invalid-entry',
          {
            '_id': 'b2',
            'title': 'Banner Two',
            'mediaUrl': 'https://example.com/2.png',
            'redirectLink': 'https://example.com',
          },
          {
            'id': 'b3',
            'title': 'Banner Three',
            'bannerImage': 'https://example.com/3.png',
            'targetRoute': '/campaigns',
          },
        ],
      });

      expect(data.banners, hasLength(3));
      expect(data.banners![0].bannerId, 'b1');
      expect(data.banners![0].imageUrl, 'https://example.com/1.png');
      expect(data.banners![0].linkUrl, '/donate');

      expect(data.banners![1].bannerId, 'b2');
      expect(data.banners![1].imageUrl, 'https://example.com/2.png');
      expect(data.banners![1].linkUrl, 'https://example.com');

      expect(data.banners![2].bannerId, 'b3');
      expect(data.banners![2].imageUrl, 'https://example.com/3.png');
      expect(data.banners![2].linkUrl, '/campaigns');
    });

    test('falls back to singular banner object when banners list is absent', () {
      final data = HomeData.fromJson(<String, dynamic>{
        'banner': {
          'id': 'single-1',
          'title': 'Single Banner',
          'image': 'https://example.com/single.png',
        },
      });

      expect(data.banners, hasLength(1));
      expect(data.banners!.first.bannerId, 'single-1');
      expect(data.banners!.first.imageUrl, 'https://example.com/single.png');
    });
  });

  group('ScreenBannerModel Parsing', () {
    test('parses top list and prepends distinct topBanner without dropping others', () {
      final model = ScreenBannerModel.fromJson(<String, dynamic>{
        'topBanner': {
          '_id': 'top-0',
          'title': 'Lead Banner',
          'imageUrl': 'https://example.com/lead.png',
        },
        'top': [
          {
            '_id': 'top-0',
            'title': 'Lead Banner Duplicate',
            'imageUrl': 'https://example.com/lead.png',
          },
          {
            '_id': 'top-1',
            'title': 'Second Banner',
            'imageUrl': 'https://example.com/second.png',
          },
          {
            '_id': 'top-2',
            'title': 'Third Banner',
            'imageUrl': 'https://example.com/third.png',
          },
        ],
      });

      expect(model.top, hasLength(3));
      expect(model.top!.map((e) => e.id).toList(), ['top-0', 'top-1', 'top-2']);
    });

    test('falls back to banners array when top array is absent', () {
      final model = ScreenBannerModel.fromJson(<String, dynamic>{
        'data': {
          'banners': [
            {
              'bannerId': 'b-1',
              'title': 'Data Banner 1',
              'imageUrl': 'https://example.com/d1.png',
            },
            {
              'bannerId': 'b-2',
              'title': 'Data Banner 2',
              'imageUrl': 'https://example.com/d2.png',
            },
          ],
        },
      });

      expect(model.top, hasLength(2));
      expect(model.top![0].bannerId, 'b-1');
      expect(model.top![1].bannerId, 'b-2');
    });
  });

  group('BannerSliderWidget Carousel Behavior', () {
    List<BannerItem> makeBanners(int count) {
      return List.generate(
        count,
        (index) => BannerItem(
          id: 'id-$index',
          bannerId: 'banner-$index',
          title: 'Banner $index',
          mediaType: 'image',
          mediaUrl: 'https://example.com/banner_$index.png',
          imageUrl: 'https://example.com/banner_$index.png',
        ),
      );
    }

    int currentPageOf(WidgetTester tester) {
      final pageView = tester.widget<PageView>(find.byType(PageView));
      return (pageView.controller?.page ?? 0).round();
    }

    testWidgets('renders SizedBox.shrink without PageView when banners list is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: BannerSliderWidget(banners: []),
          ),
        ),
      );

      expect(find.byType(PageView), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('does not auto-scroll when only one banner is present', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: BannerSliderWidget(banners: makeBanners(1)),
          ),
        ),
      );

      expect(find.byType(PageView), findsOneWidget);
      expect(currentPageOf(tester), 0);

      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 500));
      expect(currentPageOf(tester), 0);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      'auto-scrolls every 3 seconds, loops from last to first, and continues after manual swipe',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                child: BannerSliderWidget(banners: makeBanners(3)),
              ),
            ),
          ),
        );

        expect(currentPageOf(tester), 0);

        // First auto-scroll tick: 0 -> 1
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 500));
        expect(currentPageOf(tester), 1);

        // Second auto-scroll tick: 1 -> 2
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 500));
        expect(currentPageOf(tester), 2);

        // Wrap-around tick: 2 -> 0
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 600));
        expect(currentPageOf(tester), 0);

        // Manual swipe left: 0 -> 1
        await tester.drag(find.byType(PageView), const Offset(-350, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(currentPageOf(tester), 1);

        // Timer reset on manual swipe: still keeps auto-scrolling after 3s (1 -> 2)
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 500));
        expect(currentPageOf(tester), 2);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('updates timer cleanly when banners change across rebuilds', (
      WidgetTester tester,
    ) async {
      // Start with 1 banner (no auto-scroll)
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: BannerSliderWidget(banners: makeBanners(1)),
            ),
          ),
        ),
      );
      expect(currentPageOf(tester), 0);

      // Refresh with 2 banners -> auto-scroll starts
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: BannerSliderWidget(banners: makeBanners(2)),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 500));
      expect(currentPageOf(tester), 1);

      // Refresh back to 1 banner -> auto-scroll stops cleanly with no leaked timers
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: BannerSliderWidget(banners: makeBanners(1)),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 500));
      expect(currentPageOf(tester), 0);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Banner Click Redirect Behavior', () {
    test('BannerItem & HomeBanner prioritize valid redirect URLs and handle empty values safely', () {
      final homeBanner = HomeBanner.fromJson(<String, dynamic>{
        '_id': 'hb_1',
        'title': 'Partner Link',
        'imageUrl': 'https://example.com/banner.png',
        'linkUrl': 'https://partner.example.org/campaigns/1',
        'targetRoute': '/campaigns',
      });
      expect(homeBanner.linkUrl, 'https://partner.example.org/campaigns/1');

      final fallbackHomeBanner = HomeBanner.fromJson(<String, dynamic>{
        '_id': 'hb_2',
        'title': 'Internal Campaign',
        'imageUrl': 'https://example.com/banner2.png',
        'linkUrl': '',
        'targetRoute': '/campaigns',
      });
      expect(fallbackHomeBanner.linkUrl, '/campaigns');

      final linkBannerItem = BannerItem.fromJson(<String, dynamic>{
        '_id': 'bi_1',
        'title': 'External Offer',
        'imageUrl': 'https://example.com/offer.png',
        'redirectLink': 'https://offer.example.com/donate',
        'targetRoute': '/campaigns',
      });
      expect(linkBannerItem.linkUrl, 'https://offer.example.com/donate');
      expect(linkBannerItem.effectiveTarget, 'https://offer.example.com/donate');

      final internalBannerItem = BannerItem.fromJson(<String, dynamic>{
        '_id': 'bi_2',
        'title': 'Legacy Campaign Banner',
        'imageUrl': 'https://example.com/internal.png',
        'linkUrl': '',
        'targetRoute': '/campaigns/123',
      });
      expect(internalBannerItem.effectiveTarget, '/campaigns/123');
    });

    test('BannerRedirectHelper opens valid external URLs, normalizes domain links, and handles invalid/empty links gracefully', () async {
      final launchedUris = <Uri>[];
      BannerRedirectHelper.canLaunchOverride = (_) async => true;
      BannerRedirectHelper.launchOverride = (uri) async {
        launchedUris.add(uri);
        return true;
      };

      // Valid https URL (even with /campaigns path) opens externally
      expect(
        await BannerRedirectHelper.handleBannerTap('https://partner.org/campaigns/water'),
        isTrue,
      );
      expect(launchedUris.last.toString(), 'https://partner.org/campaigns/water');

      // Valid http URL
      expect(
        await BannerRedirectHelper.handleBannerTap('http://example.org/support'),
        isTrue,
      );
      expect(launchedUris.last.toString(), 'http://example.org/support');

      // Schemeless domain normalized safely
      expect(
        await BannerRedirectHelper.handleBannerTap('www.example.com'),
        isTrue,
      );
      expect(launchedUris.last.toString(), 'https://www.example.com');

      final launchCountBeforeInvalid = launchedUris.length;

      // Null / empty / invalid / unsupported URLs never launch or crash
      expect(await BannerRedirectHelper.handleBannerTap(null), isFalse);
      expect(await BannerRedirectHelper.handleBannerTap(''), isFalse);
      expect(await BannerRedirectHelper.handleBannerTap('   '), isFalse);
      expect(await BannerRedirectHelper.handleBannerTap('not a valid url'), isFalse);
      expect(await BannerRedirectHelper.handleBannerTap('http://'), isFalse);
      expect(await BannerRedirectHelper.handleBannerTap('ftp://files.example.com'), isFalse);
      expect(launchedUris.length, launchCountBeforeInvalid);

      // Device cannot launch URL -> graceful false without crash
      BannerRedirectHelper.canLaunchOverride = (_) async => false;
      expect(
        await BannerRedirectHelper.handleBannerTap('https://example.com'),
        isFalse,
      );

      // Launcher throws unexpected exception -> graceful false without crash
      BannerRedirectHelper.canLaunchOverride = (_) async => true;
      BannerRedirectHelper.launchOverride = (_) async => throw Exception('Platform failure');
      expect(
        await BannerRedirectHelper.handleBannerTap('https://example.com'),
        isFalse,
      );
    });

    testWidgets(
      'tapping multiple banners opens each banner URL externally while empty URLs do not crash and auto-scroll works',
      (WidgetTester tester) async {
        final launchedUris = <Uri>[];
        BannerRedirectHelper.canLaunchOverride = (_) async => true;
        BannerRedirectHelper.launchOverride = (uri) async {
          launchedUris.add(uri);
          return true;
        };

        final banners = [
          BannerItem(
            id: 'b_a',
            bannerId: 'BNR-A',
            title: 'Banner A',
            imageUrl: 'https://example.com/a.png',
            linkUrl: 'https://alpha.example.org',
          ),
          BannerItem(
            id: 'b_b',
            bannerId: 'BNR-B',
            title: 'Banner B',
            imageUrl: 'https://example.com/b.png',
            linkUrl: 'https://beta.example.com/campaign',
          ),
          BannerItem(
            id: 'b_c',
            bannerId: 'BNR-C',
            title: 'Banner C Empty',
            imageUrl: 'https://example.com/c.png',
            linkUrl: '',
          ),
          BannerItem(
            id: 'b_d',
            bannerId: 'BNR-D',
            title: 'Banner D Internal',
            imageUrl: 'https://example.com/d.png',
            targetRoute: '/campaigns/123',
          ),
        ];

        await tester.pumpWidget(
          GetMaterialApp(
            getPages: [
              GetPage(
                name: MyRouters.ongoingCampaignScreen,
                page: () => const Scaffold(body: Text('Ongoing Campaigns Target')),
              ),
            ],
            home: Scaffold(
              body: SizedBox(
                width: 400,
                child: BannerSliderWidget(banners: banners),
              ),
            ),
          ),
        );

        // Tap Banner A -> launches Banner A's URL
        await tester.tap(find.byType(PageView));
        await tester.pump();
        expect(launchedUris.map((e) => e.toString()).toList(), [
          'https://alpha.example.org',
        ]);

        // Auto-scroll after 3s -> Banner B
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 500));

        // Tap Banner B -> launches Banner B's URL
        await tester.tap(find.byType(PageView));
        await tester.pump();
        expect(launchedUris.map((e) => e.toString()).toList(), [
          'https://alpha.example.org',
          'https://beta.example.com/campaign',
        ]);

        // Swipe to Banner C (empty URL) -> tap safely does nothing
        await tester.drag(find.byType(PageView), const Offset(-380, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.byType(PageView));
        await tester.pump();
        expect(launchedUris.length, 2);

        // Swipe to Banner D (internal route) -> preserves internal navigation
        await tester.drag(find.byType(PageView), const Offset(-380, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.byType(PageView));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Ongoing Campaigns Target'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}
