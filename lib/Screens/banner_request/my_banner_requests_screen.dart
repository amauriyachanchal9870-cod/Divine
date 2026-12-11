import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Routes/my_routes.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Widget/banner_support/banner_request_card.dart';

class MyBannerRequestsScreen extends StatefulWidget {
  const MyBannerRequestsScreen({super.key});

  @override
  State<MyBannerRequestsScreen> createState() => _MyBannerRequestsScreenState();
}

class _MyBannerRequestsScreenState extends State<MyBannerRequestsScreen> {
  late final BannerRequestController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerRequestController>()
        ? Get.find<BannerRequestController>()
        : Get.put(BannerRequestController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchBannerRequests();
    });
  }

  void _showRequestDetails(BannerRequestModel request) {
    final String? targetRef = request.targetReferenceOrNull;
    final String requestedAt = request.effectiveRequestedAt;
    final String validityRange = request.effectiveValidityRange;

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
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: request.location.aspectRatio,
                    child: _buildPreviewImage(request),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  request.bannerTitle,
                  style: AppFonts.titleStyle.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  _statusDescription(request.status),
                  style: AppFonts.regularText.copyWith(
                    fontSize: 12.5,
                    color: AppTheme.subTextColor,
                  ),
                ),
                if (request.status == BannerRequestStatus.rejected &&
                    request.rejectionReason != null &&
                    request.rejectionReason!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.redColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.redColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      'Rejection Reason: ${request.rejectionReason}',
                      style: AppFonts.mediumText.copyWith(
                        fontSize: 12.5,
                        color: AppTheme.redTextColor,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (request.requestId != null &&
                    request.requestId!.trim().isNotEmpty)
                  _detailRow('Request ID', request.requestId!.trim()),
                _detailRow('Status', request.effectiveStatusLabel),
                if (request.supportPlanName.trim().isNotEmpty)
                  _detailRow('Support Plan', request.supportPlanName.trim()),
                if (request.hasBannerFor)
                  _detailRow('Banner For', request.bannerFor.label),
                if (targetRef != null) _detailRow('Target', targetRef),
                if (request.location.name.trim().isNotEmpty)
                  _detailRow('Banner Location', request.location.name.trim()),
                if (requestedAt.isNotEmpty)
                  _detailRow('Requested On', requestedAt),
                if (validityRange.isNotEmpty)
                  _detailRow('Validity Period', validityRange),
                if (request.redirectLink != null &&
                    request.redirectLink!.trim().isNotEmpty)
                  _detailRow('Redirect Link', request.redirectLink!.trim()),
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

  Widget _buildPreviewImage(BannerRequestModel request) {
    if (request.localImagePath != null &&
        request.localImagePath!.isNotEmpty &&
        File(request.localImagePath!).existsSync()) {
      return Image.file(File(request.localImagePath!), fit: BoxFit.cover);
    }
    if (request.networkImageUrl != null &&
        request.networkImageUrl!.trim().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: request.networkImageUrl!.trim(),
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: AppTheme.greyBg100),
        errorWidget: (_, __, ___) => _buildEmptyImageBox(),
      );
    }
    if (request.localAssetImage != null &&
        request.localAssetImage!.trim().isNotEmpty) {
      return Image.asset(
        request.localAssetImage!.trim(),
        fit: BoxFit.cover,
      );
    }
    return _buildEmptyImageBox();
  }

  Widget _buildEmptyImageBox() {
    return Container(
      color: AppTheme.greyBg100,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: AppTheme.textGrey400,
        ),
      ),
    );
  }

  String _statusDescription(BannerRequestStatus status) {
    switch (status) {
      case BannerRequestStatus.pendingApproval:
        return 'Request submitted successfully. Waiting for Admin approval.';
      case BannerRequestStatus.live:
        return 'Approved by Admin. Banner is currently displayed at the selected location.';
      case BannerRequestStatus.rejected:
        return 'Not approved by Admin. Review the reason below and submit a new request if needed.';
      case BannerRequestStatus.expired:
        return 'Banner display period has ended.';
    }
  }

  Widget _detailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppFonts.regularText.copyWith(
                fontSize: 12.5,
                color: AppTheme.subTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              val,
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 12.5,
                color: AppTheme.secondaryColor,
              ),
              textAlign: TextAlign.right,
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
        titleText: AppString.myBannerRequests.tr,
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final requests = controller.filteredRequests;
        final activeTab = controller.selectedRequestFilter.value;

        return Column(
          children: [
            const SizedBox(height: 8),
            _buildFilterTabs(activeTab),
            const SizedBox(height: 12),
            Expanded(
              child: controller.isLoadingRequests.value && requests.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryDeepBlue,
                      ),
                    )
                  : requests.isEmpty
                      ? _buildEmptyOrErrorState(activeTab)
                      : RefreshIndicator(
                          onRefresh: () => controller.fetchBannerRequests(),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            itemCount: requests.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, index) {
                              final req = requests[index];
                              return BannerRequestCard(
                                request: req,
                                onTap: () => _showRequestDetails(req),
                              );
                            },
                          ),
                        ),
            ),
            _buildCreateNewBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildFilterTabs(BannerRequestFilterTab activeTab) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.greyBg100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTab(
                      label: 'All (${controller.allRequestsCount})',
                      isSelected: activeTab == BannerRequestFilterTab.all,
                      onTap: () => controller.setRequestFilter(
                        BannerRequestFilterTab.all,
                      ),
                    ),
                    _buildTab(
                      label: 'Pending (${controller.pendingRequestsCount})',
                      isSelected: activeTab == BannerRequestFilterTab.pending,
                      onTap: () => controller.setRequestFilter(
                        BannerRequestFilterTab.pending,
                      ),
                    ),
                    _buildTab(
                      label: 'Live (${controller.liveRequestsCount})',
                      isSelected: activeTab == BannerRequestFilterTab.live,
                      onTap: () => controller.setRequestFilter(
                        BannerRequestFilterTab.live,
                      ),
                    ),
                    _buildTab(
                      label: 'Rejected (${controller.rejectedRequestsCount})',
                      isSelected: activeTab == BannerRequestFilterTab.rejected,
                      onTap: () => controller.setRequestFilter(
                        BannerRequestFilterTab.rejected,
                      ),
                    ),
                    _buildTab(
                      label: 'Expired (${controller.expiredRequestsCount})',
                      isSelected: activeTab == BannerRequestFilterTab.expired,
                      onTap: () => controller.setRequestFilter(
                        BannerRequestFilterTab.expired,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDeepBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 11.5,
            color: isSelected ? Colors.white : AppTheme.subTextColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildEmptyOrErrorState(BannerRequestFilterTab tab) {
    final bool hasError = controller.requestsErrorMessage.isNotEmpty;
    String message;
    if (hasError) {
      message = controller.requestsErrorMessage.value;
    } else if (tab == BannerRequestFilterTab.pending) {
      message = 'No pending banner requests.';
    } else if (tab == BannerRequestFilterTab.live) {
      message = 'No live banner requests currently.';
    } else if (tab == BannerRequestFilterTab.rejected) {
      message = 'No rejected banner requests.';
    } else if (tab == BannerRequestFilterTab.expired) {
      message = 'No expired banner requests.';
    } else {
      message = 'No banner requests yet.';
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
                  : Icons.photo_library_outlined,
              size: 48,
              color: hasError ? AppTheme.redColor : AppTheme.textGrey400,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppFonts.mediumText.copyWith(
                color: AppTheme.textGrey500,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => controller.fetchBannerRequests(),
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

  Widget _buildCreateNewBottomBar() {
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
              Get.toNamed(
                MyRouters.createBannerRequestScreen,
                arguments: {'fromMyRequests': true},
              );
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
              AppString.createNewBannerRequest.tr,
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
