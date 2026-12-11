import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:divine_foundation/Controller/profile_controller.dart';
import 'package:divine_foundation/Model/support_settings_model.dart';
import 'package:divine_foundation/Routes/my_routes.dart';
import 'package:divine_foundation/Screens/profile/help_support_screen.dart';
import 'package:divine_foundation/Utilities/api_constant.dart';
import 'package:divine_foundation/Utilities/app_string.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  Map<String, dynamic> buildSampleResponse() => {
        'status': true,
        'data': {
          '_id': '6aead6a436e26699baeb25a8',
          'key': 'global_support_settings',
          'helplinePhone': '+91 9876543210',
          'supportEmail': 'support@divinenakshatra.org',
          'whatsappNumber': '+91 9876543210',
          'operatingHours': 'Monday to Saturday, 9:00 AM - 7:00 PM IST',
          'officeAddress':
              'Divine Nakshatra Foundation, 108 Sacred Way, Spiritual Complex, New Delhi - 110001, India',
          'escalationNote':
              'For urgent medical or emergency donor assistance, helpline ticketing is monitored 24/7.',
          'faqs': [
            {
              'id': 'FAQ-03',
              'question': 'Can corporate entities make CSR contributions?',
              'answer':
                  'Yes, registered companies can make direct CSR contributions with full MCA compliance documentation and impact utilization reports.',
              'category': 'Corporate & CSR',
              'order': 3,
              'isActive': true,
              '_id': '6aead6a436e26699baeb25ab',
            },
            {
              'id': 'FAQ-01',
              'question': 'How do I receive my 80G tax exemption receipt?',
              'answer':
                  'Your official 80G tax exemption receipt is instantly generated and emailed upon successful donation. You can also download it anytime from the Daan Receipts section in your profile.',
              'category': 'Tax & Receipts',
              'order': 1,
              'isActive': true,
              '_id': '6aead6a436e26699baeb25a9',
            },
            {
              'id': 'FAQ-INACTIVE',
              'question': 'Hidden inactive FAQ question',
              'answer': 'Should not be shown when inactive.',
              'category': 'General',
              'order': 2,
              'isActive': false,
            },
          ],
        },
      };

  test('SupportSettingsModel parses active sorted FAQs and metadata cleanly', () {
    final model = SupportSettingsModel.fromJson(buildSampleResponse());
    expect(model.status, isTrue);
    expect(model.data, isNotNull);
    expect(model.data!.supportEmail, 'support@divinenakshatra.org');

    final activeFaqs = model.data!.activeSortedFaqs;
    expect(activeFaqs, hasLength(2));
    expect(activeFaqs[0].id, 'FAQ-01');
    expect(activeFaqs[1].id, 'FAQ-03');
  });

  testWidgets(
    'HelpSupportScreen fetches support-settings FAQs, retries on error, toggles answers, and filters via search',
    (WidgetTester tester) async {
      final requestedUrls = <String>[];
      var failOnce = true;

      Get.put(
        ProfileController(
          supportSettingsFetcher: (url) async {
            requestedUrls.add(url);
            if (failOnce) {
              failOnce = false;
              return {'status': false, 'message': 'Temporary FAQ fetch failure'};
            }
            return buildSampleResponse();
          },
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const HelpSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(requestedUrls, [ApiUrls.supportSettingsUrl]);
      expect(find.text('Temporary FAQ fetch failure'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      // Old hardcoded static FAQs are never displayed
      expect(find.text('Is there a free trial available?'), findsNothing);

      // Tap Retry -> loads dynamic FAQs from API response
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(requestedUrls.length, 2);
      expect(
        find.text('How do I receive my 80G tax exemption receipt?'),
        findsOneWidget,
      );
      expect(
        find.text('Can corporate entities make CSR contributions?'),
        findsOneWidget,
      );
      expect(find.text('Hidden inactive FAQ question'), findsNothing);

      // First FAQ starts expanded; third FAQ starts collapsed
      expect(
        find.textContaining('official 80G tax exemption receipt'),
        findsOneWidget,
      );
      expect(
        find.textContaining('direct CSR contributions'),
        findsNothing,
      );

      // Expand second FAQ (scroll clear of the pinned bottom tickets container)
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester
          .tap(find.text('Can corporate entities make CSR contributions?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('direct CSR contributions'), findsOneWidget);

      // Search filters dynamically
      await tester.enterText(find.byType(TextField).first, 'CSR');
      await tester.pumpAndSettle();
      expect(
        find.text('Can corporate entities make CSR contributions?'),
        findsOneWidget,
      );
      expect(
        find.text('How do I receive my 80G tax exemption receipt?'),
        findsNothing,
      );

      // Non-matching search shows empty message
      await tester.enterText(find.byType(TextField).first, 'zzzzzz');
      await tester.pumpAndSettle();
      expect(find.text('No questions found.'), findsOneWidget);
    },
  );

  testWidgets(
    'HelpSupportScreen Support Desk Config appears above All Questions, starts collapsed, toggles all 6 API fields, and hides null/empty fields',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final requestedUrls = <String>[];
      Get.put(
        ProfileController(
          supportSettingsFetcher: (url) async {
            requestedUrls.add(url);
            return buildSampleResponse();
          },
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const HelpSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(requestedUrls, [ApiUrls.supportSettingsUrl]);
      expect(find.text('Support Desk Config'), findsOneWidget);
      expect(find.text('All Questions'), findsOneWidget);

      // Positioned immediately above All Questions
      final configY = tester.getTopLeft(find.text('Support Desk Config')).dy;
      final questionsY = tester.getTopLeft(find.text('All Questions')).dy;
      expect(configY, lessThan(questionsY));

      // Collapsed initially -> details hidden
      expect(find.text('Helpline Phone'), findsNothing);
      expect(find.text('Support Email'), findsNothing);
      expect(find.text('WhatsApp Number'), findsNothing);
      expect(find.text('Operating Hours'), findsNothing);
      expect(find.text('Office Address'), findsNothing);
      expect(find.text('Emergency & Escalation Support'), findsNothing);
      expect(find.text('support@divinenakshatra.org'), findsNothing);

      // Expand -> verify staggered animation transitions & all 6 API fields without additional API call
      await tester.tap(find.text('Support Desk Config'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final configCard = find
          .ancestor(
            of: find.text('Support Desk Config'),
            matching: find.byType(Container),
          )
          .first;
      expect(
        find.descendant(of: configCard, matching: find.byType(SizeTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: configCard, matching: find.byType(ScaleTransition)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: configCard,
          matching: find.byType(RotationTransition),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: configCard, matching: find.byType(SlideTransition)),
        findsNWidgets(6),
      );
      await tester.pumpAndSettle();
      expect(requestedUrls, hasLength(1));

      expect(find.text('Helpline Phone'), findsOneWidget);
      expect(find.text('Support Email'), findsOneWidget);
      expect(find.text('WhatsApp Number'), findsOneWidget);
      expect(find.text('Operating Hours'), findsOneWidget);
      expect(find.text('Office Address'), findsOneWidget);
      expect(find.text('Emergency & Escalation Support'), findsOneWidget);
      expect(find.text('+91 9876543210'), findsNWidgets(2));
      expect(find.text('support@divinenakshatra.org'), findsOneWidget);
      expect(
        find.text('Monday to Saturday, 9:00 AM - 7:00 PM IST'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Divine Nakshatra Foundation, 108 Sacred Way, Spiritual Complex, New Delhi - 110001, India',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'For urgent medical or emergency donor assistance, helpline ticketing is monitored 24/7.',
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text('Emergency & Escalation Support')).dy,
        greaterThan(tester.getTopLeft(find.text('Office Address')).dy),
      );

      // Tap again -> collapses smoothly; rapid tap mid-collapse reverses cleanly back open, then final tap collapses
      await tester.tap(find.text('Support Desk Config'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.text('Support Desk Config'));
      await tester.pumpAndSettle();
      expect(find.text('Helpline Phone'), findsOneWidget);

      await tester.tap(find.text('Support Desk Config'));
      await tester.pumpAndSettle();
      expect(find.text('Helpline Phone'), findsNothing);
      expect(find.text('support@divinenakshatra.org'), findsNothing);
    },
  );

  testWidgets(
    'HelpSupportScreen Support Desk Config skips null or empty fields safely',
    (WidgetTester tester) async {
      Get.put(
        ProfileController(
          supportSettingsFetcher: (_) async => {
            'status': true,
            'data': {
              'helplinePhone': '+91 9000011111',
              'supportEmail': null,
              'whatsappNumber': '',
              'operatingHours': 'null',
              'officeAddress': '123 Peace Road',
              'escalationNote': '   ',
              'faqs': [],
            },
          },
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const HelpSupportScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Support Desk Config'));
      await tester.pumpAndSettle();

      expect(find.text('Helpline Phone'), findsOneWidget);
      expect(find.text('+91 9000011111'), findsOneWidget);
      expect(find.text('Office Address'), findsOneWidget);
      expect(find.text('123 Peace Road'), findsOneWidget);
      expect(find.text('Support Email'), findsNothing);
      expect(find.text('WhatsApp Number'), findsNothing);
      expect(find.text('Operating Hours'), findsNothing);
      expect(find.text('Emergency & Escalation Support'), findsNothing);
      expect(find.text('null'), findsNothing);
    },
  );
}
