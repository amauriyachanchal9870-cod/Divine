import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/banner_request_controller.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Model/banner_support/banner_user_role.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Routes/my_routes.dart';
import '../../Services/banner_support/banner_image_crop_service.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Utilities/custom_textfield.dart';
import '../../Widget/banner_support/banner_image_upload_section.dart';
import '../../Widget/banner_support/banner_location_tile.dart';

class CreateBannerRequestScreen extends StatefulWidget {
  const CreateBannerRequestScreen({super.key});

  @override
  State<CreateBannerRequestScreen> createState() =>
      _CreateBannerRequestScreenState();
}

class _CreateBannerRequestScreenState extends State<CreateBannerRequestScreen> {
  late final BannerRequestController controller;
  bool _fromMyRequests = false;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerRequestController>()
        ? Get.find<BannerRequestController>()
        : Get.put(BannerRequestController());

    final args = Get.arguments;
    if (args is Map && args['fromMyRequests'] == true) {
      _fromMyRequests = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final UserSupportModel? preferred =
          (args is Map && args['preferredSupport'] is UserSupportModel)
              ? args['preferredSupport'] as UserSupportModel
              : null;
      controller.prepareCreateForm(preferredSupport: preferred);
    });
  }

  void _openChangeSupportSheet() {
    final eligible = controller.eligibleSupports;
    if (eligible.isEmpty) return;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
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
              Text(
                'Select Active Support',
                style: AppFonts.titleStyle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: Obx(() {
                  final list = controller.eligibleSupports;
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final sup = list[index];
                      final isSelected =
                          controller.selectedSupport.value?.id == sup.id;
                      final validityText = sup.effectiveValidityLabel;
                      return GestureDetector(
                        onTap: () {
                          controller.selectSupport(sup);
                          Get.back();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryDeepBlue
                                    .withValues(alpha: 0.05)
                                : AppTheme.whiteColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryDeepBlue
                                  : AppTheme.fieldBorderColor,
                              width: isSelected ? 1.6 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sup.planName,
                                      style: AppFonts.semiBoldText.copyWith(
                                        fontSize: 14.5,
                                        color: AppTheme.secondaryColor,
                                      ),
                                    ),
                                    if (validityText.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        validityText,
                                        style: AppFonts.regularText.copyWith(
                                          fontSize: 12,
                                          color: AppTheme.subTextColor,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      'Remaining Requests: ${sup.remainingRequests} of ${sup.totalRequests}',
                                      style: AppFonts.mediumText.copyWith(
                                        fontSize: 12,
                                        color: AppTheme.greenColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? AppTheme.primaryDeepBlue
                                    : AppTheme.textGrey400,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.createBannerRequest.tr,
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final activeSupport = controller.selectedSupport.value;
        final allowedBannerFor = controller.allowedBannerForOptions;
        final selectedBannerFor = controller.selectedBannerFor.value;
        final selectedCampaign = controller.selectedCampaign.value;
        final selectedLocation = controller.selectedLocation.value;

        final double cropAspectRatio =
            selectedLocation?.aspectRatio ??
                BannerImageCropService.defaultBannerAspectRatio;
        final String cropRatioLabel =
            selectedLocation?.aspectRatioLabel ?? '16:9';

        final bool hasValidSupport =
            activeSupport != null && activeSupport.isEligibleForNewRequest;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUsingSupportSection(activeSupport),
                    const SizedBox(height: 20),

                    // Banner For (role-based; hidden for Individual / Donor)
                    if (controller.currentUserRole.value !=
                        BannerUserRole.individual) ...[
                      _buildSectionLabel('Banner For', required: true),
                      const SizedBox(height: 8),
                      _buildBannerForSelector(
                        allowedOptions: allowedBannerFor,
                        selected: selectedBannerFor,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Conditional target input
                    if (selectedBannerFor == BannerForType.campaign) ...[
                      _buildSectionLabel('Select Campaign', required: true),
                      const SizedBox(height: 8),
                      _buildPickerField(
                        hintText: 'Choose a campaign',
                        selectedValue: selectedCampaign?.title,
                        leadingIcon: Icons.campaign_outlined,
                        onTap: () =>
                            Get.toNamed(MyRouters.selectCampaignScreen),
                      ),
                      const SizedBox(height: 18),
                    ] else if (selectedBannerFor == BannerForType.link) ...[
                      _buildSectionLabel('Destination Link', required: true),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.destinationUrlController,
                        hintText: 'https://www.example.com',
                        keyboardType: TextInputType.url,
                        borderColor: AppTheme.fieldBorderColor,
                        borderRadius: 10,
                        prefix: Icon(
                          Icons.link_rounded,
                          color: AppTheme.hintTextColor,
                          size: 20,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Destination link is required';
                          }
                          if (!controller.isValidUrl(val)) {
                            return 'Enter valid URL (https://...)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                    ] else if (selectedBannerFor ==
                        BannerForType.myProfile) ...[
                      _buildMyProfileTargetBox(),
                      const SizedBox(height: 18),
                    ],

                    // Banner Location
                    _buildSectionLabel('Banner Location', required: true),
                    const SizedBox(height: 8),
                    _buildPickerField(
                      hintText: 'Choose banner location',
                      selectedValue: selectedLocation?.name,
                      leadingIcon: selectedLocation != null
                          ? resolveBannerLocationIcon(selectedLocation.iconKey)
                          : Icons.place_outlined,
                      onTap: () =>
                          Get.toNamed(MyRouters.selectBannerLocationScreen),
                    ),
                    const SizedBox(height: 18),

                    // Banner Image Upload + Cropping
                    _buildSectionLabel('Banner Image', required: true),
                    const SizedBox(height: 8),
                    BannerImageUploadSection(
                      imageFile: controller.croppedImageFile.value,
                      aspectRatio: cropAspectRatio,
                      aspectRatioLabel: cropRatioLabel,
                      errorMessage: controller.imageErrorMessage.value,
                      onPickImage: () =>
                          controller.pickAndCropBannerImage(context),
                      onReplaceImage: () =>
                          controller.pickAndCropBannerImage(context),
                      onCropAgain: () => controller.recropCurrentImage(context),
                      onRemoveImage: controller.removeSelectedImage,
                    ),
                    const SizedBox(height: 18),

                    // Banner Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionLabel('Banner Title', required: true),
                        Text(
                          '${controller.bannerTitleLength.value} / 100',
                          style: AppFonts.regularText.copyWith(
                            fontSize: 11.5,
                            color: AppTheme.hintTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: controller.bannerTitleController,
                      hintText: 'Enter banner title',
                      maxLength: 100,
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      inputFormatters: [NoSpaceAtStartFormatter()],
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Banner title is required';
                        }
                        return null;
                      },
                    ),

                    // Optional Redirect Link for Campaign
                    if (selectedBannerFor == BannerForType.campaign) ...[
                      const SizedBox(height: 18),
                      _buildSectionLabel(
                        'Redirect Link (Optional)',
                        required: false,
                      ),
                      const SizedBox(height: 8),
                      CommonTextField(
                        controller: controller.redirectLinkController,
                        hintText: 'https://www.example.com',
                        keyboardType: TextInputType.url,
                        borderColor: AppTheme.fieldBorderColor,
                        borderRadius: 10,
                        prefix: Icon(
                          Icons.link_rounded,
                          color: AppTheme.hintTextColor,
                          size: 20,
                        ),
                        validator: (val) {
                          if (val != null &&
                              val.trim().isNotEmpty &&
                              !controller.isValidUrl(val)) {
                            return 'Enter valid URL (https://...)';
                          }
                          return null;
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _buildSubmitBottomBar(
              hasValidSupport: hasValidSupport,
              isSubmitting: controller.isSubmitting.value,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildUsingSupportSection(UserSupportModel? support) {
    if (controller.isLoadingSupports.value && support == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.blueLightBg.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primaryDeepBlue.withValues(alpha: 0.25),
          ),
        ),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
              strokeWidth: 2.2,
            ),
          ),
        ),
      );
    }

    if (controller.supportsErrorMessage.value.isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.redColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.redColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.redTextColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    controller.supportsErrorMessage.value,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 13.5,
                      color: AppTheme.redTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () => controller.refreshEligibleSupports(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryDeepBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (support == null || !support.isEligibleForNewRequest) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.redColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.redColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.redTextColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No Active Banner Support Available',
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 13.5,
                      color: AppTheme.redTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'You need an active Banner Support plan with remaining request quota before submitting a banner request.',
              style: AppFonts.regularText.copyWith(
                fontSize: 12,
                color: AppTheme.subTextColor,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () => Get.toNamed(MyRouters.bannerSupportScreen),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryDeepBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Buy Banner Support',
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final bool canChange = controller.eligibleSupports.isNotEmpty;
    final String validityText = support.effectiveValidityLabel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.blueLightBg.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.primaryDeepBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primaryDeepBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  color: AppTheme.primaryDeepBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Using Support',
                      style: AppFonts.regularText.copyWith(
                        fontSize: 11,
                        color: AppTheme.subTextColor,
                      ),
                    ),
                    Text(
                      support.planName,
                      style: AppFonts.semiBoldText.copyWith(
                        fontSize: 14.5,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (canChange)
                TextButton(
                  onPressed: _openChangeSupportSheet,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryDeepBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                  child: Text(
                    'Change',
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 13,
                      color: AppTheme.primaryDeepBlue,
                    ),
                  ),
                ),
            ],
          ),
          if (validityText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppTheme.hintTextColor,
                ),
                const SizedBox(width: 6),
                Text(
                  validityText,
                  style: AppFonts.regularText.copyWith(
                    fontSize: 12,
                    color: AppTheme.subTextColor,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.layers_outlined,
                size: 13,
                color: AppTheme.hintTextColor,
              ),
              const SizedBox(width: 6),
              Text(
                'Remaining Requests: ${support.remainingRequests} of ${support.totalRequests}',
                style: AppFonts.mediumText.copyWith(
                  fontSize: 12,
                  color: AppTheme.greenColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title, {required bool required}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: AppFonts.semiBoldText.copyWith(
          fontSize: 13.5,
          color: AppTheme.secondaryColor,
        ),
        children: required
            ? [
                TextSpan(
                  text: ' *',
                  style: AppFonts.semiBoldText.copyWith(
                    color: AppTheme.redColor,
                    fontSize: 13.5,
                  ),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildBannerForSelector({
    required List<BannerForType> allowedOptions,
    required BannerForType selected,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: allowedOptions.map((option) {
        final bool isSelected = option == selected;
        return GestureDetector(
          onTap: () => controller.selectBannerFor(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryDeepBlue
                    : AppTheme.fieldBorderColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconForBannerFor(option),
                  size: 17,
                  color: isSelected ? Colors.white : AppTheme.primaryDeepBlue,
                ),
                const SizedBox(width: 7),
                Text(
                  option.label,
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 13,
                    color: isSelected ? Colors.white : AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _iconForBannerFor(BannerForType type) {
    switch (type) {
      case BannerForType.campaign:
        return Icons.campaign_outlined;
      case BannerForType.link:
        return Icons.link_rounded;
      case BannerForType.myProfile:
        return Icons.person_outline_rounded;
    }
  }

  Widget _buildMyProfileTargetBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.greyBg50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.blueLightBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.verified_outlined,
              color: AppTheme.primaryDeepBlue,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.currentDisplayName.value,
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 13.5,
                    color: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tapping this banner opens your NGO profile directly. No external link required.',
                  style: AppFonts.regularText.copyWith(
                    fontSize: 11.5,
                    color: AppTheme.subTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickerField({
    required String hintText,
    required String? selectedValue,
    required IconData leadingIcon,
    required VoidCallback onTap,
  }) {
    final bool hasValue = selectedValue != null && selectedValue.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.fieldBorderColor, width: 1.4),
        ),
        child: Row(
          children: [
            Icon(
              leadingIcon,
              size: 19,
              color: hasValue
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.hintTextColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasValue ? selectedValue : hintText,
                style: hasValue
                    ? AppFonts.mediumText.copyWith(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      )
                    : AppFonts.regularText.copyWith(
                        fontSize: 14,
                        color: AppTheme.hintTextColor,
                      ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.hintTextColor,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitBottomBar({
    required bool hasValidSupport,
    required bool isSubmitting,
  }) {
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
            onPressed: (!hasValidSupport || isSubmitting)
                ? null
                : () async {
                    final success = await controller.submitBannerRequest();
                    if (success && mounted) {
                      Get.offNamed(
                        MyRouters.bannerRequestSuccessScreen,
                        arguments: {'fromMyRequests': _fromMyRequests},
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDeepBlue,
              disabledBackgroundColor: AppTheme.textGrey400,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                : Text(
                    AppString.submitForApproval.tr,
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