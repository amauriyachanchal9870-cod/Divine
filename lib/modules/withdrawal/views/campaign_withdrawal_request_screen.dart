import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Model/campaign_details_model.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/banner_formatters.dart';
import '../../../Utilities/custom_appbar.dart';
import '../../../Utilities/custom_textfield.dart';
import '../../../Utilities/helper.dart';
import '../controllers/withdrawal_controller.dart';
import '../models/withdrawal_details_model.dart';
import '../widgets/campaign_withdrawal_summary_card.dart';
import '../widgets/withdrawal_bank_account_card.dart';
import '../widgets/withdrawal_primary_button.dart';

class CampaignWithdrawalRequestScreen extends StatefulWidget {
  const CampaignWithdrawalRequestScreen({super.key});

  @override
  State<CampaignWithdrawalRequestScreen> createState() =>
      _CampaignWithdrawalRequestScreenState();
}

class _CampaignWithdrawalRequestScreenState
    extends State<CampaignWithdrawalRequestScreen> {
  late final WithdrawalController controller;
  CampaignDetailsData? _campaignArg;
  String? _campaignIdArg;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<WithdrawalController>()
        ? Get.find<WithdrawalController>()
        : Get.put(WithdrawalController());

    final arg = Get.arguments;
    if (arg is CampaignDetailsData) {
      _campaignArg = arg;
    } else if (arg is String && arg.trim().isNotEmpty) {
      _campaignIdArg = arg.trim();
    } else if (arg is Map) {
      if (arg['campaign'] is CampaignDetailsData) {
        _campaignArg = arg['campaign'] as CampaignDetailsData;
      }
      if (arg['campaignId'] != null &&
          arg['campaignId'].toString().trim().isNotEmpty) {
        _campaignIdArg = arg['campaignId'].toString().trim();
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.prepareCampaignWithdrawalRequest(
        _campaignArg,
        campaignId: _campaignIdArg,
      );
    });
  }

  Future<void> _handleSubmit() async {
    final success = await controller.submitCampaignWithdrawalRequest();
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
        final CampaignWithdrawalPreviewModel? preview =
            controller.campaignPreview.value;

        if (controller.isLoadingPreview.value && preview == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
            ),
          );
        }

        if (controller.previewErrorMessage.value.isNotEmpty &&
            preview == null) {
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
                    onPressed: () => controller.prepareCampaignWithdrawalRequest(
                      _campaignArg,
                      campaignId: _campaignIdArg,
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

        if (preview == null) {
          return Center(
            child: Text(
              'Campaign information not found.',
              style: AppFonts.mediumText.copyWith(color: AppTheme.subTextColor),
            ),
          );
        }

        final campaign = _campaignArg ?? controller.selectedCampaign.value;
        final String? previewImg = preview.campaignImage?.trim();
        final String? imageUrl =
            (previewImg != null && previewImg.isNotEmpty)
                ? previewImg
                : (campaign?.allImages.isNotEmpty == true)
                    ? campaign!.allImages.first
                    : campaign?.imageUrl;

        final bank = controller.activeVerifiedBankAccount;
        final double netPayable = preview.remainingWithdrawable > 0
            ? preview.remainingWithdrawable
            : preview.netPayableAmount;
        final String formattedPayable =
            (preview.remainingWithdrawableFormatted != null &&
                    preview.remainingWithdrawableFormatted!.trim().isNotEmpty)
                ? preview.remainingWithdrawableFormatted!.trim()
                : (preview.netPayableFormatted != null &&
                        preview.netPayableFormatted!.trim().isNotEmpty)
                    ? preview.netPayableFormatted!.trim()
                    : BannerFormatters.formatRupees(netPayable);

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CampaignWithdrawalSummaryCard(
                      title: preview.campaignTitle ??
                          campaign?.title ??
                          'Campaign',
                      description:
                          preview.campaignDescription ?? campaign?.description,
                      imageUrl: imageUrl,
                      isEligible: preview.isWithdrawalEligible,
                      eligibilityText: (preview.eligibilityReason != null &&
                              preview.eligibilityReason!.trim().isNotEmpty)
                          ? preview.eligibilityReason!.trim()
                          : (preview.isWithdrawalEligible
                              ? 'Eligible for withdrawal'
                              : 'Not eligible for withdrawal'),
                      totalCollected: preview.collectedAmount,
                      platformFee: preview.platformFeeAmount,
                      netPayable: netPayable,
                      totalCollectedFormatted: preview.collectedFormatted,
                      platformFeeFormatted: preview.platformFeeFormatted,
                      netPayableFormatted: formattedPayable,
                    ),
                    const SizedBox(height: 20),

                    WithdrawalBankAccountCard(
                      title: 'Registered Bank Account',
                      actionLabel: 'Change',
                      showVerificationBadge: false,
                      bankAccount: bank,
                      onEditTap: () => Get.toNamed(MyRouters.bankAccountScreen),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'Withdrawal Details',
                      style: AppFonts.semiBoldText.copyWith(
                        fontSize: 15,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.whiteColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.fieldBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Amount (INR)',
                            style: AppFonts.mediumText.copyWith(
                              fontSize: 12.5,
                              color: AppTheme.subTextColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.greyBg100,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.fieldBorderColor,
                              ),
                            ),
                            child: Text(
                              formattedPayable,
                              style: AppFonts.titleStyle.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.secondaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: AppTheme.hintTextColor,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'This is the net payable amount after platform fee.',
                                  style: AppFonts.regularText.copyWith(
                                    fontSize: 11.5,
                                    color: AppTheme.hintTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Add a note for Admin (Optional)',
                            style: AppFonts.mediumText.copyWith(
                              fontSize: 12.5,
                              color: AppTheme.subTextColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          CommonTextField(
                            controller: controller.noteController,
                            hintText:
                                'e.g. Please process the withdrawal at the earliest.\nThank you.',
                            isMulti: true,
                            maxLines: 3,
                            maxLength: WithdrawalController.maxNoteLength,
                            borderColor: AppTheme.fieldBorderColor,
                            borderRadius: 10,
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WithdrawalPrimaryButton(
              label: 'Submit Withdrawal Request',
              icon: Icons.send_rounded,
              isLoading: controller.isSubmitting.value,
              onPressed: preview.isWithdrawalEligible ? _handleSubmit : null,
              footerIcon: Icons.lock_outline_rounded,
              footerText: 'Your request will be reviewed by Admin before transfer.',
            ),
          ],
        );
      }),
    );
  }
}
