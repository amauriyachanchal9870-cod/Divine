import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../Model/banner_support/banner_campaign_model.dart';
import '../Model/banner_support/banner_location_model.dart';
import '../Model/banner_support/banner_request_model.dart';
import '../Model/banner_support/banner_user_role.dart';
import '../Model/banner_support/user_support_model.dart';
import '../Screens/banner_request/banner_image_cropper_screen.dart';
import '../Services/banner_support/banner_image_crop_service.dart';
import '../Services/banner_support/banner_request_service.dart';
import '../Services/banner_support/banner_support_service.dart';
import '../Services/banner_support/banner_user_session_helper.dart';
import '../Utilities/helper.dart';
import 'banner_support_controller.dart';

enum BannerRequestFilterTab {
  all,
  pending,
  live,
  rejected,
  expired,
}

extension BannerRequestFilterTabExtension on BannerRequestFilterTab {
  String get apiStatus {
    switch (this) {
      case BannerRequestFilterTab.all:
        return 'all';
      case BannerRequestFilterTab.pending:
        return 'pending';
      case BannerRequestFilterTab.live:
        return 'live';
      case BannerRequestFilterTab.rejected:
        return 'rejected';
      case BannerRequestFilterTab.expired:
        return 'expired';
    }
  }
}

class BannerRequestController extends GetxController {
  final BannerRequestService _requestService;
  final BannerSupportService _supportService;
  final BannerImageCropService _cropService;
  final ImagePicker _imagePicker = ImagePicker();

  BannerRequestController({
    BannerRequestService? requestService,
    BannerSupportService? supportService,
    BannerImageCropService? cropService,
  })  : _requestService = requestService ?? ApiBannerRequestService(),
        _supportService = supportService ?? ApiBannerSupportService(),
        _cropService = cropService ?? BannerImageCropService();

  // Loading & submission flags
  final RxBool isLoadingRequests = false.obs;
  final RxBool isLoadingSupports = false.obs;
  final RxBool isLoadingCampaigns = false.obs;
  final RxBool isLoadingLocations = false.obs;
  final RxBool isSubmitting = false.obs;

  // User context
  final Rx<BannerUserRole> currentUserRole = BannerUserRole.individual.obs;
  final RxString currentUserId = ''.obs;
  final RxString currentDisplayName = ''.obs;

  // My Banner Requests state
  final RxList<BannerRequestModel> bannerRequests = <BannerRequestModel>[].obs;
  final Rxn<BannerRequestCounts> requestCounts = Rxn<BannerRequestCounts>();
  final Rx<BannerRequestFilterTab> selectedRequestFilter =
      BannerRequestFilterTab.all.obs;
  final RxString requestsErrorMessage = ''.obs;

  // Eligible Supports
  final RxList<UserSupportModel> eligibleSupports = <UserSupportModel>[].obs;
  final Rxn<UserSupportModel> selectedSupport = Rxn<UserSupportModel>();
  final RxString supportsErrorMessage = ''.obs;

  // Create Form state
  final Rx<BannerForType> selectedBannerFor = BannerForType.link.obs;
  final Rxn<BannerCampaignModel> selectedCampaign = Rxn<BannerCampaignModel>();
  final Rxn<BannerLocationModel> selectedLocation = Rxn<BannerLocationModel>();
  final Rxn<File> originalImageFile = Rxn<File>();
  final Rxn<File> croppedImageFile = Rxn<File>();
  final RxString imageErrorMessage = ''.obs;

  final TextEditingController destinationUrlController = TextEditingController();
  final TextEditingController bannerTitleController = TextEditingController();
  final TextEditingController redirectLinkController = TextEditingController();
  final RxInt bannerTitleLength = 0.obs;

  // Selection screens state
  final RxList<BannerCampaignModel> ngoCampaigns = <BannerCampaignModel>[].obs;
  final RxString campaignSearchQuery = ''.obs;
  final RxString campaignsErrorMessage = ''.obs;
  final RxList<BannerLocationModel> bannerLocations =
      <BannerLocationModel>[].obs;
  final RxString locationsErrorMessage = ''.obs;

  final Rxn<BannerRequestModel> lastSubmittedRequest =
      Rxn<BannerRequestModel>();

  @override
  void onInit() {
    super.onInit();
    bannerTitleController.addListener(() {
      bannerTitleLength.value = bannerTitleController.text.length;
    });
    loadInitialData();
  }

  @override
  void onClose() {
    destinationUrlController.dispose();
    bannerTitleController.dispose();
    redirectLinkController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    await syncRoleContext();
    await Future.wait([
      fetchBannerRequests(),
      refreshEligibleSupports(),
    ]);
  }

