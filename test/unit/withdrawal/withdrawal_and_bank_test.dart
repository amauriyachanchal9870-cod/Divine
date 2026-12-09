import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:divine_foundation/Controller/my_campaigns_controller.dart';
import 'package:divine_foundation/Controller/ngo_dashboard_controller.dart';
import 'package:divine_foundation/Model/campaign_details_model.dart';
import 'package:divine_foundation/Model/my_campaigns_model.dart';
import 'package:divine_foundation/Model/ngo_dashboard_model.dart';
import 'package:divine_foundation/Routes/my_routes.dart';
import 'package:divine_foundation/Screens/profile/my_campaigns_screen.dart';
import 'package:divine_foundation/Screens/profile/ngo_dashboard_screen.dart';
import 'package:divine_foundation/Screens/profile/profile_screen.dart';
import 'package:divine_foundation/Utilities/app_string.dart';
import 'package:divine_foundation/modules/bank_account/controllers/bank_account_controller.dart';
import 'package:divine_foundation/modules/bank_account/models/bank_account_model.dart';
import 'package:divine_foundation/modules/bank_account/repositories/bank_account_repository.dart';
import 'package:divine_foundation/modules/bank_account/views/add_bank_account_screen.dart';
import 'package:divine_foundation/modules/bank_account/views/bank_account_screen.dart';
import 'package:divine_foundation/modules/bank_account/widgets/bank_account_card.dart';
import 'package:divine_foundation/modules/withdrawal/controllers/withdrawal_controller.dart';
import 'package:divine_foundation/modules/withdrawal/models/withdrawal_request_model.dart';
import 'package:divine_foundation/modules/withdrawal/repositories/withdrawal_repository.dart';
import 'package:divine_foundation/modules/withdrawal/views/campaign_withdrawal_request_screen.dart';
import 'package:divine_foundation/modules/withdrawal/views/request_withdrawal_screen.dart';
import 'package:divine_foundation/modules/withdrawal/views/withdrawal_details_screen.dart';
import 'package:divine_foundation/modules/withdrawal/views/withdrawal_requests_screen.dart';
import 'package:divine_foundation/modules/withdrawal/views/withdrawal_submitted_screen.dart';
import 'package:divine_foundation/modules/withdrawal/widgets/withdrawal_bank_details_section.dart';
import 'package:divine_foundation/modules/withdrawal/widgets/withdrawal_rejection_reason_card.dart';
import 'package:divine_foundation/modules/withdrawal/widgets/withdrawal_status_card.dart';

class _StubMyCampaignsController extends MyCampaignsController {
  @override
  Future<void> fetchMyCampaigns({bool forceRefresh = false}) async {}

