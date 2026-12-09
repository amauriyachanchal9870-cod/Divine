import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/custom_appbar.dart';
import '../controllers/withdrawal_controller.dart';
import '../widgets/withdrawal_filter_tab.dart';
import '../widgets/withdrawal_request_card.dart';

class WithdrawalRequestsScreen extends StatefulWidget {
  const WithdrawalRequestsScreen({super.key});

  @override
  State<WithdrawalRequestsScreen> createState() =>
      _WithdrawalRequestsScreenState();
}

class _WithdrawalRequestsScreenState extends State<WithdrawalRequestsScreen> {
  late final WithdrawalController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<WithdrawalController>()
        ? Get.find<WithdrawalController>()
        : Get.put(WithdrawalController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchWithdrawalRequests(
        filterTab: controller.selectedFilter.value,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: 'Withdrawal Requests',
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final filtered = controller.filteredRequests;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WithdrawalFilterTabBar(
              selectedTab: controller.selectedFilter.value,
              countForTab: controller.countForTab,
              onSelect: controller.setFilter,
            ),
            Expanded(
              child: controller.isLoading.value && controller.requests.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryDeepBlue,
                      ),
                    )
                  : controller.requestsErrorMessage.value.isNotEmpty &&
                          filtered.isEmpty
                      ? Center(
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
                                  controller.requestsErrorMessage.value,
                                  textAlign: TextAlign.center,
                                  style: AppFonts.mediumText.copyWith(
                                    color: AppTheme.subTextColor,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () =>
                                      controller.fetchWithdrawalRequests(
                                    filterTab: controller.selectedFilter.value,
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
                        )
                      : filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.receipt_long_outlined,
                                      size: 42,
                                      color: AppTheme.textGrey400,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No withdrawal requests found',
                                      style: AppFonts.mediumText.copyWith(
                                        fontSize: 14,
                                        color: AppTheme.subTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () =>
                                  controller.fetchWithdrawalRequests(
                                filterTab: controller.selectedFilter.value,
                              ),
                              child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, index) {
                              final request = filtered[index];
                              return WithdrawalRequestCard(
                                request: request,
                                onTap: () {
                                  controller.openRequestDetails(request);
                                  Get.toNamed(
                                    MyRouters.withdrawalDetailsScreen,
                                    arguments: request,
                                  );
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      }),
    );
  }
}
