import '../../Utilities/banner_formatters.dart';
import 'support_plan_model.dart';

enum SupportStatus {
  active,
  upcoming,
  expired,
}

enum SupportPaymentMethod {
  wallet,
  paymentGateway,
}

extension SupportPaymentMethodExtension on SupportPaymentMethod {
  String get label {
    switch (this) {
      case SupportPaymentMethod.wallet:
        return 'Wallet';
      case SupportPaymentMethod.paymentGateway:
        return 'Payment Gateway';
    }
  }
}

extension SupportStatusExtension on SupportStatus {
  String get label {
    switch (this) {
      case SupportStatus.active:
        return 'Active';
      case SupportStatus.upcoming:
        return 'Upcoming';
      case SupportStatus.expired:
        return 'Expired';
    }
  }
}

class SupportTabCounts {
  final int all;
  final int active;
  final int upcoming;
  final int expired;

  const SupportTabCounts({
    required this.all,
    required this.active,
    required this.upcoming,
    required this.expired,
  });

  factory SupportTabCounts.fromJson(Map<String, dynamic> json) {
    int parseCount(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '0') ?? 0;

    return SupportTabCounts(
      all: parseCount(json['all']),
      active: parseCount(json['active']),
      upcoming: parseCount(json['upcoming']),
      expired: parseCount(json['expired']),
    );
  }
}

class UserSupportModel {
  final String id;
  final String? supportId;
  final String userId;
  final String planId;
  final String planName;
  final SupportPlanTier tier;
  final double amount;
  final String? amountFormatted;
  final int durationDays;
  final String? durationLabel;
  final int totalRequests;
  final int usedRequests;
  final int? apiRemainingRequests;
  final String? requestsSummary;
  final SupportStatus? apiStatus;
  final String? validTillFormatted;
  final String? validFromFormatted;
  final String? validityRangeFormatted;
  final bool? apiCanCreateRequest;
  final DateTime startDate;
  final DateTime endDate;
  final bool hasStartDate;
  final bool hasEndDate;
  final SupportPaymentMethod paymentMethod;
  final bool hasPaymentMethod;
  final String transactionId;
  final String? transactionIdDisplay;
  final double? remainingWalletBalance;
  final String? purchaseMessage;
  final DateTime purchasedAt;
  final bool isMockRecord;

  const UserSupportModel({
    required this.id,
    this.supportId,
    required this.userId,
    required this.planId,
    required this.planName,
    required this.tier,
    required this.amount,
    this.amountFormatted,
    required this.durationDays,
    this.durationLabel,
    required this.totalRequests,
    required this.usedRequests,
    this.apiRemainingRequests,
    this.requestsSummary,
    this.apiStatus,
    this.validTillFormatted,
    this.validFromFormatted,
    this.validityRangeFormatted,
    this.apiCanCreateRequest,
    required this.startDate,
    required this.endDate,
    this.hasStartDate = true,
    this.hasEndDate = true,
    required this.paymentMethod,
    this.hasPaymentMethod = true,
    required this.transactionId,
    this.transactionIdDisplay,
    this.remainingWalletBalance,
    this.purchaseMessage,
    required this.purchasedAt,
    this.isMockRecord = true,
  });

  String get effectiveTransactionIdDisplay {
    if (transactionIdDisplay != null &&
        transactionIdDisplay!.trim().isNotEmpty) {
      return transactionIdDisplay!.trim();
    }
    return transactionId;
  }

  int get remainingRequests {
    if (apiRemainingRequests != null) {
      return apiRemainingRequests! < 0 ? 0 : apiRemainingRequests!;
    }
    final rem = totalRequests - usedRequests;
    return rem < 0 ? 0 : rem;
  }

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

  String get effectiveRequestsSummary {
    if (requestsSummary != null && requestsSummary!.trim().isNotEmpty) {
      return requestsSummary!.trim();
    }
    return '$usedRequests / $totalRequests';
  }