  @override
  Future<void> fetchCampaignCategories({bool forceRefresh = false}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Get.reset();
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({'role': 'ngo', 'loginUserID': 'ngo_1'});
  });

  tearDown(() {
    Get.reset();
  });

  group('BankAccountController & Repository', () {
    test('loads default verified HDFC bank account and validates form inputs', () async {
      final ctrl = BankAccountController(repository: MockBankAccountRepository());
      await ctrl.loadBankAccounts();

      expect(ctrl.bankAccounts, hasLength(1));
      expect(ctrl.selectedBankAccount.value?.bankName, 'HDFC Bank');
      expect(ctrl.selectedBankAccount.value?.cardMaskedNumber, 'XXXX XXXX 4821');
      expect(ctrl.selectedBankAccount.value?.isVerified, isTrue);

      // Validations
      expect(ctrl.validateAccountHolderName(''), isNotNull);
      expect(ctrl.validateAccountHolderName('Divine Care Foundation'), isNull);
      expect(ctrl.validateBankName(''), isNotNull);
      expect(ctrl.validateBankName('SBI'), isNull);
      expect(ctrl.validateAccountNumber('12345'), isNotNull);
      expect(ctrl.validateAccountNumber('50200012344821'), isNull);
      expect(
        ctrl.validateConfirmAccountNumber('50200012340000', '50200012344821'),
        isNotNull,
      );
      expect(
        ctrl.validateConfirmAccountNumber('50200012344821', '50200012344821'),
        isNull,
      );
      expect(ctrl.validateIfscCode('INVALID'), isNotNull);
      expect(ctrl.validateIfscCode('hdfc0001234'), isNull);
    });

    test('add, edit, select single verified account, and delete bank accounts', () async {
      final repo = MockBankAccountRepository();
      final ctrl = BankAccountController(repository: repo);
      await ctrl.loadBankAccounts();

      // Add pending account
      final added = await ctrl.addBankAccount(
        accountHolderName: 'Divine Seva Trust',
        bankName: 'ICICI Bank',
        accountNumber: '123456789012',
        ifscCode: 'icic0001234',
        accountType: BankAccountType.savings,
      );
      expect(added, isTrue);
      expect(ctrl.bankAccounts, hasLength(2));
      final second = ctrl.bankAccounts.last;
      expect(second.ifscCode, 'ICIC0001234');
      expect(second.verificationStatus, BankVerificationStatus.pending);

      // Unverified account cannot be selected
      expect(await ctrl.selectBankAccount(second), isFalse);
      expect(ctrl.selectedBankAccount.value?.id, 'bank_1');

      // Update newly added account
      final edited = await ctrl.updateBankAccount(
        existing: second,
        accountHolderName: 'Divine Seva Updated',
        bankName: 'Axis Bank',
        accountNumber: '987654321098',
        ifscCode: 'UTIB0001234',
        accountType: BankAccountType.current,
      );
      expect(edited, isTrue);
      expect(ctrl.bankAccounts.last.bankName, 'Axis Bank');
      expect(ctrl.bankAccounts.last.cardMaskedNumber, 'XXXX XXXX 1098');

      // Delete second account
      final deleted = await ctrl.deleteBankAccount(ctrl.bankAccounts.last.id);
      expect(deleted, isTrue);
      expect(ctrl.bankAccounts, hasLength(1));
    });
  });

  group('WithdrawalController & Repository', () {
    test('loads balance, filters All/Pending/Approved/Rejected, and submits valid request', () async {
      final bankCtrl = BankAccountController(repository: MockBankAccountRepository());
      await bankCtrl.loadBankAccounts();
      final withdrawalCtrl = WithdrawalController(
        withdrawalRepository: MockWithdrawalRepository(),
        bankController: bankCtrl,
      );
      await withdrawalCtrl.loadInitialData();

      expect(withdrawalCtrl.availableBalance.value, 49495.0);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.all), 4);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.pending), 2);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.approved), 1);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.rejected), 1);

      await withdrawalCtrl.setFilter(WithdrawalFilterTabType.rejected);
      expect(withdrawalCtrl.filteredRequests, hasLength(1));
      expect(withdrawalCtrl.filteredRequests.first.requestId, 'WD-1022');

      await withdrawalCtrl.setFilter(WithdrawalFilterTabType.approved);
      expect(withdrawalCtrl.filteredRequests, hasLength(1));
      expect(withdrawalCtrl.filteredRequests.first.requestId, 'WD-1023');

      await withdrawalCtrl.setFilter(WithdrawalFilterTabType.all);

      // Validations
      expect(withdrawalCtrl.validateAmount(''), isNotNull);
      expect(withdrawalCtrl.validateAmount('500'), isNotNull); // < min 1000
      expect(withdrawalCtrl.validateAmount('60000'), isNotNull); // > available 49495
      expect(withdrawalCtrl.validateAmount('5000'), isNull);

      // Submit valid request
      withdrawalCtrl.amountController.text = '10000';
      withdrawalCtrl.noteController.text = 'Urgent disbursement';
      final ok = await withdrawalCtrl.submitWithdrawalRequest();
      expect(ok, isTrue);
      expect(withdrawalCtrl.lastSubmittedRequest.value?.amount, 10000);
      expect(withdrawalCtrl.lastSubmittedRequest.value?.status, WithdrawalStatus.pending);
      expect(withdrawalCtrl.availableBalance.value, 39495.0);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.all), 5);
      expect(withdrawalCtrl.countForTab(WithdrawalFilterTabType.pending), 3);
      // Previously rejected request remains intact
      expect(
        withdrawalCtrl.requests.any(
          (r) => r.requestId == 'WD-1022' && r.status == WithdrawalStatus.rejected,
        ),
        isTrue,
      );
    });
  });

  group('UI & Navigation Verification', () {
    testWidgets('NgoDashboardScreen shows 3 KPIs in one row and 4 Quick Actions', (
      WidgetTester tester,
    ) async {
      final dashCtrl = NgoDashboardController();
      final mockBankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      Get.put(
        WithdrawalController(
          withdrawalRepository: MockWithdrawalRepository(),
          bankController: mockBankCtrl,
        ),
      );
      dashCtrl.dashboardData.value = NgoDashboardModel(
        status: true,
        summary: NgoSummary(
          totalDonationsReceived: 52100,
          formattedTotalDonations: '₹52,100',
          totalDonationCount: 12,
          totalDonorsCount: 6,
          campaignDonationsTotal: 49495,
          danDonationsTotal: 2605,
          activeCampaignsCount: 5,
          totalCampaignsCount: 8,
        ),
      );
      Get.put(dashCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const NgoDashboardScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('Total Campaigns'), findsOneWidget);
      expect(find.text('Active Campaigns'), findsOneWidget);
      expect(find.text('Donation Total'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Create\nCampaign'), findsOneWidget);
      expect(find.text('My\nCampaigns'), findsOneWidget);
      expect(find.text('Request\nWithdrawal'), findsOneWidget);
      expect(find.text('Withdrawal\nRequests'), findsOneWidget);

      // Verify all 3 KPI titles share roughly the same vertical top coordinate (one row)
      final totalCampaignsY = tester.getTopLeft(find.text('Total Campaigns')).dy;
      final activeCampaignsY = tester.getTopLeft(find.text('Active Campaigns')).dy;
      final donationTotalY = tester.getTopLeft(find.text('Donation Total')).dy;
      expect((totalCampaignsY - activeCampaignsY).abs(), lessThan(4.0));
      expect((activeCampaignsY - donationTotalY).abs(), lessThan(4.0));

      // Verify tapping Request Withdrawal navigates to RequestWithdrawalScreen
      await tester.tap(find.text('Request\nWithdrawal'));
      await tester.pumpAndSettle();
      expect(find.byType(RequestWithdrawalScreen), findsOneWidget);
    });

    testWidgets('ProfileScreen shows Bank Account and Withdrawal Requests options', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const ProfileScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('Bank Account'), findsOneWidget);
      expect(find.text('Withdrawal Requests'), findsOneWidget);
    });

    testWidgets('RequestWithdrawalScreen fills Max, tracks 0/500 note counter, and submits to WithdrawalSubmittedScreen', (
      WidgetTester tester,
    ) async {
      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      await bankCtrl.loadBankAccounts();
      final withdrawalCtrl = Get.put(
        WithdrawalController(
          withdrawalRepository: MockWithdrawalRepository(),
          bankController: bankCtrl,
        ),
      );
      await withdrawalCtrl.loadInitialData();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const RequestWithdrawalScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹49,495'), findsOneWidget);
      expect(find.text('HDFC Bank'), findsOneWidget);
      expect(find.text('0/500'), findsOneWidget);

      await tester.tap(find.text('Max'));
      await tester.pump();
      expect(withdrawalCtrl.amountController.text, '49495');

      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'e.g. Please process the withdrawal at the earliest.',
        ),
        'Monthly payout',
      );
      await tester.pump();
      expect(find.text('14/500'), findsOneWidget);

      await tester.tap(find.text('Submit Withdrawal Request'));
      await tester.pumpAndSettle();

      expect(find.byType(WithdrawalSubmittedScreen), findsOneWidget);
      expect(find.text('Withdrawal Request Submitted'), findsOneWidget);
      expect(find.text('WD-1025'), findsOneWidget);
      expect(find.text('Back to Dashboard'), findsOneWidget);
    });

    testWidgets('WithdrawalRequestsScreen filters requests and opens single dynamic WithdrawalDetailsScreen across Pending, Approved, Rejected', (
      WidgetTester tester,
    ) async {
      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      await bankCtrl.loadBankAccounts();
      final withdrawalCtrl = Get.put(
        WithdrawalController(
          withdrawalRepository: MockWithdrawalRepository(),
          bankController: bankCtrl,
        ),
      );
      await withdrawalCtrl.loadInitialData();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const WithdrawalRequestsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All (4)'), findsOneWidget);
      expect(find.text('Pending (2)'), findsOneWidget);
      expect(find.text('Approved (1)'), findsOneWidget);
      expect(find.text('Rejected (1)'), findsOneWidget);

      // 1) Open Pending details
      await tester.tap(find.text('WD-1024'));
      await tester.pumpAndSettle();
      expect(find.byType(WithdrawalDetailsScreen), findsOneWidget);
      expect(find.byType(WithdrawalStatusCard), findsOneWidget);
      expect(
        find.text('Your request is under review by Admin.'),
        findsOneWidget,
      );
      expect(find.byType(WithdrawalBankDetailsSection), findsOneWidget);
      // Expand Bank Details
      await tester.tap(find.text('Bank Details'));
      await tester.pump();
      expect(find.text('HDFC0001234'), findsOneWidget);

      // Go back to list & open Approved details
      Get.back();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approved (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WD-1023'));
      await tester.pumpAndSettle();
      expect(find.text('Approved On'), findsOneWidget);
      expect(
        find.textContaining('2-5 working days'),
        findsOneWidget,
      );

      // Go back to list & open Rejected details
      Get.back();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WD-1022'));
      await tester.pumpAndSettle();
      expect(find.byType(WithdrawalRejectionReasonCard), findsOneWidget);
      expect(
        find.textContaining('Bank account details mismatch'),
        findsOneWidget,
      );
      expect(find.text('Submit New Request'), findsOneWidget);

      // Tap Submit New Request -> navigates to RequestWithdrawalScreen
      await tester.tap(find.text('Submit New Request'));
      await tester.pumpAndSettle();
      expect(find.byType(RequestWithdrawalScreen), findsOneWidget);
    });

    testWidgets('BankAccountScreen and AddBankAccountScreen add a new account cleanly', (
      WidgetTester tester,
    ) async {
      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      await bankCtrl.loadBankAccounts();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const BankAccountScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BankAccountCard), findsOneWidget);
      expect(find.text('HDFC Bank'), findsOneWidget);
      expect(find.text('Add New Bank Account'), findsOneWidget);

      await tester.tap(find.text('Add New Bank Account'));
      await tester.pumpAndSettle();
      expect(find.byType(AddBankAccountScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter account holder name'),
        'Helping Hands NGO',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. HDFC Bank'),
        'ICICI Bank',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter account number'),
        '123456789012',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter account number'),
        '123456789012',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. HDFC0001234'),
        'ICIC0001234',
      );
      await tester.pump();

      await tester.tap(find.text('Save Bank Account'));
      await tester.pumpAndSettle();

      expect(find.byType(BankAccountScreen), findsOneWidget);
      expect(find.byType(BankAccountCard), findsNWidgets(2));
      expect(find.text('ICICI Bank'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('ApiBankAccountRepository & Live Bank Account Integration', () {
    test('parses GET /withdrawals/bank-accounts (defaultAccount, bankAccounts, infoNote) and calls Add/Edit/SetDefault/Delete APIs', () async {
      final calls = <String>[];
      Map<String, dynamic>? postedBody;
      Map<String, dynamic>? putBody;

      final apiRepo = ApiBankAccountRepository(
        getFetcher: (url) async {
          calls.add('GET $url');
          return jsonEncode({
            'status': true,
            'count': 2,
            'defaultAccount': {
              '_id': '6756a1000000000000000001',
              'bankName': 'HDFC Bank',
              'maskedAccountNumber': 'XXXX XXXX 4821',
              'accountHolderName': 'Divine Care Foundation',
              'ifscCode': 'HDFC0001234',
              'accountType': 'Current Account',
              'verificationStatus': 'Verified',
              'isDefault': true,
            },
            'bankAccounts': [
              {
                '_id': '6756a2000000000000000009',
                'accountId': 'BNK-928371',
                'bankName': 'ICICI Bank',
                'maskedAccountNumber': 'XXXX XXXX 1122',
                'accountHolderName': 'Divine Care Foundation',
                'ifscCode': 'ICIC0000004',
                'accountType': 'Current Account',
                'verificationStatus': 'Pending',
                'isDefault': false,
              },
            ],
            'infoNote':
                'Only verified bank accounts can be used for withdrawal requests. You can add multiple bank accounts, but only one can be used at a time.',
          });
        },
        postFetcher: (url, body) async {
          calls.add('POST $url');
          postedBody = body;
          return jsonEncode({
            'status': true,
            'message': 'Bank account added and sent for Admin verification.',
            'data': {
              '_id': '6756a2000000000000000009',
              'accountId': 'BNK-928371',
              'bankName': body['bankName'],
              'maskedAccountNumber': 'XXXX XXXX 1122',
              'ifscCode': body['ifscCode'],
              'verificationStatus': 'Pending',
              'isDefault': true,
            },
          });
        },
        putFetcher: (url, body) async {
          calls.add('PUT $url');
          putBody = body;
          return jsonEncode({
            'status': true,
            'message': 'Updated successfully.',
            'data': {
              '_id': '6756a1000000000000000001',
              'bankName': 'HDFC Bank Updated',
              'maskedAccountNumber': 'XXXX XXXX 1133',
              'accountHolderName': 'Divine Care Foundation',
              'ifscCode': 'HDFC0001234',
              'verificationStatus': 'Verified',
              'isDefault': true,
            },
          });
        },
        deleteFetcher: (url) async {
          calls.add('DELETE $url');
          return jsonEncode({
            'status': true,
            'message': 'Bank account deleted.',
          });
        },
      );

      // GET
      final listRes = await apiRepo.getBankAccountsResponse();
      expect(calls.last, endsWith('GET http://195.35.20.150:8000/api/withdrawals/bank-accounts'));
      expect(listRes.accounts, hasLength(2));
      expect(listRes.accounts.first.id, '6756a1000000000000000001');
      expect(listRes.accounts.first.isSelected, isTrue);
      expect(listRes.accounts.first.verificationStatus, BankVerificationStatus.verified);
      expect(listRes.accounts[1].id, '6756a2000000000000000009');
      expect(listRes.accounts[1].verificationStatus, BankVerificationStatus.pending);
      expect(listRes.infoNote, contains('Only verified bank accounts'));

      // POST Add
      final addRes = await apiRepo.addBankAccount(
        const BankAccountModel(
          id: '',
          bankName: 'ICICI Bank',
          accountHolderName: 'Divine Care Foundation',
          accountNumber: '00040500991122',
          ifscCode: 'ICIC0000004',
          accountType: BankAccountType.current,
          verificationStatus: BankVerificationStatus.pending,
          isSelected: true,
        ),
      );
      expect(calls.last, endsWith('POST http://195.35.20.150:8000/api/withdrawals/bank-accounts'));
      expect(postedBody?['bankName'], 'ICICI Bank');
      expect(postedBody?['accountNumber'], '00040500991122');
      expect(postedBody?['setAsDefault'], isTrue);
      expect(addRes.message, 'Bank account added and sent for Admin verification.');
      expect(addRes.account?.accountId, 'BNK-928371');

      // PUT Set Default
      await apiRepo.selectBankAccount('6756a1000000000000000001');
      expect(
        calls.last,
        endsWith('PUT http://195.35.20.150:8000/api/withdrawals/bank-accounts/6756a1000000000000000001/set-default'),
      );

      // PUT Edit (omits empty accountNumber when masked in GET)
      await apiRepo.updateBankAccount(
        const BankAccountModel(
          id: '6756a1000000000000000001',
          bankName: 'HDFC Bank Updated',
          accountHolderName: 'Divine Care Foundation',
          accountNumber: '',
          maskedAccountNumber: 'XXXX XXXX 4821',
          ifscCode: 'HDFC0001234',
          accountType: BankAccountType.current,
          verificationStatus: BankVerificationStatus.verified,
        ),
      );
      expect(
        calls.last,
        endsWith('PUT http://195.35.20.150:8000/api/withdrawals/bank-accounts/6756a1000000000000000001'),
      );
      expect(putBody?.containsKey('accountNumber'), isFalse);
      expect(putBody?['bankName'], 'HDFC Bank Updated');

      // DELETE
      final delMsg = await apiRepo.deleteBankAccount('6756a2000000000000000009');
      expect(
        calls.last,
        endsWith('DELETE http://195.35.20.150:8000/api/withdrawals/bank-accounts/6756a2000000000000000009'),
      );
      expect(delMsg, 'Bank account deleted.');
    });

    testWidgets('BankAccountScreen renders dynamic API accounts, Retry on failure, and supports Edit & Delete via API', (
      WidgetTester tester,
    ) async {
      bool shouldFail = true;
      final deletedIds = <String>[];
      final putCalls = <Map<String, dynamic>>[];

      final apiRepo = ApiBankAccountRepository(
        getFetcher: (url) async {
          if (shouldFail) {
            return jsonEncode({'status': false, 'message': 'Unable to fetch accounts'});
          }
          return jsonEncode({
            'status': true,
            'count': deletedIds.contains('acc_2') ? 1 : 2,
            'defaultAccount': {
              '_id': 'acc_1',
              'bankName': 'HDFC Bank',
              'maskedAccountNumber': 'XXXX XXXX 4821',
              'accountHolderName': 'Divine Care Foundation',
              'ifscCode': 'HDFC0001234',
              'accountType': 'Current Account',
              'verificationStatus': 'Verified',
              'isDefault': true,
            },
            'bankAccounts': deletedIds.contains('acc_2')
                ? []
                : [
                    {
                      '_id': 'acc_2',
                      'bankName': 'ICICI Bank',
                      'maskedAccountNumber': 'XXXX XXXX 1122',
                      'accountHolderName': 'Divine Care Foundation',
                      'ifscCode': 'ICIC0000004',
                      'accountType': 'Savings Account',
                      'verificationStatus': 'Verified',
                      'isDefault': false,
                    },
                  ],
            'infoNote': 'Custom dynamic API info note for bank accounts.',
          });
        },
        putFetcher: (url, body) async {
          putCalls.add({'url': url, 'body': body});
          return jsonEncode({
            'status': true,
            'message': 'Bank account updated.',
          });
        },
        deleteFetcher: (url) async {
          final id = url.split('/').last;
          deletedIds.add(id);
          return jsonEncode({'status': true, 'message': 'Removed!'});
        },
      );

      Get.put(BankAccountController(repository: apiRepo));

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const BankAccountScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Error state -> Retry
      expect(find.text('Unable to fetch accounts'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Displays dynamic defaultAccount + bankAccounts + infoNote
      expect(find.byType(BankAccountCard), findsNWidgets(2));
      expect(find.text('HDFC Bank'), findsOneWidget);
      expect(find.text('ICICI Bank'), findsOneWidget);
      expect(
        find.text('Custom dynamic API info note for bank accounts.'),
        findsOneWidget,
      );

      // Edit ICICI Bank (which has no unmasked accountNumber from GET)
      await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Account'));
      await tester.pumpAndSettle();
      expect(find.byType(AddBankAccountScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. HDFC Bank'),
        'ICICI Bank Updated',
      );
      await tester.tap(find.text('Update Bank Account'));
      await tester.pumpAndSettle();

      expect(putCalls, hasLength(1));
      expect(
        putCalls.first['url'],
        endsWith('/withdrawals/bank-accounts/acc_2'),
      );
      expect(putCalls.first['body']['bankName'], 'ICICI Bank Updated');

      // Delete ICICI Bank via menu
      await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(deletedIds, ['acc_2']);
      expect(find.byType(BankAccountCard), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('ApiWithdrawalRepository & Live Withdrawal List / Details APIs', () {
    test('parses GET /withdrawals/requests?status=... and GET /withdrawals/requests/:id with bankSnapshot and timelineSteps', () async {
      final calls = <String>[];
      final apiRepo = ApiWithdrawalRepository(
        getFetcher: (url) async {
          calls.add(url);
          if (url.contains('/withdrawals/requests/WD-1001')) {
            return jsonEncode({
              'status': true,
              'data': {
                '_id': '6756c3000000000000000003',
                'requestId': 'WD-1001',
                'amount': 10000,
                'amountFormatted': '₹10,000',
                'requestedOnFormatted': '15 Oct 2026, 02:15 PM',
                'approvedOnFormatted': '',
                'rejectedOnFormatted': '16 Oct 2026, 11:30 AM',
                'status': 'Rejected',
                'rejectionReason':
                    'Bank account details mismatch. Please update your bank details and submit a new request.',
                'note': 'Urgent payout',
                'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
                'bankSnapshot': {
                  'bankName': 'HDFC Bank',
                  'accountHolderName': 'Divine Care Foundation',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'ifscCode': 'HDFC0001234',
                  'accountType': 'Current Account',
                  'verificationStatus': 'Verified',
                },
                'timelineSteps': [
                  {
                    'step': 1,
                    'key': 'submitted',
                    'label': 'Request Submitted',
                    'status': 'completed',
                    'timestamp': '15 Oct 2026, 02:15 PM',
                  },
                  {
                    'step': 2,
                    'key': 'admin_review',
                    'label': 'Admin Review',
                    'status': 'rejected',
                    'subLabel': 'Rejected',
                    'timestamp': '16 Oct 2026, 11:30 AM',
                  },
                ],
              },
            });
          }

          return jsonEncode({
            'status': true,
            'counts': {'all': 4, 'pending': 2, 'approved': 1, 'rejected': 1},
            'count': 1,
            'requests': [
              {
                '_id': '6756c3000000000000000003',
                'requestId': 'WD-1001',
                'withdrawalType': 'Campaign',
                'campaignTitle': 'Campaign Admin verify',
                'amount': 49495,
                'amountFormatted': '₹49,495',
                'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
                'requestedOnFormatted': '29 Oct 2026, 12:30 PM',
                'status': 'Pending Review',
              },
            ],
          });
        },
      );

      final listRes = await apiRepo.getWithdrawalRequestsResponse(status: 'all');
      expect(calls.last, endsWith('/withdrawals/requests?status=all'));
      expect(listRes.counts?.all, 4);
      expect(listRes.counts?.pending, 2);
      expect(listRes.counts?.approved, 1);
      expect(listRes.counts?.rejected, 1);
      expect(listRes.requests, hasLength(1));
      expect(listRes.requests.first.requestId, 'WD-1001');
      expect(listRes.requests.first.formattedAmount, '₹49,495');
      expect(listRes.requests.first.bankDisplay, 'HDFC Bank (XXXX 4821)');
      expect(listRes.requests.first.requestedOnFormatted, '29 Oct 2026, 12:30 PM');
      expect(listRes.requests.first.status, WithdrawalStatus.pending);

      final details = await apiRepo.getWithdrawalDetails('WD-1001');
      expect(calls.last, endsWith('/withdrawals/requests/WD-1001'));
      expect(details.request.status, WithdrawalStatus.rejected);
      expect(details.request.rejectedOnFormatted, '16 Oct 2026, 11:30 AM');
      expect(details.request.approvedOnFormatted, isNull);
      expect(details.request.bankName, 'HDFC Bank');
      expect(details.request.accountHolderName, 'Divine Care Foundation');
      expect(details.request.ifscCode, 'HDFC0001234');
      expect(details.request.maskedAccountNumber, 'XXXX XXXX 4821');
      expect(details.timelineSteps, hasLength(2));
      expect(details.timelineSteps[1].subLabel, 'Rejected');
    });

    testWidgets('WithdrawalRequestsScreen loads API requests, filters by status API, retries on error, and opens WithdrawalDetailsScreen via Details API', (
      WidgetTester tester,
    ) async {
      bool shouldFail = true;
      final requestedUrls = <String>[];

      final apiRepo = ApiWithdrawalRepository(
        getFetcher: (url) async {
          requestedUrls.add(url);
          if (shouldFail) {
            return jsonEncode({'status': false, 'message': 'Unable to fetch withdrawals'});
          }
          if (url.contains('/withdrawals/requests/6756c3000000000000000003')) {
            return jsonEncode({
              'status': true,
              'data': {
                '_id': '6756c3000000000000000003',
                'requestId': 'WD-1001',
                'amount': 10000,
                'amountFormatted': '₹10,000',
                'requestedOnFormatted': '15 Oct 2026, 02:15 PM',
                'approvedOnFormatted': '',
                'rejectedOnFormatted': '16 Oct 2026, 11:30 AM',
                'status': 'Rejected',
                'rejectionReason':
                    'Bank account details mismatch. Please update your bank details and submit a new request.',
                'note': 'Urgent payout',
                'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
                'bankSnapshot': {
                  'bankName': 'HDFC Bank',
                  'accountHolderName': 'Divine Care Foundation',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'ifscCode': 'HDFC0001234',
                  'accountType': 'Current Account',
                  'verificationStatus': 'Verified',
                },
              },
            });
          }
          if (url.contains('status=rejected')) {
            return jsonEncode({
              'status': true,
              'counts': {'all': 4, 'pending': 2, 'approved': 1, 'rejected': 1},
              'count': 1,
              'requests': [
                {
                  '_id': '6756c3000000000000000003',
                  'requestId': 'WD-1001',
                  'amount': 10000,
                  'amountFormatted': '₹10,000',
                  'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
                  'requestedOnFormatted': '15 Oct 2026, 02:15 PM',
                  'status': 'Rejected',
                },
              ],
            });
          }
          return jsonEncode({
            'status': true,
            'counts': {'all': 4, 'pending': 2, 'approved': 1, 'rejected': 1},
            'count': 1,
            'requests': [
              {
                '_id': '6756c3000000000000000001',
                'requestId': 'WD-1002',
                'amount': 49495,
                'amountFormatted': '₹49,495',
                'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
                'requestedOnFormatted': '29 Oct 2026, 12:30 PM',
                'status': 'Pending Review',
              },
            ],
          });
        },
      );

      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      Get.put(
        WithdrawalController(
          withdrawalRepository: apiRepo,
          bankController: bankCtrl,
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const WithdrawalRequestsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Error state -> Retry
      expect(find.text('Unable to fetch withdrawals'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('All (4)'), findsOneWidget);
      expect(find.text('Pending (2)'), findsOneWidget);
      expect(find.text('Approved (1)'), findsOneWidget);
      expect(find.text('Rejected (1)'), findsOneWidget);
      expect(find.text('WD-1002'), findsOneWidget);
      expect(find.text('29 Oct 2026, 12:30 PM'), findsOneWidget);
      expect(find.text('HDFC Bank (XXXX 4821)'), findsOneWidget);

      // Tap Rejected tab -> calls ?status=rejected
      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      expect(
        requestedUrls.any((u) => u.endsWith('/withdrawals/requests?status=rejected')),
        isTrue,
      );
      expect(find.text('WD-1001'), findsOneWidget);

      // Tap request -> opens WithdrawalDetailsScreen and fetches GET /withdrawals/requests/:id
      await tester.tap(find.text('WD-1001'));
      await tester.pumpAndSettle();
      expect(find.byType(WithdrawalDetailsScreen), findsOneWidget);
      expect(
        requestedUrls.any((u) => u.endsWith('/withdrawals/requests/6756c3000000000000000003')),
        isTrue,
      );
      expect(find.text('16 Oct 2026, 11:30 AM'), findsOneWidget);
      expect(
        find.textContaining('Bank account details mismatch'),
        findsOneWidget,
      );
    });

    test('parses GET /withdrawals/campaign/:id and calls POST /withdrawals/requests for Campaign and NGO General Fund', () async {
      final calls = <String>[];
      final postedPayloads = <Map<String, dynamic>>[];

      final apiRepo = ApiWithdrawalRepository(
        getFetcher: (url) async {
          calls.add('GET $url');
          return jsonEncode({
            'status': true,
            'data': {
              'withdrawalType': 'Campaign',
              'campaignId': '6756b2000000000000000002',
              'campaignCode': 'CMP-1001',
              'campaignTitle': 'Campaign Admin verify',
              'isVerified': true,
              'isWithdrawalEligible': true,
              'eligibilityReason': 'Eligible for withdrawal',
              'collectedAmount': 52100,
              'collectedFormatted': '₹52,100',
              'platformFeePercent': 5,
              'platformFeeAmount': 2605,
              'platformFeeFormatted': '₹2,605',
              'netPayableAmount': 49495,
              'netPayableFormatted': '₹49,495',
              'alreadyRequestedAmount': 0,
              'remainingWithdrawable': 49495,
              'remainingWithdrawableFormatted': '₹49,495',
              'defaultBankAccount': {
                '_id': '6756a1000000000000000001',
                'bankName': 'HDFC Bank',
                'maskedAccountNumber': 'XXXX XXXX 4821',
                'accountHolderName': 'Divine Care Foundation',
                'ifscCode': 'HDFC0001234',
                'isVerified': true,
              },
            },
          });
        },
        postFetcher: (url, body) async {
          calls.add('POST $url');
          postedPayloads.add(body);
          return jsonEncode({
            'status': true,
            'message':
                'Withdrawal Request Submitted! Your request has been sent to Admin for review. You will be notified once it is approved.',
            'data': {
              '_id': '6756c3000000000000000003',
              'requestId': 'WD-1001',
              'withdrawalType': body.containsKey('campaignId')
                  ? 'Campaign'
                  : 'NGO Fund',
              'amount': body['amount'],
              'amountFormatted': '₹49,495',
              'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
              'requestedOnFormatted': '29 Oct 2026, 12:30 PM',
              'status': 'Pending Review',
              'note': body['note'],
            },
          });
        },
      );

      // 1) Campaign preview
      final preview = await apiRepo.getCampaignWithdrawalPreview(
        '6756b2000000000000000002',
      );
      expect(
        calls.last,
        endsWith('/withdrawals/campaign/6756b2000000000000000002'),
      );
      expect(preview?.remainingWithdrawable, 49495);
      expect(preview?.isWithdrawalEligible, isTrue);
      expect(preview?.defaultBankAccount?.isVerified, isTrue);
      expect(preview?.defaultBankAccount?.bankName, 'HDFC Bank');

      const bank = BankAccountModel(
        id: '6756a1000000000000000001',
        bankName: 'HDFC Bank',
        accountHolderName: 'Divine Care Foundation',
        accountNumber: '',
        maskedAccountNumber: 'XXXX XXXX 4821',
        ifscCode: 'HDFC0001234',
        accountType: BankAccountType.current,
        verificationStatus: BankVerificationStatus.verified,
        isSelected: true,
      );

      // 2) Option A: Campaign submission
      final resCampaign = await apiRepo.submitWithdrawalRequest(
        amount: 49495,
        bankAccount: bank,
        campaignId: '6756b2000000000000000002',
        note: 'Please process the withdrawal at the earliest.',
      );
      expect(calls.last, endsWith('/withdrawals/requests'));
      expect(postedPayloads.last, {
        'campaignId': '6756b2000000000000000002',
        'bankAccountId': '6756a1000000000000000001',
        'amount': 49495,
        'note': 'Please process the withdrawal at the earliest.',
      });
      expect(resCampaign.request.requestId, 'WD-1001');
      expect(resCampaign.request.formattedAmount, '₹49,495');
      expect(resCampaign.request.bankDisplay, 'HDFC Bank (XXXX 4821)');
      expect(resCampaign.request.status, WithdrawalStatus.pending);

      // 3) Option B: NGO General Fund submission (omits campaignId)
      await apiRepo.submitWithdrawalRequest(
        amount: 49495,
        bankAccount: bank,
        note: 'Monthly NGO fund payout',
      );
      expect(postedPayloads.last.containsKey('campaignId'), isFalse);
      expect(postedPayloads.last, {
        'bankAccountId': '6756a1000000000000000001',
        'amount': 49495,
        'note': 'Monthly NGO fund payout',
      });
    });

    testWidgets('RequestWithdrawalScreen loads campaign preview API, submits POST /withdrawals/requests, and renders WithdrawalSubmittedScreen', (
      WidgetTester tester,
    ) async {
      Map<String, dynamic>? submittedPayload;
      final apiRepo = ApiWithdrawalRepository(
        getFetcher: (url) async {
          if (url.contains('/withdrawals/campaign/6756b2000000000000000002')) {
            return jsonEncode({
              'status': true,
              'data': {
                'withdrawalType': 'Campaign',
                'campaignId': '6756b2000000000000000002',
                'campaignTitle': 'Campaign Admin verify',
                'isVerified': true,
                'isWithdrawalEligible': true,
                'remainingWithdrawable': 49495,
                'defaultBankAccount': {
                  '_id': '6756a1000000000000000001',
                  'bankName': 'HDFC Bank',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'accountHolderName': 'Divine Care Foundation',
                  'ifscCode': 'HDFC0001234',
                  'isVerified': true,
                },
              },
            });
          }
          return jsonEncode({
            'status': true,
            'counts': {'all': 0, 'pending': 0, 'approved': 0, 'rejected': 0},
            'count': 0,
            'requests': [],
          });
        },
        postFetcher: (url, body) async {
          submittedPayload = body;
          return jsonEncode({
            'status': true,
            'message':
                'Withdrawal Request Submitted! Your request has been sent to Admin for review. You will be notified once it is approved.',
            'data': {
              '_id': '6756c3000000000000000003',
              'requestId': 'WD-1001',
              'withdrawalType': 'Campaign',
              'amount': 49495,
              'amountFormatted': '₹49,495',
              'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
              'requestedOnFormatted': '29 Oct 2026, 12:30 PM',
              'status': 'Pending Review',
              'note': body['note'],
            },
          });
        },
      );

      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      await bankCtrl.loadBankAccounts();
      final ctrl = Get.put(
        WithdrawalController(
          withdrawalRepository: apiRepo,
          bankController: bankCtrl,
        ),
      );
      await ctrl.loadInitialData();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Get.toNamed(
                MyRouters.requestWithdrawalScreen,
                arguments: {'campaignId': '6756b2000000000000000002'},
              ),
              child: const Text('Open Request'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Request'));
      await tester.pumpAndSettle();

      expect(find.byType(RequestWithdrawalScreen), findsOneWidget);
      expect(find.text('₹49,495'), findsOneWidget);

      await tester.tap(find.text('Max'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'e.g. Please process the withdrawal at the earliest.',
        ),
        'Please process the withdrawal at the earliest.',
      );
      await tester.pump();

      await tester.tap(find.text('Submit Withdrawal Request'));
      await tester.pumpAndSettle();

      expect(submittedPayload, {
        'campaignId': '6756b2000000000000000002',
        'bankAccountId': 'bank_1',
        'amount': 49495,
        'note': 'Please process the withdrawal at the earliest.',
      });
      expect(find.byType(WithdrawalSubmittedScreen), findsOneWidget);
      expect(find.text('WD-1001'), findsOneWidget);
      expect(find.text('29 Oct 2026, 12:30 PM'), findsOneWidget);
      expect(find.text('HDFC Bank (XXXX 4821)'), findsOneWidget);
      expect(
        find.textContaining('Withdrawal Request Submitted! Your request has been sent to Admin for review.'),
        findsOneWidget,
      );
    });
  });

  group('Campaign-wise Withdrawal Flow from MyCampaignsScreen', () {
    testWidgets('Completed tab shows View, Review, Request Withdrawal in one row while Active tab hides Request Withdrawal', (
      WidgetTester tester,
    ) async {
      final myCampaignsCtrl = _StubMyCampaignsController();
      myCampaignsCtrl.myCampaignsData.value = MyCampaignsModel(
        status: true,
        myCampaigns: [
          CampaignDetailsData(
            sId: 'camp_active_1',
            campaignId: 'CMP-1000',
            userId: 'ngo_1',
            title: 'Ongoing School Aid',
            description: 'Active campaign',
            goal: '50000',
            raised: '12000',
            status: 'Active',
            isVerified: true,
            isActive: true,
          ),
          CampaignDetailsData(
            sId: 'camp_done_1',
            campaignId: 'CMP-1001',
            userId: 'ngo_1',
            title: 'Campaign Admin verify',
            description: 'This is for testing purpose.',
            goal: '50000',
            raised: '52100',
            status: 'Completed',
            isVerified: true,
            isActive: true,
          ),
          CampaignDetailsData(
            sId: 'camp_done_2',
            campaignId: 'CMP-1002',
            userId: 'ngo_1',
            title: 'Clean Water Project',
            description: 'Independent completed campaign',
            goal: '100000',
            raised: '100000',
            status: 'Completed',
            isVerified: true,
            isActive: true,
          ),
        ],
      );
      Get.put<MyCampaignsController>(myCampaignsCtrl);

      final bankCtrl = Get.put(
        BankAccountController(repository: MockBankAccountRepository()),
      );
      await bankCtrl.loadBankAccounts();
      var failCamp1PreviewOnce = true;
      final apiRepo = ApiWithdrawalRepository(
        getFetcher: (url) async {
          if (url.contains('/withdrawals/campaign/camp_done_2')) {
            return <String, dynamic>{
              'status': true,
              'data': <String, dynamic>{
                'withdrawalType': 'Campaign',
                'campaignId': 'camp_done_2',
                'campaignCode': 'CMP-1002',
                'campaignTitle': 'Clean Water Project',
                'campaignDescription': 'Independent completed campaign',
                'isVerified': true,
                'isWithdrawalEligible': true,
                'eligibilityReason': 'Eligible for withdrawal',
                'collectedAmount': 100000,
                'collectedFormatted': '₹1,00,000',
                'platformFeePercent': 5,
                'platformFeeAmount': 5000,
                'platformFeeFormatted': '₹5,000',
                'netPayableAmount': 95000,
                'netPayableFormatted': '₹95,000',
                'alreadyRequestedAmount': 0,
                'remainingWithdrawable': 95000,
                'remainingWithdrawableFormatted': '₹95,000',
                'defaultBankAccount': <String, dynamic>{
                  '_id': '6756a1000000000000000001',
                  'bankName': 'HDFC Bank',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'accountHolderName': 'Divine Care Foundation',
                  'ifscCode': 'HDFC0001234',
                  'isVerified': true,
                },
              },
            };
          }
          if (url.contains('/withdrawals/campaign/camp_done_1')) {
            if (failCamp1PreviewOnce) {
              failCamp1PreviewOnce = false;
              return <String, dynamic>{
                'status': false,
                'message': 'Temporary preview fetch error',
              };
            }
            return <String, dynamic>{
              'status': true,
              'data': <String, dynamic>{
                'withdrawalType': 'Campaign',
                'campaignId': 'camp_done_1',
                'campaignCode': 'CMP-1001',
                'campaignTitle': 'Campaign Admin verify',
                'campaignDescription': 'This is for testing purpose.',
                'isVerified': true,
                'isWithdrawalEligible': true,
                'eligibilityReason': 'Eligible for withdrawal',
                'collectedAmount': 52100,
                'collectedFormatted': '₹52,100',
                'platformFeePercent': 5,
                'platformFeeAmount': 2605,
                'platformFeeFormatted': '₹2,605',
                'netPayableAmount': 49495,
                'netPayableFormatted': '₹49,495',
                'alreadyRequestedAmount': 0,
                'remainingWithdrawable': 49495,
                'remainingWithdrawableFormatted': '₹49,495',
                'defaultBankAccount': <String, dynamic>{
                  '_id': '6756a1000000000000000001',
                  'bankName': 'HDFC Bank',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'accountHolderName': 'Divine Care Foundation',
                  'ifscCode': 'HDFC0001234',
                  'isVerified': true,
                },
              },
            };
          }
          return <String, dynamic>{
            'status': true,
            'counts': <String, dynamic>{
              'all': 0,
              'pending': 0,
              'approved': 0,
              'rejected': 0,
            },
            'count': 0,
            'requests': <dynamic>[],
          };
        },
        postFetcher: (url, body) async => <String, dynamic>{
          'status': true,
          'message':
              'Withdrawal Request Submitted! Your request has been sent to Admin for review.',
          'data': <String, dynamic>{
            '_id': '6756c3000000000000000009',
            'requestId': 'WD-1099',
            'withdrawalType': 'Campaign',
            'campaignId': body['campaignId'],
            'campaignTitle': 'Campaign Admin verify',
            'amount': body['amount'],
            'amountFormatted': '₹49,495',
            'bankDisplayLabel': 'HDFC Bank (XXXX 4821)',
            'requestedOnFormatted': '29 Oct 2026, 12:30 PM',
            'status': 'Pending Review',
            'note': body['note'],
          },
        },
      );
      final withdrawalCtrl = Get.put(
        WithdrawalController(
          withdrawalRepository: apiRepo,
          bankController: bankCtrl,
        ),
      );
      await withdrawalCtrl.loadInitialData();

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          getPages: MyRouters.route,
          home: const MyCampaignsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Active tab MUST NOT display Request Withdrawal
      expect(find.text('Ongoing School Aid'), findsOneWidget);
      expect(find.text('Request Withdrawal'), findsNothing);

      // Switch to Completed tab
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();

      expect(find.text('Campaign Admin verify'), findsOneWidget);
      expect(find.text('View'), findsNothing);
      expect(find.text('Review'), findsWidgets);
      expect(find.text('Request Withdrawal'), findsWidgets);

      // Verify Review and Request Withdrawal appear in one horizontal row on first completed card
      final reviewY = tester.getTopLeft(find.text('Review').first).dy;
      final reqY = tester.getTopLeft(find.text('Request Withdrawal').first).dy;
      expect((reviewY - reqY).abs(), lessThan(4.0));

      // Scroll to second campaign (Clean Water Project) & tap Request Withdrawal -> verifies independent data
      await tester.drag(find.byType(ListView).last, const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Request Withdrawal').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request Withdrawal').last);
      await tester.pumpAndSettle();

      expect(find.byType(CampaignWithdrawalRequestScreen), findsOneWidget);
      expect(find.text('Clean Water Project'), findsOneWidget);
      expect(find.text('₹1,00,000'), findsOneWidget);
      expect(find.text('₹5,000'), findsOneWidget);
      expect(find.text('₹95,000'), findsWidgets);

      // Go back, scroll back up, and open first campaign -> verifies independent dynamic preview
      Get.back();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, 600));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Request Withdrawal').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request Withdrawal').first);
      await tester.pumpAndSettle();

      // First attempt fails -> error message + Retry button shown without static fallback numbers
      expect(find.text('Temporary preview fetch error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Campaign Admin verify'), findsOneWidget);
      expect(find.text('This is for testing purpose.'), findsOneWidget);
      expect(find.text('Eligible for withdrawal'), findsOneWidget);
      expect(find.text('₹52,100'), findsOneWidget);
      expect(find.text('₹2,605'), findsOneWidget);
      expect(find.text('₹49,495'), findsWidgets);
      expect(find.text('Registered Bank Account'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
      expect(find.text('Withdrawal Details'), findsOneWidget);
      expect(find.text('Amount (INR)'), findsOneWidget);
      expect(
        find.text('This is the net payable amount after platform fee.'),
        findsOneWidget,
      );
      expect(
        find.text('Your request will be reviewed by Admin before transfer.'),
        findsOneWidget,
      );

      // Add optional note & submit -> reuses WithdrawalSubmittedScreen
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'e.g. Please process the withdrawal at the earliest.\nThank you.',
        ),
        'Campaign payout please',
      );
      await tester.pump();
      expect(find.text('22/500'), findsOneWidget);

      await tester.tap(find.text('Submit Withdrawal Request'));
      await tester.pumpAndSettle();

      expect(find.byType(WithdrawalSubmittedScreen), findsOneWidget);
      expect(find.text('Withdrawal Request Submitted'), findsOneWidget);
      expect(find.text('Back to Dashboard'), findsOneWidget);
    });

    testWidgets(
      'CampaignWithdrawalRequestScreen hides unverified bank account and shows RequestWithdrawalScreen fallback prompt',
      (WidgetTester tester) async {
        final bankCtrl = Get.put(
          BankAccountController(
            repository: ApiBankAccountRepository(
              getFetcher: (_) async => <String, dynamic>{
                'status': true,
                'count': 1,
                'defaultAccount': <String, dynamic>{
                  '_id': '6756a1000000000000000099',
                  'bankName': 'HDFC Bank',
                  'maskedAccountNumber': 'XXXX XXXX 4821',
                  'accountHolderName': 'Divine Care Foundation',
                  'ifscCode': 'HDFC0001234',
                  'accountType': 'Current Account',
                  'verificationStatus': 'Pending',
                  'isDefault': true,
                },
                'bankAccounts': <dynamic>[],
              },
            ),
          ),
        );
        await bankCtrl.loadBankAccounts();

        final withdrawalCtrl = Get.put(
          WithdrawalController(
            withdrawalRepository: ApiWithdrawalRepository(
              getFetcher: (url) async {
                if (url.contains('/withdrawals/campaign/camp_unverified_bank')) {
                  return <String, dynamic>{
                    'status': true,
                    'data': <String, dynamic>{
                      'withdrawalType': 'Campaign',
                      'campaignId': 'camp_unverified_bank',
                      'campaignCode': 'CMP-1009',
                      'campaignTitle': 'Unverified Bank Campaign',
                      'campaignDescription': 'Testing unverified bank handling.',
                      'isVerified': true,
                      'isWithdrawalEligible': true,
                      'eligibilityReason': 'Eligible for withdrawal',
                      'collectedAmount': 52100,
                      'collectedFormatted': '₹52,100',
                      'platformFeePercent': 5,
                      'platformFeeAmount': 2605,
                      'platformFeeFormatted': '₹2,605',
                      'netPayableAmount': 49495,
                      'netPayableFormatted': '₹49,495',
                      'alreadyRequestedAmount': 0,
                      'remainingWithdrawable': 49495,
                      'remainingWithdrawableFormatted': '₹49,495',
                      'defaultBankAccount': <String, dynamic>{
                        '_id': '6756a1000000000000000099',
                        'bankName': 'HDFC Bank',
                        'maskedAccountNumber': 'XXXX XXXX 4821',
                        'accountHolderName': 'Divine Care Foundation',
                        'ifscCode': 'HDFC0001234',
                        'isVerified': false,
                      },
                    },
                  };
                }
                return <String, dynamic>{
                  'status': true,
                  'counts': <String, dynamic>{
                    'all': 0,
                    'pending': 0,
                    'approved': 0,
                    'rejected': 0,
                  },
                  'count': 0,
                  'requests': <dynamic>[],
                };
              },
            ),
            bankController: bankCtrl,
          ),
        );

        await tester.pumpWidget(
          GetMaterialApp(
            translations: AppTranslations(),
            locale: const Locale('en', 'US'),
            getPages: MyRouters.route,
            home: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    Get.toNamed(
                      MyRouters.campaignWithdrawalRequestScreen,
                      arguments: CampaignDetailsData(
                        sId: 'camp_unverified_bank',
                        campaignId: 'CMP-1009',
                        title: 'Unverified Bank Campaign',
                        description: 'Testing unverified bank handling.',
                        status: 'Completed',
                        isVerified: true,
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(CampaignWithdrawalRequestScreen), findsOneWidget);
        expect(find.text('HDFC Bank'), findsNothing);
        expect(find.text('XXXX XXXX 4821'), findsNothing);
        expect(
          find.text(
            'No verified bank account selected. Tap to manage or add bank account.',
          ),
          findsOneWidget,
        );

        final submitted =
            await withdrawalCtrl.submitCampaignWithdrawalRequest();
        expect(submitted, isFalse);
        expect(
          withdrawalCtrl.errorMessage.value,
          'Please select or verify a bank account before requesting withdrawal.',
        );
      },
    );
  });
}
