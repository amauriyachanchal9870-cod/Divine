import '../../Utilities/banner_formatters.dart';
import 'banner_location_model.dart';
import 'banner_user_role.dart';

enum BannerForType {
  campaign,
  link,
  myProfile,
}

extension BannerForTypeExtension on BannerForType {
  String get label {
    switch (this) {
      case BannerForType.campaign:
        return 'Campaign';
      case BannerForType.link:
        return 'Link';
      case BannerForType.myProfile:
        return 'My Profile';
    }
  }
}

enum BannerRequestStatus {
  pendingApproval,
  live,
  rejected,
  expired,
}

extension BannerRequestStatusExtension on BannerRequestStatus {
  String get label {
    switch (this) {
      case BannerRequestStatus.pendingApproval:
        return 'Pending Approval';
      case BannerRequestStatus.live:
        return 'Live';
      case BannerRequestStatus.rejected:
        return 'Rejected';
      case BannerRequestStatus.expired:
        return 'Expired';
    }
  }
}

class BannerRequestCounts {
  final int all;
  final int pending;
  final int live;
  final int rejected;
  final int expired;

  const BannerRequestCounts({
    required this.all,
    required this.pending,
    required this.live,
    required this.rejected,
    required this.expired,
  });

  factory BannerRequestCounts.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '0') ?? 0;

    return BannerRequestCounts(
      all: parseInt(json['all']),
      pending: parseInt(json['pending']),
      live: parseInt(json['live']),
      rejected: parseInt(json['rejected']),
      expired: parseInt(json['expired']),
    );
  }
}

class BannerRequestModel {
  final String id;
  final String? requestId;
  final String userId;
  final BannerUserRole userRole;
  final String supportId;
  final String supportPlanName;
  final BannerForType bannerFor;
  final bool hasBannerFor;
  final String? campaignId;
  final String? campaignTitle;
  final String? destinationUrl;
  final String? profileId;
  final String? profileName;
  final BannerLocationModel location;
  final String bannerTitle;
  final String? redirectLink;
  final String? localImagePath;
  final String? networkImageUrl;
  final String? localAssetImage;
  final DateTime submittedAt;
  final bool hasSubmittedAt;
  final String? requestedAtFormatted;
  final String? validityRangeFormatted;
  final DateTime? liveStartDate;
  final DateTime? liveEndDate;
  final BannerRequestStatus status;
  final String? apiStatusLabel;
  final String? rejectionReason;
  final bool isMockRecord;

  const BannerRequestModel({
    required this.id,
    this.requestId,
    required this.userId,
    required this.userRole,
    required this.supportId,
    required this.supportPlanName,
    required this.bannerFor,
    this.hasBannerFor = true,
    this.campaignId,
    this.campaignTitle,
    this.destinationUrl,
    this.profileId,
    this.profileName,
    required this.location,
    required this.bannerTitle,
    this.redirectLink,
    this.localImagePath,
    this.networkImageUrl,
    this.localAssetImage,
    required this.submittedAt,
    this.hasSubmittedAt = true,
    this.requestedAtFormatted,
    this.validityRangeFormatted,
    this.liveStartDate,
    this.liveEndDate,
    required this.status,
    this.apiStatusLabel,
    this.rejectionReason,
    this.isMockRecord = true,
  });

  String get effectiveStatusLabel {
    if (apiStatusLabel != null && apiStatusLabel!.trim().isNotEmpty) {
      return apiStatusLabel!.trim();
    }
    return status.label;
  }

  String? get targetReferenceOrNull {
    switch (bannerFor) {
      case BannerForType.campaign:
        return (campaignTitle != null && campaignTitle!.trim().isNotEmpty)
            ? campaignTitle!.trim()
            : null;
      case BannerForType.link:
        return (destinationUrl != null && destinationUrl!.trim().isNotEmpty)
            ? destinationUrl!.trim()
            : null;
      case BannerForType.myProfile:
        return (profileName != null && profileName!.trim().isNotEmpty)
            ? profileName!.trim()
            : null;
    }
  }

  String get targetReferenceText {
    final ref = targetReferenceOrNull;
    if (ref != null) return ref;
    switch (bannerFor) {
      case BannerForType.campaign:
        return 'Campaign';
      case BannerForType.link:
        return 'External Link';
      case BannerForType.myProfile:
        return 'My NGO Profile';
    }
  }

