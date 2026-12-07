import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_support_controller.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Routes/my_routes.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';

class SupportPaymentSuccessScreen extends StatelessWidget {
  const SupportPaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supportController = Get.isRegistered<BannerSupportController>()
        ? Get.find<BannerSupportController>()
        : Get.put(BannerSupportController());

    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.paymentSuccess.tr,
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final UserSupportModel? record =
            supportController.lastPurchasedSupport.value;

        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      _buildSuccessIllustration(),
                      const SizedBox(height: 20),
                      Text(
                        AppString.supportSuccessful.tr,
                        style: AppFonts.titleStyle.copyWith(
                          fontSize: 22,
                          color: AppTheme.secondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (record?.purchaseMessage != null &&
                                record!.purchaseMessage!.trim().isNotEmpty)
                            ? record.purchaseMessage!.trim()
                            : 'Thank you for supporting our NGO. Your support has been activated.',
                        style: AppFonts.regularText.copyWith(
                          fontSize: 13.5,
                          color: AppTheme.subTextColor,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),
                      if (record != null) _buildReceiptCard(record),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryDeepBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Get.toNamed(
                            MyRouters.createBannerRequestScreen,
                            arguments: {
                              'preferredSupport': record,
                              'fromMyRequests': false,
                            },
                          );
                        },
                        child: Text(
                          AppString.createBannerRequest.tr,
                          style: AppFonts.semiBoldText.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryDeepBlue,
                          side: BorderSide(color: AppTheme.primaryDeepBlue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Get.offNamed(MyRouters.myBannerSupportsScreen);
                        },
                        child: Text(
                          AppString.viewMySupports.tr,
                          style: AppFonts.semiBoldText.copyWith(
                            color: AppTheme.primaryDeepBlue,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSuccessIllustration() {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: AppTheme.progressGreen.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppTheme.progressGreen,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.progressGreen.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptCard(UserSupportModel record) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.greyBg50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: Column(
        children: [
          _buildRow(
            Icons.card_giftcard_outlined,
            'Support Option',
            record.planName,
          ),
          const SizedBox(height: 12),
          _buildRow(
            Icons.calendar_today_outlined,
            'Duration',
            record.effectiveDurationLabel,
          ),
          const SizedBox(height: 12),
          _buildRow(
            Icons.layers_outlined,
            'Banner Requests',
            '${record.totalRequests}',
          ),
          const SizedBox(height: 12),
          _buildRow(
            Icons.payments_outlined,
            'Amount Paid',
            record.effectiveAmountFormatted,
            bold: true,
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppTheme.borderGreyLighter),
          const SizedBox(height: 12),
          Text(
            record.isMockRecord ? 'Transaction ID (Demo)' : 'Transaction ID',
            style: AppFonts.regularText.copyWith(
              fontSize: 11.5,
              color: AppTheme.hintTextColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            record.effectiveTransactionIdDisplay,
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 14,
              color: AppTheme.secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    IconData icon,
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.hintTextColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppFonts.regularText.copyWith(
              fontSize: 13,
              color: AppTheme.subTextColor,
            ),
          ),
        ),
        Text(
          value,
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 13.5,
            color: bold ? AppTheme.primaryDeepBlue : AppTheme.secondaryColor,
          ),
        ),
      ],
    );
  }
}