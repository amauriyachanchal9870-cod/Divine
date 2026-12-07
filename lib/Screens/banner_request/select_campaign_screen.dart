import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Model/banner_support/banner_campaign_model.dart';
import '../../Utilities/app_assets.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/banner_formatters.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Utilities/helper.dart';

class SelectCampaignScreen extends StatefulWidget {
  const SelectCampaignScreen({super.key});

  @override
  State<SelectCampaignScreen> createState() => _SelectCampaignScreenState();
}

class _SelectCampaignScreenState extends State<SelectCampaignScreen> {
  late final BannerRequestController controller;
  final TextEditingController _searchController = TextEditingController();
  BannerCampaignModel? _tempSelected;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerRequestController>()
        ? Get.find<BannerRequestController>()
        : Get.put(BannerRequestController());
    _tempSelected = controller.selectedCampaign.value;
    controller.setCampaignSearchQuery('');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchNgoCampaigns();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.selectCampaign.tr,
        backgroundColor: AppTheme.whiteColor,
        showBackButton: false,
        sufFix: IconButton(
          icon: Icon(Icons.close_rounded, color: AppTheme.secondaryColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        final campaigns = controller.filteredNgoCampaigns;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                controller: _searchController,
                onChanged: controller.setCampaignSearchQuery,
                style: AppFonts.mediumText.copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search campaign...',
                  hintStyle: AppFonts.regularText.copyWith(
                    color: AppTheme.hintTextColor,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppTheme.hintTextColor,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            controller.setCampaignSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.searchBarBg,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.fieldBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.fieldBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.primaryDeepBlue),
                  ),
                ),
              ),
            ),
            Expanded(
              child: controller.isLoadingCampaigns.value && campaigns.isEmpty
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryDeepBlue,
                      ),
                    )
                  : controller.campaignsErrorMessage.value.isNotEmpty &&
                          campaigns.isEmpty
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
                                  controller.campaignsErrorMessage.value,
                                  textAlign: TextAlign.center,
                                  style: AppFonts.mediumText.copyWith(
                                    color: AppTheme.subTextColor,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () =>
                                      controller.fetchNgoCampaigns(),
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
                      : campaigns.isEmpty
                          ? Center(
                              child: Text(
                                'No active campaigns found for your NGO.',
                                style: AppFonts.mediumText.copyWith(
                                  color: AppTheme.textGrey500,
                                ),
                              ),
                            )
                          : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: campaigns.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            final camp = campaigns[index];
                            final bool isSelected =
                                _tempSelected?.id == camp.id;
                            return _buildCampaignTile(camp, isSelected);
                          },
                        ),
            ),
            _buildSelectBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildCampaignTile(BannerCampaignModel camp, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _tempSelected = camp;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryDeepBlue.withValues(alpha: 0.04)
              : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 60,
                height: 60,
                child: (camp.imageUrl != null && camp.imageUrl!.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: camp.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AppTheme.greyBg100),
                        errorWidget: (_, __, ___) => Image.asset(
                          camp.localAsset ?? AppAssets.campaignImage,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        camp.localAsset ?? AppAssets.campaignImage,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    camp.title,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 14.5,
                      color: AppTheme.secondaryColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        BannerFormatters.formatRupees(camp.targetAmount),
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 13,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '•',
                        style: AppFonts.regularText.copyWith(
                          color: AppTheme.hintTextColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        camp.status,
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 12,
                          color: camp.isActive
                              ? AppTheme.greenColor
                              : AppTheme.hintTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              size: 22,
            ),
          ],
        ),
      ),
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
                showSnackBar('Please select a campaign.', false);
                return;
              }
              controller.selectCampaign(_tempSelected!);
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