  String get effectiveRequestedAt {
    if (requestedAtFormatted != null &&
        requestedAtFormatted!.trim().isNotEmpty) {
      return requestedAtFormatted!.trim();
    }
    if (hasSubmittedAt) {
      return BannerFormatters.formatDayMonthYear(submittedAt);
    }
    return '';
  }

  String get effectiveValidityRange {
    if (validityRangeFormatted != null &&
        validityRangeFormatted!.trim().isNotEmpty) {
      return validityRangeFormatted!.trim();
    }
    if (liveStartDate != null && liveEndDate != null) {
      return BannerFormatters.formatDateRange(liveStartDate!, liveEndDate!);
    }
    return '';
  }

  static BannerRequestStatus _parseStatus(dynamic rawStatus) {
    final normalized = (rawStatus ?? '').toString().trim().toLowerCase();
    if (normalized.contains('live') || normalized.contains('approved')) {
      return BannerRequestStatus.live;
    }
    if (normalized.contains('reject')) {
      return BannerRequestStatus.rejected;
    }
    if (normalized.contains('expir')) {
      return BannerRequestStatus.expired;
    }
    return BannerRequestStatus.pendingApproval;
  }

  static BannerForType? _parseBannerFor(dynamic raw) {
    if (raw == null) return null;
    final normalized = raw.toString().trim().toLowerCase();
    if (normalized.isEmpty) return null;
    if (normalized.contains('campaign')) return BannerForType.campaign;
    if (normalized.contains('profile')) return BannerForType.myProfile;
    if (normalized.contains('link') || normalized.contains('url')) {
      return BannerForType.link;
    }
    return null;
  }

  factory BannerRequestModel.fromJson(Map<String, dynamic> json) {
    final parsedBannerFor =
        _parseBannerFor(json['bannerFor'] ?? json['targetType']);
    final rawSubmitted = json['submittedAt'] ?? json['createdAt'];
    final parsedSubmitted =
        rawSubmitted != null ? DateTime.tryParse(rawSubmitted.toString()) : null;
    final rawStart = json['liveStartDate'] ?? json['startDate'];
    final rawEnd = json['liveEndDate'] ?? json['endDate'];

    final String locId = json['location']?.toString() ?? '';
    final String locName =
        (json['locationLabel'] ?? json['locationName'] ?? locId).toString();

    String resolveIconKey(String id) {
      final lower = id.toLowerCase();
      if (lower.contains('campaign')) return 'campaigns';
      if (lower.contains('fundraiser')) return 'fundraisers';
      if (lower.contains('ngo')) return 'ngos';
      if (lower.contains('discover')) return 'discover';
      if (lower.contains('profile')) return 'profile';
      return 'home';
    }

    final rawStatus = json['status']?.toString();

    return BannerRequestModel(
      id: (json['_id'] ?? json['id'] ?? json['requestId'])?.toString() ?? '',
      requestId: json['requestId']?.toString(),
      userId: json['userId']?.toString() ?? '',
      userRole: parseBannerUserRole(json['userRole']?.toString()),
      supportId: json['supportId']?.toString() ?? '',
      supportPlanName:
          (json['supportPlanName'] ?? json['planName'])?.toString() ?? '',
      bannerFor: parsedBannerFor ?? BannerForType.link,
      hasBannerFor: parsedBannerFor != null,
      campaignId: json['campaignId']?.toString(),
      campaignTitle: json['campaignTitle']?.toString(),
      destinationUrl:
          (json['destinationUrl'] ?? json['targetUrl'])?.toString(),
      profileId: json['profileId']?.toString(),
      profileName: json['profileName']?.toString(),
      location: BannerLocationModel(
        id: locId,
        name: locName,
        iconKey: resolveIconKey(locId),
      ),
      bannerTitle: (json['title'] ?? json['bannerTitle'])?.toString() ?? '',
      redirectLink: json['redirectLink']?.toString(),
      networkImageUrl:
          (json['imageUrl'] ?? json['bannerImage'])?.toString(),
      submittedAt: parsedSubmitted ?? DateTime.now(),
      hasSubmittedAt: parsedSubmitted != null,
      requestedAtFormatted: json['requestedAtFormatted']?.toString(),
      validityRangeFormatted: json['validityRangeFormatted']?.toString(),
      liveStartDate:
          rawStart != null ? DateTime.tryParse(rawStart.toString()) : null,
      liveEndDate:
          rawEnd != null ? DateTime.tryParse(rawEnd.toString()) : null,
      status: _parseStatus(rawStatus),
      apiStatusLabel: rawStatus,
      rejectionReason: json['rejectionReason']?.toString(),
      isMockRecord: json['isMockRecord'] == true,
    );
  }