  Future<void> syncRoleContext() async {
    final user = await BannerUserSessionHelper.resolveCurrentUser();
    final roleChanged = currentUserRole.value != user.role ||
        currentUserId.value != user.userId;

    currentUserRole.value = user.role;
    currentUserId.value = user.userId;
    currentDisplayName.value = user.displayName;

    final allowed = allowedBannerForOptions;
    if (roleChanged || !allowed.contains(selectedBannerFor.value)) {
      selectedBannerFor.value = allowed.first;
      if (!allowed.contains(BannerForType.campaign)) {
        selectedCampaign.value = null;
        ngoCampaigns.clear();
      }
    }
  }

  List<BannerForType> get allowedBannerForOptions {
    if (currentUserRole.value == BannerUserRole.ngo) {
      return const [
        BannerForType.campaign,
        BannerForType.link,
        BannerForType.myProfile,
      ];
    }
    // Individual / Donor and Corporate can only create Link banners
    return const [BannerForType.link];
  }

  Future<void> fetchBannerRequests({BannerRequestFilterTab? filterTab}) async {
    final activeTab = filterTab ?? selectedRequestFilter.value;
    try {
      isLoadingRequests.value = true;
      requestsErrorMessage.value = '';
      await syncRoleContext();
      final response = await _requestService.fetchBannerRequestsResponse(
        userId: currentUserId.value,
        role: currentUserRole.value,
        displayName: currentDisplayName.value,
        status: activeTab.apiStatus,
      );
      bannerRequests.assignAll(response.requests);
      if (response.counts != null) {
        requestCounts.value = response.counts;
      }
    } on BannerRequestException catch (e) {
      bannerRequests.clear();
      requestsErrorMessage.value = e.message;
    } catch (_) {
      bannerRequests.clear();
      requestsErrorMessage.value = 'Unable to load banner requests.';
    } finally {
      isLoadingRequests.value = false;
    }
  }

  Future<void> refreshEligibleSupports({
    UserSupportModel? preferredSupport,
  }) async {
    try {
      isLoadingSupports.value = true;
      supportsErrorMessage.value = '';
      await syncRoleContext();
      final response = await _supportService.fetchMySupportsResponse(
        userId: currentUserId.value,
        role: currentUserRole.value,
        displayName: currentDisplayName.value,
        status: 'active',
      );
      final eligible = response.supports
          .where((s) => s.status == SupportStatus.active && s.isEligibleForNewRequest)
          .toList();
      eligibleSupports.assignAll(eligible);

      if (preferredSupport != null) {
        final matched = eligible.firstWhereOrNull(
          (s) =>
              s.id == preferredSupport.id ||
              (preferredSupport.supportId != null &&
                  s.supportId == preferredSupport.supportId),
        );
        if (matched != null) {
          selectedSupport.value = matched;
          return;
        }
      }

      if (selectedSupport.value != null) {
        final stillValid = eligible.firstWhereOrNull(
          (s) => s.id == selectedSupport.value!.id,
        );
        if (stillValid != null) {
          selectedSupport.value = stillValid;
          return;
        }
      }

      selectedSupport.value = eligible.isNotEmpty ? eligible.first : null;
    } on SupportPurchaseException catch (e) {
      eligibleSupports.clear();
      selectedSupport.value = null;
      supportsErrorMessage.value = e.message;
    } catch (_) {
      eligibleSupports.clear();
      selectedSupport.value = null;
      supportsErrorMessage.value = 'Unable to load your active supports.';
    } finally {
      isLoadingSupports.value = false;
    }
  }

  Future<void> prepareCreateForm({UserSupportModel? preferredSupport}) async {
    resetFormFields();
    await syncRoleContext();
    await Future.wait([
      refreshEligibleSupports(preferredSupport: preferredSupport),
      fetchBannerLocations(),
      if (currentUserRole.value == BannerUserRole.ngo) fetchNgoCampaigns(),
    ]);
  }

  void resetFormFields() {
    selectedCampaign.value = null;
    selectedLocation.value = null;
    originalImageFile.value = null;
    croppedImageFile.value = null;
    imageErrorMessage.value = '';
    destinationUrlController.clear();
    bannerTitleController.clear();
    redirectLinkController.clear();
    bannerTitleLength.value = 0;
  }

  Future<void> setRequestFilter(BannerRequestFilterTab tab) async {
    selectedRequestFilter.value = tab;
    await fetchBannerRequests(filterTab: tab);
  }

