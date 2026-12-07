import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Routes/my_routes.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';

class BannerRequestSuccessScreen extends StatelessWidget {
  const BannerRequestSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<BannerRequestController>()
        ? Get.find<BannerRequestController>()
        : Get.put(BannerRequestController());

    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.requestSubmitted.tr,
        backgroundColor: AppTheme.whiteColor,
        showBackButton: false,
      ),
      body: Obx(() {
        final req = controller.lastSubmittedRequest.value;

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
                      const SizedBox(height: 16),
                      Container(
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
                                  color: AppTheme.progressGreen
                                      .withValues(alpha: 0.3),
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
                      ),
                      const SizedBox(height: 22),
                      Text(
                        AppString.bannerRequestSubmitted.tr,
                        style: AppFonts.titleStyle.copyWith(
                          fontSize: 21,
                          color: AppTheme.secondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your banner request has been successfully submitted for admin approval.',
                        style: AppFonts.regularText.copyWith(
                          fontSize: 13.5,
                          color: AppTheme.subTextColor,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (req != null) _buildSummaryCard(req),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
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
                      final args = Get.arguments;
                      final bool fromMyRequests =
                          args is Map && args['fromMyRequests'] == true;
                      if (fromMyRequests) {
                        Get.back();
                      } else {
                        Get.offNamed(MyRouters.myBannerRequestsScreen);
                      }
                    },
                    child: Text(
                      AppString.viewMyRequests.tr,
                      style: AppFonts.semiBoldText.copyWith(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummaryCard(BannerRequestModel req) {
    final String targetLabel;
    switch (req.bannerFor) {
      case BannerForType.campaign:
        targetLabel = 'Campaign';
        break;
      case BannerForType.link:
        targetLabel = 'Link';
        break;
      case BannerForType.myProfile:
        targetLabel = 'Profile';
        break;
    }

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
          _buildRow('Banner For', req.bannerFor.label),
          const SizedBox(height: 12),
          _buildRow(targetLabel, req.targetReferenceText),
          const SizedBox(height: 12),
          _buildRow('Banner Location', req.location.name),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Status',
                style: AppFonts.regularText.copyWith(
                  fontSize: 13,
                  color: AppTheme.subTextColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.containeryellow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  req.status.label,
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 12,
                    color: AppTheme.containertxt,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.regularText.copyWith(
            fontSize: 13,
            color: AppTheme.subTextColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 13.5,
              color: AppTheme.secondaryColor,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}