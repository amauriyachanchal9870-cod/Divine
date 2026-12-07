import '../../Utilities/banner_formatters.dart';

enum SupportPlanTier {
  basic,
  standard,
  premium,
}

class SupportPlanModel {
  final String id;
  final String? planId;
  final String name;
  final String? slug;
  final double amount;
  final int durationDays;
  final int bannerRequestsLimit;
  final SupportPlanTier tier;
  final String? iconType;
  final String? accentColor;
  final String? description;
  final int displayOrder;
  final bool isActive;
  final String? durationLabel;
  final String? requestLimitLabel;
  final String? amountFormatted;
  final String? createdAt;
  final String? updatedAt;

  const SupportPlanModel({
    required this.id,
    this.planId,
    required this.name,
    this.slug,
    required this.amount,
    required this.durationDays,
    required this.bannerRequestsLimit,
    required this.tier,
    this.iconType,
    this.accentColor,
    this.description,
    this.displayOrder = 0,
    this.isActive = true,
    this.durationLabel,
    this.requestLimitLabel,
    this.amountFormatted,
    this.createdAt,
    this.updatedAt,
  });

  String get effectiveAmountFormatted {
    if (amountFormatted != null && amountFormatted!.trim().isNotEmpty) {
      return amountFormatted!.trim();
    }
    return BannerFormatters.formatRupees(amount);
  }

  String get effectiveDurationLabel {
    if (durationLabel != null && durationLabel!.trim().isNotEmpty) {
      return durationLabel!.trim();
    }
    return '$durationDays Days';
  }

  String get effectiveRequestLimitLabel {
    if (requestLimitLabel != null && requestLimitLabel!.trim().isNotEmpty) {
      return requestLimitLabel!.trim();
    }
    return '$bannerRequestsLimit Banner ${bannerRequestsLimit == 1 ? 'Request' : 'Requests'}';
  }

  static SupportPlanTier _parseTier(Map<String, dynamic> json) {
    final candidate =
        (json['tier'] ?? json['slug'] ?? json['planId'] ?? json['name'] ?? '')
            .toString()
            .toLowerCase();
    if (candidate.contains('standard')) return SupportPlanTier.standard;
    if (candidate.contains('premium')) return SupportPlanTier.premium;
    return SupportPlanTier.basic;
  }

  factory SupportPlanModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawLimit =
        json['bannerRequestLimit'] ?? json['bannerRequestsLimit'];
    final dynamic rawId = json['_id'] ?? json['id'] ?? json['planId'];
    final dynamic rawActive = json['isActive'];

    return SupportPlanModel(
      id: rawId?.toString() ?? '',
      planId: json['planId']?.toString(),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      amount: (json['amount'] is num)
          ? (json['amount'] as num).toDouble()
          : double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      durationDays: (json['durationDays'] is int)
          ? json['durationDays'] as int
          : int.tryParse(json['durationDays']?.toString() ?? '0') ?? 0,
      bannerRequestsLimit: (rawLimit is int)
          ? rawLimit
          : int.tryParse(rawLimit?.toString() ?? '0') ?? 0,
      tier: _parseTier(json),
      iconType: json['iconType']?.toString(),
      accentColor: json['accentColor']?.toString(),
      description: json['description']?.toString(),
      displayOrder: (json['displayOrder'] is int)
          ? json['displayOrder'] as int
          : int.tryParse(json['displayOrder']?.toString() ?? '0') ?? 0,
      isActive: rawActive is bool
          ? rawActive
          : (rawActive?.toString().toLowerCase() != 'false'),
      durationLabel: json['durationLabel']?.toString(),
      requestLimitLabel: json['requestLimitLabel']?.toString(),
      amountFormatted: json['amountFormatted']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'planId': planId,
      'name': name,
      'slug': slug,
      'amount': amount,
      'durationDays': durationDays,
      'bannerRequestLimit': bannerRequestsLimit,
      'tier': tier.name,
      'iconType': iconType,
      'accentColor': accentColor,
      'description': description,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'durationLabel': durationLabel,
      'requestLimitLabel': requestLimitLabel,
      'amountFormatted': amountFormatted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class BannerSupportPlansResponse {
  final bool status;
  final String? message;
  final String? role;
  final String? roleLabel;
  final double? walletBalance;
  final List<SupportPlanModel> plans;

  const BannerSupportPlansResponse({
    required this.status,
    this.message,
    this.role,
    this.roleLabel,
    this.walletBalance,
    required this.plans,
  });

  static double? _parseBalance(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString().trim());
  }

  factory BannerSupportPlansResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;
    final Map<String, dynamic>? roleConfig = dataMap?['roleConfig'] is Map
        ? Map<String, dynamic>.from(dataMap!['roleConfig'] as Map)
        : null;

    final dynamic rawPlans = json['plans'] is List
        ? json['plans']
        : (dataMap?['plans'] is List ? dataMap!['plans'] : const []);

    final List<SupportPlanModel> parsedPlans = (rawPlans as List)
        .whereType<Map>()
        .map((item) => SupportPlanModel.fromJson(Map<String, dynamic>.from(item)))
        .where((plan) => plan.isActive)
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final double? resolvedBalance = _parseBalance(
      json['availableBalance'] ??
          json['walletBalance'] ??
          dataMap?['availableBalance'] ??
          dataMap?['walletBalance'],
    );

    final rawStatus = json['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success';

    return BannerSupportPlansResponse(
      status: isSuccess,
      message: json['message']?.toString(),
      role: (json['role'] ?? roleConfig?['roleKey'])?.toString(),
      roleLabel: (json['roleLabel'] ?? roleConfig?['roleLabel'])?.toString(),
      walletBalance: resolvedBalance,
      plans: parsedPlans,
    );
  }
}

class SupportSummaryModel {
  final String planId;
  final String? planCode;
  final String? planName;
  final String? iconType;
  final int? durationDays;
  final String? durationLabel;
  final int? bannerRequestLimit;
  final double? amount;
  final String? amountFormatted;
  final String? paymentMethod;
  final double? availableBalance;
  final bool? hasSufficientBalance;
  final double? shortfall;
  final String? scheduledStatus;
  final bool? willQueueAsUpcoming;
  final String? startDate;
  final String? endDate;
  final String? validFromFormatted;
  final String? validTillFormatted;