  int get allRequestsCount =>
      requestCounts.value?.all ?? bannerRequests.length;
  int get pendingRequestsCount =>
      requestCounts.value?.pending ??
      bannerRequests
          .where((r) => r.status == BannerRequestStatus.pendingApproval)
          .length;
  int get liveRequestsCount =>
      requestCounts.value?.live ??
      bannerRequests.where((r) => r.status == BannerRequestStatus.live).length;
  int get rejectedRequestsCount =>
      requestCounts.value?.rejected ??
      bannerRequests
          .where((r) => r.status == BannerRequestStatus.rejected)
          .length;
  int get expiredRequestsCount =>
      requestCounts.value?.expired ??
      bannerRequests
          .where((r) => r.status == BannerRequestStatus.expired)
          .length;

  List<BannerRequestModel> get filteredRequests {
    switch (selectedRequestFilter.value) {
      case BannerRequestFilterTab.all:
        return bannerRequests.toList();
      case BannerRequestFilterTab.pending:
        return bannerRequests
            .where((r) => r.status == BannerRequestStatus.pendingApproval)
            .toList();
      case BannerRequestFilterTab.live:
        return bannerRequests
            .where((r) => r.status == BannerRequestStatus.live)
            .toList();
      case BannerRequestFilterTab.rejected:
        return bannerRequests
            .where((r) => r.status == BannerRequestStatus.rejected)
            .toList();
      case BannerRequestFilterTab.expired:
        return bannerRequests
            .where((r) => r.status == BannerRequestStatus.expired)
            .toList();
    }
  }

  void selectSupport(UserSupportModel support) {
    if (!support.isEligibleForNewRequest) return;
    selectedSupport.value = support;
  }

  void selectBannerFor(BannerForType type) {
    if (!allowedBannerForOptions.contains(type)) return;
    selectedBannerFor.value = type;
    if (type != BannerForType.campaign) {
      selectedCampaign.value = null;
    }
    if (type == BannerForType.myProfile) {
      redirectLinkController.clear();
    }
  }

  Future<void> fetchNgoCampaigns() async {
    try {
      isLoadingCampaigns.value = true;
      campaignsErrorMessage.value = '';
      await syncRoleContext();
      if (currentUserRole.value != BannerUserRole.ngo) {
        ngoCampaigns.clear();
        return;
      }
      final campaigns = await _requestService.fetchOwnedNgoCampaigns(
        ngoId: currentUserId.value,
      );
      ngoCampaigns.assignAll(campaigns);

      if (selectedCampaign.value != null) {
        final stillActive = campaigns.firstWhereOrNull(
          (c) => c.id == selectedCampaign.value!.id,
        );
        if (stillActive == null) {
          selectedCampaign.value = null;
        } else {
          selectedCampaign.value = stillActive;
        }
      }
    } on BannerRequestException catch (e) {
      ngoCampaigns.clear();
      campaignsErrorMessage.value = e.message;
    } catch (_) {
      ngoCampaigns.clear();
      campaignsErrorMessage.value = 'Failed to load your active campaigns.';
    } finally {
      isLoadingCampaigns.value = false;
    }
  }

  List<BannerCampaignModel> get filteredNgoCampaigns {
    final q = campaignSearchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return ngoCampaigns.toList();
    return ngoCampaigns
        .where((c) => c.title.toLowerCase().contains(q))
        .toList();
  }

  void setCampaignSearchQuery(String value) {
    campaignSearchQuery.value = value;
  }

  void selectCampaign(BannerCampaignModel campaign) {
    selectedCampaign.value = campaign;
  }

  Future<void> fetchBannerLocations({bool forceRefresh = false}) async {
    if (!forceRefresh && bannerLocations.isNotEmpty) return;
    try {
      isLoadingLocations.value = true;
      locationsErrorMessage.value = '';
      final locs = await _requestService.fetchBannerLocations();
      bannerLocations.assignAll(locs);

      if (selectedLocation.value != null) {
        final matched = locs.firstWhereOrNull(
          (l) => l.id == selectedLocation.value!.id,
        );
        if (matched != null) {
          selectedLocation.value = matched;
        }
      }
    } on BannerRequestException catch (e) {
      if (bannerLocations.isEmpty) {
        locationsErrorMessage.value = e.message;
      } else {
        showSnackBar(e.message, false);
      }
    } catch (_) {
      if (bannerLocations.isEmpty) {
        locationsErrorMessage.value = 'Failed to load banner locations.';
      } else {
        showSnackBar('Failed to load banner locations.', false);
      }
    } finally {
      isLoadingLocations.value = false;
    }
  }

  void selectLocation(BannerLocationModel location) {
    selectedLocation.value = location;
  }

