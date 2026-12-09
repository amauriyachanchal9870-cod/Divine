import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/custom_appbar.dart';
import '../controllers/withdrawal_controller.dart';
import '../models/withdrawal_request_model.dart';
import '../widgets/withdrawal_primary_button.dart';
import '../widgets/withdrawal_request_info_card.dart';

class WithdrawalSubmittedScreen extends StatelessWidget {
  const WithdrawalSubmittedScreen({super.key});

  void _backToDashboard() {
    bool foundDashboard = false;
    Get.until((route) {
      if (route.settings.name == MyRouters.ngoDashboardScreen) {
        foundDashboard = true;
        return true;
      }
      return route.isFirst;
    });
    if (!foundDashboard) {
      Get.toNamed(MyRouters.ngoDashboardScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<WithdrawalController>()
        ? Get.find<WithdrawalController>()
        : Get.put(WithdrawalController());
    final arg = Get.arguments;
    final WithdrawalRequestModel? submitted = arg is WithdrawalRequestModel
        ? arg
        : controller.lastSubmittedRequest.value;

    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: 'Withdrawal Request',
        backgroundColor: AppTheme.whiteColor,
        onTap: _backToDashboard,
      ),
      body: submitted == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No submitted request found.',
                      style: AppFonts.mediumText.copyWith(
                        color: AppTheme.subTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    WithdrawalPrimaryButton(
                      label: 'Back to Dashboard',
                      wrapInBottomBar: false,
                      onPressed: _backToDashboard,
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 112,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: AppTheme.blueLightBg,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  Icons.receipt_long_rounded,
                                  size: 46,
                                  color: AppTheme.primaryDeepBlue.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 6,
                                bottom: 4,
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppTheme.greenColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.greenColor
                                            .withValues(alpha: 0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Withdrawal Request Submitted',
                          style: AppFonts.titleStyle.copyWith(
                            fontSize: 20,
                            color: AppTheme.secondaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.submissionSuccessMessage.value
                                  .trim()
                                  .isNotEmpty
                              ? controller.submissionSuccessMessage.value.trim()
                              : 'Your request has been sent to Admin for review.\nYou will be notified once it is approved.',
                          style: AppFonts.regularText.copyWith(
                            fontSize: 13.5,
                            color: AppTheme.subTextColor,
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        WithdrawalRequestInfoCard(
                          title: 'Request Details',
                          request: submitted,
                          showRequestedBeforeBank: false,
                        ),
                      ],
                    ),
                  ),
                ),
                WithdrawalPrimaryButton(
                  label: 'Back to Dashboard',
                  onPressed: _backToDashboard,
                ),
              ],
            ),
    );
  }
}
