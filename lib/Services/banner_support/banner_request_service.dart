import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../Controller/profile_controller.dart';
import '../../Model/banner_support/banner_campaign_model.dart';
import '../../Model/banner_support/banner_location_model.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Model/banner_support/banner_user_role.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Model/campaign_details_model.dart';
import '../../Model/my_campaigns_model.dart';
import '../../Repo/common_repo.dart';
import '../../Utilities/api_constant.dart';
import 'banner_mock_data_service.dart';

class BannerRequestException implements Exception {
  final String message;
  const BannerRequestException(this.message);

  @override
  String toString() => message;
}

typedef BannerRequestGetFetcher = Future<dynamic> Function(String url);
typedef BannerRequestPostFetcher = Future<dynamic> Function(
  String url,
  Map<String, dynamic> body,
);
typedef BannerImageUploader = Future<String?> Function(File file);

/// Abstract contract for My Banner Request operations, isolated from UI and
/// ready for backend API integration.
abstract class BannerRequestService {
  Future<MyBannerRequestsResponse> fetchBannerRequestsResponse({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    String status = 'all',
  });

  Future<List<BannerRequestModel>> fetchBannerRequests({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  });

  Future<List<BannerCampaignModel>> fetchOwnedNgoCampaigns({
    required String ngoId,
  });

  Future<List<BannerLocationModel>> fetchBannerLocations();

  Future<BannerRequestModel> submitBannerRequest({
    required String userId,
    required BannerUserRole role,
    required UserSupportModel support,
    required BannerForType bannerFor,
    BannerCampaignModel? campaign,
    String? destinationUrl,
    String? profileName,
    required BannerLocationModel location,
    required String bannerTitle,
    String? redirectLink,
    required String localImagePath,
  });
}

/// Live API service for My Banner Requests (GET /api/banner-support/requests?status=...),
/// banner locations (GET /api/banner-support/locations), owned active campaigns
/// (GET /api/donor/my-campaigns), and Create Banner Request
/// (POST /api/banner-support/requests).
class ApiBannerRequestService implements BannerRequestService {
  final BannerRequestGetFetcher _getFetcher;
  final BannerRequestPostFetcher _postFetcher;
  final BannerImageUploader _imageUploader;

  ApiBannerRequestService({
    BannerRequestGetFetcher? getFetcher,
    BannerRequestPostFetcher? postFetcher,
    BannerImageUploader? imageUploader,
  })  : _getFetcher = getFetcher ??
            ((url) => Repositories().getApi(url: url, showResponse: true)),
        _postFetcher = postFetcher ??
            ((url, body) => Repositories().postApi(
                  url: url,
                  mapData: body,
                  showResponse: true,
                )),
        _imageUploader = imageUploader ?? _defaultUploadImage;