  Future<void> pickAndCropBannerImage(BuildContext context) async {
    try {
      imageErrorMessage.value = '';
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (picked == null) return;

      final pickedFile = File(picked.path);
      final validation = _cropService.validatePickedFile(pickedFile);
      if (!validation.isValid) {
        imageErrorMessage.value =
            validation.errorMessage ?? 'Invalid image selected.';
        showSnackBar(imageErrorMessage.value, false);
        return;
      }

      if (!context.mounted) return;
      final croppedFile = await _openCropper(context, pickedFile);
      if (croppedFile != null) {
        originalImageFile.value = pickedFile;
        croppedImageFile.value = croppedFile;
        imageErrorMessage.value = '';
      }
    } catch (e) {
      imageErrorMessage.value = 'Unable to pick or crop image.';
      showSnackBar(imageErrorMessage.value, false);
    }
  }

  Future<void> recropCurrentImage(BuildContext context) async {
    final source = originalImageFile.value ?? croppedImageFile.value;
    if (source == null || !source.existsSync()) return;
    final croppedFile = await _openCropper(context, source);
    if (croppedFile != null) {
      croppedImageFile.value = croppedFile;
      imageErrorMessage.value = '';
    }
  }

  Future<File?> _openCropper(BuildContext context, File imageFile) async {
    final double ratio =
        _cropService.resolveAspectRatioForLocation(selectedLocation.value);
    final String ratioLabel =
        _cropService.resolveAspectRatioLabel(selectedLocation.value);

    final result = await Navigator.of(context).push<File?>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => BannerImageCropperScreen(
          imageFile: imageFile,
          aspectRatio: ratio,
          aspectRatioLabel: ratioLabel,
          locationName: selectedLocation.value?.name,
          cropService: _cropService,
        ),
      ),
    );
    return result;
  }

  void removeSelectedImage() {
    originalImageFile.value = null;
    croppedImageFile.value = null;
    imageErrorMessage.value = '';
  }

  bool isValidUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty || trimmed.contains(' ')) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        uri.host.contains('.');
  }

  String? validateCreateForm() {
    final support = selectedSupport.value;
    if (support == null || !support.isEligibleForNewRequest) {
      return 'An active banner support with remaining requests is required.';
    }

    final bannerFor = selectedBannerFor.value;
    if (!allowedBannerForOptions.contains(bannerFor)) {
      return 'Selected Banner For option is not permitted for your account role.';
    }

    if (bannerFor == BannerForType.campaign && selectedCampaign.value == null) {
      return 'Please select a campaign.';
    }

    if (bannerFor == BannerForType.link) {
      final url = destinationUrlController.text.trim();
      if (url.isEmpty) {
        return 'Please enter a destination link.';
      }
      if (!isValidUrl(url)) {
        return 'Please enter a valid URL starting with http:// or https://';
      }
    }

    if (selectedLocation.value == null) {
      return 'Please select a banner location.';
    }

    final imgFile = croppedImageFile.value;
    if (imgFile == null || !imgFile.existsSync()) {
      return 'Please upload and crop a banner image (JPG/PNG, max 2 MB).';
    }

    if (bannerTitleController.text.trim().isEmpty) {
      return 'Please enter a banner title.';
    }

    if (bannerFor == BannerForType.campaign) {
      final optionalRedirect = redirectLinkController.text.trim();
      if (optionalRedirect.isNotEmpty && !isValidUrl(optionalRedirect)) {
        return 'Please enter a valid optional redirect URL (http:// or https://).';
      }
    }

    return null;
  }

  Future<bool> submitBannerRequest() async {
    if (isSubmitting.value) return false;

    final validationError = validateCreateForm();
    if (validationError != null) {
      showSnackBar(validationError, false);
      return false;
    }

    try {
      isSubmitting.value = true;
      await syncRoleContext();

      final support = selectedSupport.value!;
      final bannerFor = selectedBannerFor.value;
      final location = selectedLocation.value!;
      final imageFile = croppedImageFile.value!;

      final created = await _requestService.submitBannerRequest(
        userId: currentUserId.value,
        role: currentUserRole.value,
        support: support,
        bannerFor: bannerFor,
        campaign: bannerFor == BannerForType.campaign
            ? selectedCampaign.value
            : null,
        destinationUrl: bannerFor == BannerForType.link
            ? destinationUrlController.text.trim()
            : null,
        profileName: bannerFor == BannerForType.myProfile
            ? currentDisplayName.value
            : null,
        location: location,
        bannerTitle: bannerTitleController.text.trim(),
        redirectLink: bannerFor == BannerForType.campaign
            ? redirectLinkController.text.trim()
            : null,
        localImagePath: imageFile.path,
      );

      lastSubmittedRequest.value = created;
      await fetchBannerRequests();
      await refreshEligibleSupports();

      if (Get.isRegistered<BannerSupportController>()) {
        await Get.find<BannerSupportController>().fetchPurchasedSupports();
      }

      resetFormFields();
      return true;
    } on BannerRequestException catch (e) {
      showSnackBar(e.message, false);
      return false;
    } catch (e) {
      showSnackBar('Failed to submit banner request. Please try again.', false);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}

