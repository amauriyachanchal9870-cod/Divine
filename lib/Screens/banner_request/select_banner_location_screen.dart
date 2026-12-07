import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Model/banner_support/banner_location_model.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Utilities/helper.dart';
import '../../Widget/banner_support/banner_location_tile.dart';

class SelectBannerLocationScreen extends StatefulWidget {
  const SelectBannerLocationScreen({super.key});

  @override
  State<SelectBannerLocationScreen> createState() =>
      _SelectBannerLocationScreenState();
}

class _SelectBannerLocationScreenState
    extends State<SelectBannerLocationScreen> {
  late final BannerRequestController controller;
  BannerLocationModel? _tempSelected;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerRequestController>()
        ? Get.find<BannerRequestController>()
        : Get.put(BannerRequestController());
    _tempSelected = controller.selectedLocation.value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchBannerLocations(forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.selectBannerLocation.tr,
        backgroundColor: AppTheme.whiteColor,
        showBackButton: false,
        sufFix: IconButton(
          icon: Icon(Icons.close_rounded, color: AppTheme.secondaryColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        final locations = controller.bannerLocations;

        return Column(
          children: [
            Expanded(
              child: controller.isLoadingLocations.value && locations.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryDeepBlue,
                      ),
                    )
                  : controller.locationsErrorMessage.value.isNotEmpty &&
                          locations.isEmpty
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
                                  controller.locationsErrorMessage.value,
                                  textAlign: TextAlign.center,
                                  style: AppFonts.mediumText.copyWith(
                                    color: AppTheme.subTextColor,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () =>
                                      controller.fetchBannerLocations(
                                    forceRefresh: true,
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
                      : locations.isEmpty
                          ? Center(
                              child: Text(
                                'No banner locations available.',
                                style: AppFonts.mediumText.copyWith(
                                  color: AppTheme.textGrey500,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                              itemCount: locations.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, index) {
                                final loc = locations[index];
                                final isSelected = _tempSelected?.id == loc.id;
                                return BannerLocationTile(
                                  location: loc,
                                  isSelected: isSelected,
                                  onTap: () {
                                    setState(() {
                                      _tempSelected = loc;
                                    });
                                  },
                                );
                              },
                            ),
            ),
            _buildSelectBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildSelectBottomBar() {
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
            onPressed: () {
              if (_tempSelected == null) {
                showSnackBar('Please select a banner location.', false);
                return;
              }
              controller.selectLocation(_tempSelected!);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _tempSelected != null
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppString.selectAction.tr,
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

