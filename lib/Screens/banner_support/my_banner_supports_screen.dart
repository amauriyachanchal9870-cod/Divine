import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Controller/banner_support_controller.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Routes/my_routes.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/banner_formatters.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Widget/banner_support/support_status_card.dart';

class MyBannerSupportsScreen extends StatefulWidget {
  const MyBannerSupportsScreen({super.key});

  @override
  State<MyBannerSupportsScreen> createState() => _MyBannerSupportsScreenState();
}

class _MyBannerSupportsScreenState extends State<MyBannerSupportsScreen> {
  late final BannerSupportController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerSupportController>()
        ? Get.find<BannerSupportController>()
        : Get.put(BannerSupportController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchPurchasedSupports();
    });
  }

  void _openSupportAction(UserSupportModel support) {
    if (support.isEligibleForNewRequest) {
      final reqCtrl = Get.isRegistered<BannerRequestController>()
          ? Get.find<BannerRequestController>()
          : Get.put(BannerRequestController());
      reqCtrl.prepareCreateForm(preferredSupport: support);
      Get.toNamed(
        MyRouters.createBannerRequestScreen,
        arguments: {'preferredSupport': support},
      );
      return;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.greyDividerE0,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  support.planName,
                  style: AppFonts.titleStyle.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  'Status: ${support.status.label}',
                  style: AppFonts.semiBoldText.copyWith(
                    color: AppTheme.primaryDeepBlue,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 14),
                if (support.supportId != null &&
                    support.supportId!.trim().isNotEmpty)
                  _detailRow('Support ID', support.supportId!.trim()),
                _detailRow('Amount', support.effectiveAmountFormatted),
                _detailRow('Duration', support.effectiveDurationLabel),
                if (support.hasStartDate && support.hasEndDate)
                  _detailRow(
                    'Validity',
                    BannerFormatters.formatDateRange(
                      support.startDate,
                      support.endDate,
                    ),
                  )
                else if (support.validTillFormatted != null &&
                    support.validTillFormatted!.trim().isNotEmpty)
                  _detailRow('Valid Till', support.validTillFormatted!.trim()),
                _detailRow(
                  'Banner Requests Used',
                  support.effectiveRequestsSummary,
                ),
                _detailRow('Remaining Requests', '${support.remainingRequests}'),
                if (support.hasPaymentMethod)
                  _detailRow('Payment Method', support.paymentMethod.label),
                if (support.transactionId.isNotEmpty)
                  _detailRow('Transaction ID', support.transactionId),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeepBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _detailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppFonts.regularText.copyWith(
              color: AppTheme.subTextColor,
              fontSize: 13,
            ),
          ),
          Text(
            val,
            style: AppFonts.semiBoldText.copyWith(
              color: AppTheme.secondaryColor,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.myBannerSupports.tr,
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final items = controller.filteredSupports;
        final currentTab = controller.selectedSupportFilter.value;

        return Column(
          children: [
            const SizedBox(height: 8),
            _buildFilterTabs(currentTab),
            const SizedBox(height: 12),
            Expanded(
              child: controller.isLoadingSupports.value && items.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryDeepBlue,
                      ),
                    )
                  : items.isEmpty
                      ? _buildEmptyOrErrorState(currentTab)
                      : RefreshIndicator(
                          onRefresh: () => controller.fetchPurchasedSupports(),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, index) {
                              final item = items[index];
                              return SupportStatusCard(
                                support: item,
                                onTap: () => _openSupportAction(item),
                              );
                            },
                          ),
                        ),
            ),
            _buildAddAnotherBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildFilterTabs(SupportFilterTab activeTab) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.greyBg100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTabItem(
              label: 'All Supports (${controller.allSupportsCount})',
              isSelected: activeTab == SupportFilterTab.all,
              onTap: () => controller.setSupportFilter(SupportFilterTab.all),
            ),
            _buildTabItem(
              label: 'Active (${controller.activeSupportsCount})',
              isSelected: activeTab == SupportFilterTab.active,
              onTap: () => controller.setSupportFilter(SupportFilterTab.active),
            ),
            _buildTabItem(
              label: 'Upcoming (${controller.upcomingSupportsCount})',
              isSelected: activeTab == SupportFilterTab.upcoming,
              onTap: () =>
                  controller.setSupportFilter(SupportFilterTab.upcoming),
            ),
            _buildTabItem(
              label: 'Expired (${controller.expiredSupportsCount})',
              isSelected: activeTab == SupportFilterTab.expired,
              onTap: () =>
                  controller.setSupportFilter(SupportFilterTab.expired),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryDeepBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 12,
                color: isSelected ? Colors.white : AppTheme.subTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyOrErrorState(SupportFilterTab tab) {
    final bool hasError = controller.supportsErrorMessage.isNotEmpty;
    String msg;
    if (hasError) {
      msg = controller.supportsErrorMessage.value;
    } else if (tab == SupportFilterTab.active) {
      msg = 'You have no active banner supports.';
    } else if (tab == SupportFilterTab.upcoming) {
      msg = 'You have no upcoming banner supports.';
    } else if (tab == SupportFilterTab.expired) {
      msg = 'No expired banner supports.';
    } else {
      msg = 'No banner supports found.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasError
                  ? Icons.error_outline_rounded
                  : Icons.workspace_premium_outlined,
              size: 48,
              color: hasError ? AppTheme.redColor : AppTheme.textGrey400,
            ),
            const SizedBox(height: 12),
            Text(
              msg,
              style: AppFonts.mediumText.copyWith(
                color: AppTheme.textGrey500,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => controller.fetchPurchasedSupports(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryDeepBlue,
                side: BorderSide(
                  color: AppTheme.primaryDeepBlue.withValues(alpha: 0.35),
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
      ),
    );
  }

  Widget _buildAddAnotherBottomBar() {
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
          child: ElevatedButton.icon(
            onPressed: () {
              if (Get.previousRoute == MyRouters.bannerSupportScreen) {
                Get.back();
              } else {
                Get.toNamed(MyRouters.bannerSupportScreen);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDeepBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              AppString.addAnotherSupport.tr,
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 15,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