  const SupportSummaryModel({
    required this.planId,
    this.planCode,
    this.planName,
    this.iconType,
    this.durationDays,
    this.durationLabel,
    this.bannerRequestLimit,
    this.amount,
    this.amountFormatted,
    this.paymentMethod,
    this.availableBalance,
    this.hasSufficientBalance,
    this.shortfall,
    this.scheduledStatus,
    this.willQueueAsUpcoming,
    this.startDate,
    this.endDate,
    this.validFromFormatted,
    this.validTillFormatted,
  });

  String? get effectiveAmountFormatted {
    if (amountFormatted != null && amountFormatted!.trim().isNotEmpty) {
      return amountFormatted!.trim();
    }
    if (amount != null) {
      return BannerFormatters.formatRupees(amount!);
    }
    return null;
  }

  String? get effectiveDurationLabel {
    if (durationLabel != null && durationLabel!.trim().isNotEmpty) {
      return durationLabel!.trim();
    }
    if (durationDays != null) {
      return '$durationDays Days';
    }
    return null;
  }

  String? get effectiveValidityRange {
    final from = validFromFormatted?.trim();
    final till = validTillFormatted?.trim();
    if (from != null && from.isNotEmpty && till != null && till.isNotEmpty) {
      return '$from - $till';
    }
    if (from != null && from.isNotEmpty) return from;
    if (till != null && till.isNotEmpty) return till;
    return null;
  }

  bool? get effectiveIsSufficient {
    if (hasSufficientBalance != null) return hasSufficientBalance;
    if (availableBalance != null && amount != null) {
      return availableBalance! >= amount!;
    }
    return null;
  }

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString().trim());
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }

  static bool? _parseBool(dynamic val) {
    if (val == null) return null;
    if (val is bool) return val;
    final lower = val.toString().trim().toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
    return null;
  }

  factory SupportSummaryModel.fromJson(Map<String, dynamic> json) {
    return SupportSummaryModel(
      planId: (json['planId'] ?? json['_id'] ?? json['id'])?.toString() ?? '',
      planCode: json['planCode']?.toString(),
      planName: json['planName']?.toString(),
      iconType: json['iconType']?.toString(),
      durationDays: _parseInt(json['durationDays']),
      durationLabel: json['durationLabel']?.toString(),
      bannerRequestLimit:
          _parseInt(json['bannerRequestLimit'] ?? json['bannerRequestsLimit']),
      amount: _parseDouble(json['amount']),
      amountFormatted: json['amountFormatted']?.toString(),
      paymentMethod: json['paymentMethod']?.toString(),
      availableBalance: _parseDouble(json['availableBalance']),
      hasSufficientBalance: _parseBool(json['hasSufficientBalance']),
      shortfall: _parseDouble(json['shortfall']),
      scheduledStatus: json['scheduledStatus']?.toString(),
      willQueueAsUpcoming: _parseBool(json['willQueueAsUpcoming']),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      validFromFormatted: json['validFromFormatted']?.toString(),
      validTillFormatted: json['validTillFormatted']?.toString(),
    );
  }
}

class SupportSummaryResponse {
  final bool status;
  final String? message;
  final SupportSummaryModel? data;

  const SupportSummaryResponse({
    required this.status,
    this.message,
    this.data,
  });

  factory SupportSummaryResponse.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success';

    final Map<String, dynamic>? dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;

    return SupportSummaryResponse(
      status: isSuccess,
      message: json['message']?.toString(),
      data: dataMap != null ? SupportSummaryModel.fromJson(dataMap) : null,
    );
  }
}
