import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/banner_formatters.dart';
import '../../../Utilities/custom_appbar.dart';
import '../../../Utilities/custom_textfield.dart';
import '../../../Utilities/helper.dart';
import '../controllers/withdrawal_controller.dart';
import '../widgets/withdrawal_balance_card.dart';
import '../widgets/withdrawal_bank_account_card.dart';
import '../widgets/withdrawal_info_card.dart';
import '../widgets/withdrawal_primary_button.dart';

class RequestWithdrawalScreen extends StatefulWidget {
  const RequestWithdrawalScreen({super.key});

  @override
  State<RequestWithdrawalScreen> createState() =>
      _RequestWithdrawalScreenState();
}

class _RequestWithdrawalScreenState extends State<RequestWithdrawalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final WithdrawalController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<WithdrawalController>()
        ? Get.find<WithdrawalController>()
        : Get.put(WithdrawalController());
    final arg = Get.arguments;
    final String? campaignId = arg is String
        ? arg
        : (arg is Map && arg['campaignId'] != null)
            ? arg['campaignId'].toString()
            : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.prepareRequestForm(campaignId: campaignId);
    });
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (controller.activeVerifiedBankAccount == null) {
      showSnackBar(
        'Please add or select a verified bank account first.',
        false,
      );
      return;
    }

    final success = await controller.submitWithdrawalRequest();
    if (!mounted) return;
    if (success) {
      Get.offNamed(
        MyRouters.withdrawalSubmittedScreen,
        arguments: controller.lastSubmittedRequest.value,
      );
    } else if (controller.errorMessage.value.isNotEmpty) {
      showSnackBar(controller.errorMessage.value, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: 'Request Withdrawal',
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        if ((controller.isLoading.value && controller.requests.isEmpty) ||
            controller.isLoadingPreview.value) {
          return Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
            ),
          );
        }

        if (controller.previewErrorMessage.value.isNotEmpty &&
            controller.campaignPreview.value == null &&
            controller.selectedCampaignId.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                    color: AppTheme.hintTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.previewErrorMessage.value,
                    textAlign: TextAlign.center,
                    style: AppFonts.mediumText.copyWith(
                      color: AppTheme.subTextColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => controller.loadCampaignWithdrawalPreview(
                      controller.selectedCampaignId.value!,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeepBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final balance = controller.availableBalance.value;
        final activeBank = controller.activeVerifiedBankAccount;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WithdrawalBalanceCard(availableBalance: balance),
                      const SizedBox(height: 18),

                      WithdrawalBankAccountCard(
                        bankAccount: activeBank,
                        onEditTap: () => Get.toNamed(MyRouters.bankAccountScreen),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        'Enter Withdrawal Amount',
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.amountController,
                        hintText: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        borderColor: AppTheme.fieldBorderColor,
                        borderRadius: 12,
                        textStyle: AppFonts.titleStyle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.secondaryColor,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        prefix: Padding(
                          padding: const EdgeInsets.only(left: 14, right: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '₹',
                                style: AppFonts.titleStyle.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: TextButton(
                            onPressed: controller.fillMaxAmount,
                            style: TextButton.styleFrom(
                              backgroundColor: AppTheme.blueLightBg,
                              minimumSize: const Size(52, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Max',
                              style: AppFonts.semiBoldText.copyWith(
                                fontSize: 12.5,
                                color: AppTheme.primaryDeepBlue,
                              ),
                            ),
                          ),
                        ),
                        validator: controller.validateAmount,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Min ${BannerFormatters.formatRupees(WithdrawalController.minimumWithdrawalAmount)}  |  Available: ${BannerFormatters.formatRupees(balance)}',
                        style: AppFonts.regularText.copyWith(
                          fontSize: 12,
                          color: AppTheme.hintTextColor,
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        'Add Note (Optional)',
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.noteController,
                        hintText:
                            'e.g. Please process the withdrawal at the earliest.',
                        isMulti: true,
                        maxLines: 3,
                        maxLength: WithdrawalController.maxNoteLength,
                        borderColor: AppTheme.fieldBorderColor,
                        borderRadius: 12,
                        inputFormatters: [NoSpaceAtStartFormatter()],
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Obx(
                          () => Text(
                            '${controller.noteLength.value}/${WithdrawalController.maxNoteLength}',
                            style: AppFonts.regularText.copyWith(
                              fontSize: 11.5,
                              color: AppTheme.hintTextColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const WithdrawalInfoCard(
                        title: 'Important Information',
                        bullets: [
                          'Withdrawal request will be reviewed by Admin.',
                          'Amount will be transferred to your registered bank account.',
                          'Processing time: 2-5 working days.',
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            WithdrawalPrimaryButton(
              label: 'Submit Withdrawal Request',
              icon: Icons.send_rounded,
              isLoading: controller.isSubmitting.value,
              onPressed: _handleSubmit,
            ),
          ],
        );
      }),
    );
  }
}