  String get effectiveValidityLabel {
    final range = validityRangeFormatted?.trim();
    if (range != null && range.isNotEmpty) {
      return 'Validity: $range';
    }
    final from = validFromFormatted?.trim();
    final till = validTillFormatted?.trim();
    if (from != null && from.isNotEmpty && till != null && till.isNotEmpty) {
      return 'Validity: $from - $till';
    }
    if (hasStartDate && hasEndDate) {
      return 'Validity: ${BannerFormatters.formatDateRange(startDate, endDate)}';
    }
    if (till != null && till.isNotEmpty) {
      return 'Valid till: $till';
    }
    if (hasEndDate) {
      return 'Valid till: ${BannerFormatters.formatDayMonthYear(endDate)}';
    }
    if (from != null && from.isNotEmpty) {
      return 'Valid from: $from';
    }
    if (hasStartDate) {
      return 'Valid from: ${BannerFormatters.formatDayMonthYear(startDate)}';
    }
    return '';
  }

  /// Date-based calculation for Active, Upcoming, or Expired status.
  SupportStatus calculateStatus([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    if (today.isBefore(start)) {
      return SupportStatus.upcoming;
    }
    if (today.isAfter(end)) {
      return SupportStatus.expired;
    }
    return SupportStatus.active;
  }

  SupportStatus get status => apiStatus ?? calculateStatus();

  bool get isEligibleForNewRequest =>
      status == SupportStatus.active &&
      remainingRequests > 0 &&
      (apiCanCreateRequest ?? true);

  UserSupportModel copyWith({
    String? id,
    String? supportId,
    String? userId,
    String? planId,
    String? planName,
    SupportPlanTier? tier,
    double? amount,
    String? amountFormatted,
    int? durationDays,
    String? durationLabel,
    int? totalRequests,
    int? usedRequests,
    int? apiRemainingRequests,
    String? requestsSummary,
    SupportStatus? apiStatus,
    String? validTillFormatted,
    String? validFromFormatted,
    bool? apiCanCreateRequest,
    DateTime? startDate,
    DateTime? endDate,
    bool? hasStartDate,
    bool? hasEndDate,
    SupportPaymentMethod? paymentMethod,
    bool? hasPaymentMethod,
    String? transactionId,
    String? transactionIdDisplay,
    double? remainingWalletBalance,
    String? purchaseMessage,
    DateTime? purchasedAt,
    bool? isMockRecord,
  }) {
    return UserSupportModel(
      id: id ?? this.id,
      supportId: supportId ?? this.supportId,
      userId: userId ?? this.userId,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
      tier: tier ?? this.tier,
      amount: amount ?? this.amount,
      amountFormatted: amountFormatted ?? this.amountFormatted,
      durationDays: durationDays ?? this.durationDays,
      durationLabel: durationLabel ?? this.durationLabel,
      totalRequests: totalRequests ?? this.totalRequests,
      usedRequests: usedRequests ?? this.usedRequests,
      apiRemainingRequests: apiRemainingRequests ?? this.apiRemainingRequests,
      requestsSummary: requestsSummary ?? this.requestsSummary,
      apiStatus: apiStatus ?? this.apiStatus,
      validTillFormatted: validTillFormatted ?? this.validTillFormatted,
      validFromFormatted: validFromFormatted ?? this.validFromFormatted,
      apiCanCreateRequest: apiCanCreateRequest ?? this.apiCanCreateRequest,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      hasStartDate: hasStartDate ?? this.hasStartDate,
      hasEndDate: hasEndDate ?? this.hasEndDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      hasPaymentMethod: hasPaymentMethod ?? this.hasPaymentMethod,
      transactionId: transactionId ?? this.transactionId,
      transactionIdDisplay: transactionIdDisplay ?? this.transactionIdDisplay,
      remainingWalletBalance:
          remainingWalletBalance ?? this.remainingWalletBalance,
      purchaseMessage: purchaseMessage ?? this.purchaseMessage,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      isMockRecord: isMockRecord ?? this.isMockRecord,
    );
  }

  static SupportStatus? _parseSupportStatus(dynamic raw) {
    if (raw == null) return null;
    final normalized = raw.toString().trim().toLowerCase();
    switch (normalized) {
      case 'active':
        return SupportStatus.active;
      case 'upcoming':
        return SupportStatus.upcoming;
      case 'expired':
        return SupportStatus.expired;
      default:
        return null;
    }
  }

  static SupportPlanTier _parseTier(Map<String, dynamic> json) {
    final candidate = (json['tier'] ??
            json['planSlug'] ??
            json['slug'] ??
            json['planCode'] ??
            json['planName'] ??
            json['supportOption'] ??
            '')
        .toString()
        .toLowerCase();
    if (candidate.contains('standard')) return SupportPlanTier.standard;
    if (candidate.contains('premium')) return SupportPlanTier.premium;
    return SupportPlanTier.basic;
  }

  factory UserSupportModel.fromJson(
    Map<String, dynamic> json, {
    String? purchaseMessage,
  }) {
    final rawMethod = json['paymentMethod']?.toString();
    final bool hasMethod = rawMethod != null && rawMethod.trim().isNotEmpty;
    final methodStr = (rawMethod ?? '').toLowerCase();
    final parsedMethod = (methodStr.contains('gateway') ||
            methodStr.contains('razorpay') ||
            methodStr.contains('online'))
        ? SupportPaymentMethod.paymentGateway
        : SupportPaymentMethod.wallet;

    final dynamic rawTotal = json['totalRequestsAllowed'] ??
        json['totalRequests'] ??
        json['bannerRequestLimit'] ??
        json['bannerRequests'];
    final dynamic rawRemaining = json['remainingRequests'];
    final dynamic rawAmount = json['amount'] ?? json['amountPaid'];
    final dynamic rawRemainingBalance = json['remainingWalletBalance'];
    final dynamic rawStart = json['startDate'] ?? json['validFrom'];
    final dynamic rawEnd = json['endDate'] ?? json['validTill'];

    final DateTime? parsedStart =
        rawStart != null ? DateTime.tryParse(rawStart.toString()) : null;
    final DateTime? parsedEnd =
        rawEnd != null ? DateTime.tryParse(rawEnd.toString()) : null;

    final dynamic rawCanCreate = json['canCreateRequest'];
    bool? parsedCanCreate;
    if (rawCanCreate is bool) {
      parsedCanCreate = rawCanCreate;
    } else if (rawCanCreate != null) {
      final str = rawCanCreate.toString().trim().toLowerCase();
      if (str == 'true') parsedCanCreate = true;
      if (str == 'false') parsedCanCreate = false;
    }

    return UserSupportModel(
      id: (json['_id'] ?? json['id'] ?? json['supportId'])?.toString() ?? '',
      supportId: json['supportId']?.toString(),
      userId: json['userId']?.toString() ?? '',
      planId: (json['planId'] ?? json['planCode'] ?? json['supportId'])
              ?.toString() ??
          '',
      planName:
          (json['planName'] ?? json['supportOption'])?.toString() ?? '',
      tier: _parseTier(json),
      amount: (rawAmount is num)
          ? rawAmount.toDouble()
          : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0,
      amountFormatted:
          (json['amountFormatted'] ?? json['amountPaidFormatted'])?.toString(),
      durationDays: (json['durationDays'] is int)
          ? json['durationDays'] as int
          : int.tryParse(json['durationDays']?.toString() ?? '0') ?? 0,
      durationLabel: json['durationLabel']?.toString(),
      totalRequests: (rawTotal is int)
          ? rawTotal
          : int.tryParse(rawTotal?.toString() ?? '0') ?? 0,
      usedRequests: (json['usedRequests'] is int)
          ? json['usedRequests'] as int
          : int.tryParse(json['usedRequests']?.toString() ?? '0') ?? 0,
      apiRemainingRequests: rawRemaining == null
          ? null
          : (rawRemaining is int
              ? rawRemaining
              : int.tryParse(rawRemaining.toString())),
      requestsSummary: json['requestsSummary']?.toString(),
      apiStatus: _parseSupportStatus(json['status']),
      validTillFormatted: json['validTillFormatted']?.toString(),
      validFromFormatted: json['validFromFormatted']?.toString(),
      validityRangeFormatted: json['validityRangeFormatted']?.toString(),
      apiCanCreateRequest: parsedCanCreate,
      startDate: parsedStart ?? DateTime.now(),
      endDate: parsedEnd ?? DateTime.now(),
      hasStartDate: parsedStart != null,
      hasEndDate: parsedEnd != null,
      paymentMethod: parsedMethod,
      hasPaymentMethod: hasMethod,
      transactionId: json['transactionId']?.toString() ?? '',
      transactionIdDisplay: json['transactionIdDisplay']?.toString(),
      remainingWalletBalance: rawRemainingBalance == null
          ? null
          : (rawRemainingBalance is num
              ? rawRemainingBalance.toDouble()
              : double.tryParse(rawRemainingBalance.toString())),
      purchaseMessage:
          purchaseMessage ?? json['message']?.toString(),
      purchasedAt: DateTime.tryParse(
            (json['purchasedAt'] ?? json['createdAt'])?.toString() ?? '',
          ) ??
          DateTime.now(),
      isMockRecord: json['isMockRecord'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'supportId': supportId,
      'userId': userId,
      'planId': planId,
      'planName': planName,
      'tier': tier.name,
      'amount': amount,
      'amountFormatted': amountFormatted,
      'durationDays': durationDays,
      'durationLabel': durationLabel,
      'totalRequestsAllowed': totalRequests,
      'usedRequests': usedRequests,
      'remainingRequests': remainingRequests,
      'requestsSummary': effectiveRequestsSummary,
      'status': status.label,
      'validTillFormatted': validTillFormatted,
      'validFromFormatted': validFromFormatted,
      'canCreateRequest': isEligibleForNewRequest,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'paymentMethod': hasPaymentMethod ? paymentMethod.name : null,
      'transactionId': transactionId,
      'purchasedAt': purchasedAt.toIso8601String(),
      'isMockRecord': isMockRecord,
    };
  }
}

class MyBannerSupportsResponse {
  final bool status;
  final String? message;
  final SupportTabCounts? counts;
  final int count;
  final List<UserSupportModel> supports;

  const MyBannerSupportsResponse({
    required this.status,
    this.message,
    this.counts,
    required this.count,
    required this.supports,
  });

  factory MyBannerSupportsResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;

    final dynamic rawCounts = json['counts'] ?? dataMap?['counts'];
    final SupportTabCounts? parsedCounts = rawCounts is Map
        ? SupportTabCounts.fromJson(Map<String, dynamic>.from(rawCounts))
        : null;

    final dynamic rawSupports = json['supports'] is List
        ? json['supports']
        : (dataMap?['supports'] is List ? dataMap!['supports'] : const []);

    final List<UserSupportModel> parsedSupports = (rawSupports as List)
        .whereType<Map>()
        .map((e) => UserSupportModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final dynamic rawCount = json['count'] ?? dataMap?['count'];
    final int parsedCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '') ?? parsedSupports.length;

    final rawStatus = json['status'];
    final bool isSuccess = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 200 ||
        rawStatus == 'success';

    return MyBannerSupportsResponse(
      status: isSuccess,
      message: json['message']?.toString(),
      counts: parsedCounts,
      count: parsedCount,
      supports: parsedSupports,
    );
  }
}