  static Future<String?> _defaultUploadImage(File file) async {
    final profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());
    return profileController.uploadFile(file);
  }

  static String _resolveApiLocationSlug(String locationId) {
    final trimmed = locationId.trim();
    if (trimmed.startsWith('loc_')) {
      return trimmed.substring(4);
    }
    return trimmed;
  }

  @override
  Future<MyBannerRequestsResponse> fetchBannerRequestsResponse({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    String status = 'all',
  }) async {
    final raw = await _getFetcher(ApiUrls.myBannerRequestsUrl(status));
    if (raw == null) {
      throw const BannerRequestException(
        'No response from server while loading banner requests.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final parsed = MyBannerRequestsResponse.fromJson(decoded);
    if (!parsed.status) {
      throw BannerRequestException(
        parsed.message ?? 'Failed to load banner requests.',
      );
    }

    return parsed;
  }

  @override
  Future<List<BannerRequestModel>> fetchBannerRequests({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  }) async {
    final response = await fetchBannerRequestsResponse(
      userId: userId,
      role: role,
      displayName: displayName,
      status: 'all',
    );
    return response.requests;
  }

  @override
  Future<List<BannerCampaignModel>> fetchOwnedNgoCampaigns({
    required String ngoId,
  }) async {
    final raw = await _getFetcher(ApiUrls.myCampaignsUrl);
    if (raw == null) {
      throw const BannerRequestException(
        'No response from server while loading your active campaigns.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final model = MyCampaignsModel.fromJson(decoded);
    final rawStatus = decoded['status'];
    final rawList = model.myCampaigns ?? const <CampaignDetailsData>[];
    final bool isSuccess = model.status == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success' ||
        (rawStatus != false && rawList.isNotEmpty);

    if (!isSuccess) {
      throw BannerRequestException(
        decoded['message']?.toString().trim().isNotEmpty == true
            ? decoded['message'].toString().trim()
            : 'Failed to load your active campaigns.',
      );
    }

    final result = <BannerCampaignModel>[];

    for (final item in rawList) {
      // Match MyCampaignsScreen Active tab logic: isCompleted == false -> isOngoing == true
      if (!item.isOngoing) continue;
      final campId = (item.sId != null && item.sId!.trim().isNotEmpty)
          ? item.sId!.trim()
          : (item.campaignId?.trim() ?? '');
      final title = (item.title ?? '').trim();
      if (campId.isEmpty || title.isEmpty) continue;

      result.add(
        BannerCampaignModel(
          id: campId,
          ownerNgoId: (item.userId != null && item.userId!.trim().isNotEmpty)
              ? item.userId!.trim()
              : ngoId,
          title: title,
          targetAmount: item.goalAmount,
          status: (item.status != null && item.status!.trim().isNotEmpty)
              ? item.status!.trim()
              : 'Active',
          imageUrl: item.allImages.isNotEmpty
              ? item.allImages.first
              : item.imageUrl,
        ),
      );
    }

    if (kDebugMode) {
      debugPrint(
        '[SelectCampaign] GET ${ApiUrls.myCampaignsUrl} -> parsed=${rawList.length}, filtered=${result.length}, ngoId=$ngoId',
      );
    }

    return result;
  }

  @override
  Future<List<BannerLocationModel>> fetchBannerLocations() async {
    final raw = await _getFetcher(ApiUrls.bannerLocationsUrl);
    if (raw == null) {
      throw const BannerRequestException(
        'No response from server while loading banner locations.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final rawStatus = decoded['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success';

    if (!isSuccess) {
      throw BannerRequestException(
        decoded['message']?.toString().trim().isNotEmpty == true
            ? decoded['message'].toString().trim()
            : 'Failed to load banner locations.',
      );
    }

    final dynamic rawList = decoded['locations'] ??
        (decoded['data'] is List
            ? decoded['data']
            : decoded['data'] is Map
                ? (decoded['data'] as Map)['locations']
                : null);

    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map>()
        .map((e) => BannerLocationModel.fromJson(Map<String, dynamic>.from(e)))
        .where((loc) => loc.id.isNotEmpty && loc.name.isNotEmpty)
        .toList();
  }

  @override
  Future<BannerRequestModel> submitBannerRequest({
    required String userId,
    required BannerUserRole role,
    required UserSupportModel support,
    required BannerForType bannerFor,
    BannerCampaignModel? campaign,
    String? destinationUrl,
    String? profileName,
    required BannerLocationModel location,
    required String bannerTitle,
    String? redirectLink,
    required String localImagePath,
  }) async {
    final trimmedPath = localImagePath.trim();
    final String? uploadedImageUrl;
    if (trimmedPath.startsWith('http://') ||
        trimmedPath.startsWith('https://')) {
      uploadedImageUrl = trimmedPath;
    } else {
      final file = File(trimmedPath);
      if (!file.existsSync()) {
        throw const BannerRequestException(
          'Selected banner image file could not be found.',
        );
      }
      uploadedImageUrl = await _imageUploader(file);
    }

    if (uploadedImageUrl == null || uploadedImageUrl.trim().isEmpty) {
      throw const BannerRequestException(
        'Failed to upload banner image. Please try again.',
      );
    }

    final Map<String, dynamic> body = {
      'supportId': support.id,
      'bannerFor': bannerFor.label,
      if (bannerFor == BannerForType.campaign &&
          campaign != null &&
          campaign.id.trim().isNotEmpty)
        'campaignId': campaign.id.trim(),
      'location': _resolveApiLocationSlug(location.id),
      'imageUrl': uploadedImageUrl.trim(),
      'title': bannerTitle.trim(),
      if (bannerFor == BannerForType.campaign &&
          redirectLink != null &&
          redirectLink.trim().isNotEmpty)
        'redirectLink': redirectLink.trim()
      else if (bannerFor == BannerForType.link &&
          destinationUrl != null &&
          destinationUrl.trim().isNotEmpty)
        'redirectLink': destinationUrl.trim(),
    };

    final raw = await _postFetcher(ApiUrls.createBannerRequestUrl, body);
    if (raw == null) {
      throw const BannerRequestException(
        'No response from server while submitting banner request.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final rawStatus = decoded['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 201 ||
        rawStatus == 'success';

    if (!isSuccess) {
      throw BannerRequestException(
        decoded['message']?.toString().trim().isNotEmpty == true
            ? decoded['message'].toString().trim()
            : 'Failed to submit banner request.',
      );
    }

    final Map<String, dynamic> dataMap = decoded['data'] is Map
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;

    final parsed = BannerRequestModel.fromJson(dataMap);
    return parsed.copyWith(
      userId: parsed.userId.isNotEmpty ? parsed.userId : userId,
      userRole: role,
      supportId: parsed.supportId.isNotEmpty ? parsed.supportId : support.id,
      supportPlanName: parsed.supportPlanName.isNotEmpty
          ? parsed.supportPlanName
          : support.planName,
      bannerFor: bannerFor,
      hasBannerFor: true,
      campaignId: parsed.campaignId ??
          (bannerFor == BannerForType.campaign ? campaign?.id : null),
      campaignTitle: parsed.campaignTitle ??
          (bannerFor == BannerForType.campaign ? campaign?.title : null),
      destinationUrl: parsed.destinationUrl ??
          (bannerFor == BannerForType.link ? destinationUrl?.trim() : null),
      profileId: parsed.profileId ??
          (bannerFor == BannerForType.myProfile ? userId : null),
      profileName: parsed.profileName ??
          (bannerFor == BannerForType.myProfile ? profileName : null),
      location: parsed.location.name.isNotEmpty ? parsed.location : location,
      bannerTitle: parsed.bannerTitle.isNotEmpty
          ? parsed.bannerTitle
          : bannerTitle.trim(),
      redirectLink: parsed.redirectLink ??
          (redirectLink != null && redirectLink.trim().isNotEmpty
              ? redirectLink.trim()
              : null),
      networkImageUrl: parsed.networkImageUrl ?? uploadedImageUrl.trim(),
      localImagePath: trimmedPath,
    );
  }
}

class MockBannerRequestService implements BannerRequestService {
  final BannerMockDataService _mockData;

  MockBannerRequestService({BannerMockDataService? mockData})
      : _mockData = mockData ?? BannerMockDataService.instance;

  @override
  Future<MyBannerRequestsResponse> fetchBannerRequestsResponse({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    String status = 'all',
  }) async {
    _mockData.ensureInitialized(
      userId: userId,
      role: role,
      displayName: displayName,
    );
    final all = _mockData.bannerRequests;
    final pending = all
        .where((r) => r.status == BannerRequestStatus.pendingApproval)
        .toList();
    final live =
        all.where((r) => r.status == BannerRequestStatus.live).toList();
    final rejected =
        all.where((r) => r.status == BannerRequestStatus.rejected).toList();
    final expired =
        all.where((r) => r.status == BannerRequestStatus.expired).toList();

    final List<BannerRequestModel> filtered;
    switch (status.toLowerCase()) {
      case 'pending':
        filtered = pending;
        break;
      case 'live':
        filtered = live;
        break;
      case 'rejected':
        filtered = rejected;
        break;
      case 'expired':
        filtered = expired;
        break;
      default:
        filtered = all;
        break;
    }

    return MyBannerRequestsResponse(
      status: true,
      counts: BannerRequestCounts(
        all: all.length,
        pending: pending.length,
        live: live.length,
        rejected: rejected.length,
        expired: expired.length,
      ),
      count: filtered.length,
      requests: filtered,
    );
  }

  @override
  Future<List<BannerRequestModel>> fetchBannerRequests({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  }) async {
    _mockData.ensureInitialized(
      userId: userId,
      role: role,
      displayName: displayName,
    );
    return _mockData.bannerRequests;
  }

  @override
  Future<List<BannerCampaignModel>> fetchOwnedNgoCampaigns({
    required String ngoId,
  }) async {
    final all = _mockData.getSampleCampaigns(ngoId);
    // Strictly filter to campaigns belonging only to the logged-in NGO
    return all.where((c) => c.ownerNgoId == ngoId).toList();
  }

  @override
  Future<List<BannerLocationModel>> fetchBannerLocations() async {
    return _mockData.bannerLocations;
  }

  @override
  Future<BannerRequestModel> submitBannerRequest({
    required String userId,
    required BannerUserRole role,
    required UserSupportModel support,
    required BannerForType bannerFor,
    BannerCampaignModel? campaign,
    String? destinationUrl,
    String? profileName,
    required BannerLocationModel location,
    required String bannerTitle,
    String? redirectLink,
    required String localImagePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final consumed = _mockData.consumeRequestForSupport(support.id);
    if (!consumed) {
      throw const BannerRequestException(
        'Selected support is no longer active or has no remaining banner requests.',
      );
    }

    final now = DateTime.now();
    final newRequest = BannerRequestModel(
      id: _mockData.nextId('req_mock'),
      userId: userId,
      userRole: role,
      supportId: support.id,
      supportPlanName: support.planName,
      bannerFor: bannerFor,
      campaignId: bannerFor == BannerForType.campaign ? campaign?.id : null,
      campaignTitle:
          bannerFor == BannerForType.campaign ? campaign?.title : null,
      destinationUrl:
          bannerFor == BannerForType.link ? destinationUrl?.trim() : null,
      profileId: bannerFor == BannerForType.myProfile ? userId : null,
      profileName: bannerFor == BannerForType.myProfile
          ? (profileName?.isNotEmpty == true ? profileName : 'My NGO Profile')
          : null,
      location: location,
      bannerTitle: bannerTitle.trim(),
      redirectLink: (redirectLink != null && redirectLink.trim().isNotEmpty)
          ? redirectLink.trim()
          : null,
      localImagePath: localImagePath,
      submittedAt: now,
      status: BannerRequestStatus.pendingApproval,
      isMockRecord: true,
    );

    _mockData.addBannerRequest(newRequest);
    return newRequest;
  }
}