  BannerRequestModel copyWith({
    String? id,
    String? requestId,
    String? userId,
    BannerUserRole? userRole,
    String? supportId,
    String? supportPlanName,
    BannerForType? bannerFor,
    bool? hasBannerFor,
    String? campaignId,
    String? campaignTitle,
    String? destinationUrl,
    String? profileId,
    String? profileName,
    BannerLocationModel? location,
    String? bannerTitle,
    String? redirectLink,
    String? localImagePath,
    String? networkImageUrl,
    String? localAssetImage,
    DateTime? submittedAt,
    bool? hasSubmittedAt,
    String? requestedAtFormatted,
    String? validityRangeFormatted,
    DateTime? liveStartDate,
    DateTime? liveEndDate,
    BannerRequestStatus? status,
    String? apiStatusLabel,
    String? rejectionReason,
    bool? isMockRecord,
  }) {
    return BannerRequestModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      userId: userId ?? this.userId,
      userRole: userRole ?? this.userRole,
      supportId: supportId ?? this.supportId,
      supportPlanName: supportPlanName ?? this.supportPlanName,
      bannerFor: bannerFor ?? this.bannerFor,
      hasBannerFor: hasBannerFor ?? this.hasBannerFor,
      campaignId: campaignId ?? this.campaignId,
      campaignTitle: campaignTitle ?? this.campaignTitle,
      destinationUrl: destinationUrl ?? this.destinationUrl,
      profileId: profileId ?? this.profileId,
      profileName: profileName ?? this.profileName,
      location: location ?? this.location,
      bannerTitle: bannerTitle ?? this.bannerTitle,
      redirectLink: redirectLink ?? this.redirectLink,
      localImagePath: localImagePath ?? this.localImagePath,
      networkImageUrl: networkImageUrl ?? this.networkImageUrl,
      localAssetImage: localAssetImage ?? this.localAssetImage,
      submittedAt: submittedAt ?? this.submittedAt,
      hasSubmittedAt: hasSubmittedAt ?? this.hasSubmittedAt,
      requestedAtFormatted: requestedAtFormatted ?? this.requestedAtFormatted,
      validityRangeFormatted:
          validityRangeFormatted ?? this.validityRangeFormatted,
      liveStartDate: liveStartDate ?? this.liveStartDate,
      liveEndDate: liveEndDate ?? this.liveEndDate,
      status: status ?? this.status,
      apiStatusLabel: apiStatusLabel ?? this.apiStatusLabel,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isMockRecord: isMockRecord ?? this.isMockRecord,
    );
  }
}

class MyBannerRequestsResponse {
  final bool status;
  final String? message;
  final BannerRequestCounts? counts;
  final int count;
  final List<BannerRequestModel> requests;

  const MyBannerRequestsResponse({
    required this.status,
    this.message,
    this.counts,
    required this.count,
    required this.requests,
  });

  factory MyBannerRequestsResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;

    final dynamic rawCounts = json['counts'] ?? dataMap?['counts'];
    final BannerRequestCounts? parsedCounts = rawCounts is Map
        ? BannerRequestCounts.fromJson(Map<String, dynamic>.from(rawCounts))
        : null;

    final dynamic rawRequests = json['requests'] is List
        ? json['requests']
        : (dataMap?['requests'] is List ? dataMap!['requests'] : const []);

    final List<BannerRequestModel> parsedRequests = (rawRequests as List)
        .whereType<Map>()
        .map((e) => BannerRequestModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final dynamic rawCount = json['count'] ?? dataMap?['count'];
    final int parsedCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '') ?? parsedRequests.length;

    final rawStatus = json['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success';

    return MyBannerRequestsResponse(
      status: isSuccess,
      message: json['message']?.toString(),
      counts: parsedCounts,
      count: parsedCount,
      requests: parsedRequests,
    );
  }
}
