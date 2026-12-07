import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_support_controller.dart';
import '../../Routes/my_routes.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Utilities/helper.dart';
import '../../Widget/banner_support/role_promo_banner_card.dart';
import '../../Widget/banner_support/support_plan_card.dart';

class BannerSupportScreen extends StatefulWidget {
  const BannerSupportScreen({super.key});

  @override
  State<BannerSupportScreen> createState() => _BannerSupportScreenState();
}

class _BannerSupportScreenState extends State<BannerSupportScreen> {
  late final BannerSupportController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerSupportController>()
        ? Get.find<BannerSupportController>()
        : Get.put(BannerSupportController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.bannerSupport.tr,
        backgroundColor: AppTheme.whiteColor,
        sufFix: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextButton.icon(
            onPressed: () => Get.toNamed(MyRouters.myBannerSupportsScreen),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryDeepBlue,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: AppTheme.primaryDeepBlue.withValues(alpha: 0.25),
                ),
              ),
            ),
            icon: const Icon(Icons.workspace_premium_outlined, size: 16),
            label: Text(
              AppString.mySupports.tr,
              style: AppFonts.smallText.copyWith(
                color: AppTheme.primaryDeepBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        final promo = controller.promoBanner.value;
        final plans = controller.supportPlans;
        final selected = controller.selectedPlan.value;

        if (controller.isLoadingPlans.value &&
            plans.isEmpty &&
            promo == null) {
          return Center(
            child: CircularProgressIndicator(color: AppTheme.primaryDeepBlue),
          );
        }

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadInitialData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (promo != null) ...[
                        RolePromoBannerCard(banner: promo),
                        const SizedBox(height: 22),
                      ],
                      Text(
                        AppString.chooseSupportOption.tr,
                        style: AppFonts.titleStyle.copyWith(
                          fontSize: 17,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (controller.isLoadingPlans.value && plans.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryDeepBlue,
                            ),
                          ),
                        )
                      else if (plans.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.greyBg50,
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: AppTheme.fieldBorderColor),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                controller.errorMessage.isNotEmpty
                                    ? Icons.error_outline_rounded
                                    : Icons.campaign_outlined,
                                size: 36,
                                color: controller.errorMessage.isNotEmpty
                                    ? AppTheme.redColor
                                    : AppTheme.textGrey400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                controller.errorMessage.isNotEmpty
                                    ? controller.errorMessage.value
                                    : 'No support options available right now.',
                                style: AppFonts.regularText.copyWith(
                                  color: AppTheme.textGrey500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: controller.fetchPlansAndPromo,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primaryDeepBlue,
                                  side: BorderSide(
                                    color: AppTheme.primaryDeepBlue
                                        .withValues(alpha: 0.35),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: Text(
                                  AppString.retry.tr,
                                  style: AppFonts.semiBoldText.copyWith(
                                    color: AppTheme.primaryDeepBlue,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...plans.map(
                          (plan) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SupportPlanCard(
                              plan: plan,
                              isSelected: selected?.id == plan.id,
                              onTap: () => controller.selectPlan(plan),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomBar(selected != null),
          ],
        );
      }),
    );
  }

  Widget _buildBottomBar(bool hasSelection) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: hasSelection
                ? () => Get.toNamed(MyRouters.supportSummaryScreen)
                : () => showSnackBar(
                      'Please select a support option to continue.',
                      false,
                    ),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasSelection
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              foregroundColor: AppTheme.whiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppString.proceedToSupport.tr,
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 15,
                color: AppTheme.whiteColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

