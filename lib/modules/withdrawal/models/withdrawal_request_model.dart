import 'package:intl/intl.dart';
import '../../../Utilities/banner_formatters.dart';
import '../../bank_account/models/bank_account_model.dart';

enum WithdrawalStatus {
  pending,
  approved,
  rejected,
}

extension WithdrawalStatusExtension on WithdrawalStatus {
  String get label {
    switch (this) {
      case WithdrawalStatus.pending:
        return 'Pending Review';
      case WithdrawalStatus.approved:
        return 'Approved';
      case WithdrawalStatus.rejected:
        return 'Rejected';
    }
  }

  String get shortLabel {
    switch (this) {
      case WithdrawalStatus.pending:
        return 'Pending';
      case WithdrawalStatus.approved:
        return 'Approved';
      case WithdrawalStatus.rejected:
        return 'Rejected';
    }
  }
}

WithdrawalStatus parseWithdrawalStatus(dynamic raw) {
  final normalized = (raw ?? '').toString().trim().toLowerCase();
  if (normalized.contains('approv') || normalized.contains('complet')) {
    return WithdrawalStatus.approved;
  }
  if (normalized.contains('reject')) return WithdrawalStatus.rejected;
  return WithdrawalStatus.pending;
}

enum WithdrawalFilterTabType {
  all,
  pending,
  approved,
  rejected,
}

extension WithdrawalFilterTabTypeExtension on WithdrawalFilterTabType {
  String get label {
    switch (this) {
      case WithdrawalFilterTabType.all:
        return 'All';
      case WithdrawalFilterTabType.pending:
        return 'Pending';
      case WithdrawalFilterTabType.approved:
        return 'Approved';
      case WithdrawalFilterTabType.rejected:
        return 'Rejected';
    }
  }

  String get apiStatus {
    switch (this) {
      case WithdrawalFilterTabType.all:
        return 'all';
      case WithdrawalFilterTabType.pending:
        return 'pending';
      case WithdrawalFilterTabType.approved:
        return 'approved';
      case WithdrawalFilterTabType.rejected:
        return 'rejected';
    }
  }
}

class WithdrawalRequestCounts {
  final int all;
  final int pending;
  final int approved;
  final int rejected;

  const WithdrawalRequestCounts({
    required this.all,
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  factory WithdrawalRequestCounts.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '0') ?? 0;

    return WithdrawalRequestCounts(
      all: parseInt(json['all']),
      pending: parseInt(json['pending']),
      approved: parseInt(json['approved']),
      rejected: parseInt(json['rejected']),
    );
  }
}

class WithdrawalRequestsResponse {
  final bool status;
  final WithdrawalRequestCounts? counts;
  final int count;
  final List<WithdrawalRequestModel> requests;

  const WithdrawalRequestsResponse({
    required this.status,
    this.counts,
    this.count = 0,
    required this.requests,
  });

  factory WithdrawalRequestsResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap =
        json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : null;

    final rawCounts = json['counts'] ?? dataMap?['counts'];
    final WithdrawalRequestCounts? counts = rawCounts is Map
        ? WithdrawalRequestCounts.fromJson(Map<String, dynamic>.from(rawCounts))
        : null;

    final rawRequests = json['requests'] ?? dataMap?['requests'] ?? json['data'];
    final List<WithdrawalRequestModel> items = <WithdrawalRequestModel>[];
    if (rawRequests is List) {
      for (final item in rawRequests.whereType<Map>()) {
        items.add(
          WithdrawalRequestModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final rawCount = json['count'] ?? dataMap?['count'];
    final parsedCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '') ?? items.length;

    return WithdrawalRequestsResponse(
      status: json['status'] == true || json['status'] == 'true',
      counts: counts,
      count: parsedCount,
      requests: items,
    );
  }
}

class WithdrawalTimelineStep {
  final int step;
  final String key;
  final String label;
  final String status;
  final String? subLabel;
  final String? timestamp;

  const WithdrawalTimelineStep({
    required this.step,
    required this.key,
    required this.label,
    required this.status,
    this.subLabel,
    this.timestamp,
  });

  factory WithdrawalTimelineStep.fromJson(Map<String, dynamic> json) {
    final rawStep = json['step'];
    return WithdrawalTimelineStep(
      step: rawStep is int ? rawStep : int.tryParse(rawStep?.toString() ?? '0') ?? 0,
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      subLabel: json['subLabel']?.toString(),
      timestamp: json['timestamp']?.toString(),
    );
  }
}

class WithdrawalRequestModel {
  final String id;
  final String requestId;
  final String? withdrawalType;
  final String? campaignTitle;
  final double amount;
  final String? apiAmountFormatted;
  final WithdrawalStatus status;
  final String? apiStatusLabel;
  final String bankAccountId;
  final String bankName;
  final String maskedAccountNumber;
  final String? apiBankDisplayLabel;
  final String accountHolderName;
  final String ifscCode;
  final BankAccountType accountType;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? apiRequestedOnFormatted;
  final String? apiApprovedOnFormatted;
  final String? apiRejectedOnFormatted;
  final String? note;
  final String? rejectionReason;

  const WithdrawalRequestModel({
    required this.id,
    required this.requestId,
    this.withdrawalType,
    this.campaignTitle,
    required this.amount,
    this.apiAmountFormatted,
    required this.status,
    this.apiStatusLabel,
    required this.bankAccountId,
    required this.bankName,
    required this.maskedAccountNumber,
    this.apiBankDisplayLabel,
    required this.accountHolderName,
    required this.ifscCode,
    this.accountType = BankAccountType.current,
    required this.requestedAt,
    this.approvedAt,
    this.rejectedAt,
    this.apiRequestedOnFormatted,
    this.apiApprovedOnFormatted,
    this.apiRejectedOnFormatted,
    this.note,
    this.rejectionReason,
  });

  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _dateOnlyFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeOnlyFormat = DateFormat('hh:mm a');

  String get formattedAmount {
    if (apiAmountFormatted != null && apiAmountFormatted!.trim().isNotEmpty) {
      return apiAmountFormatted!.trim();
    }
    return BannerFormatters.formatRupees(amount);
  }

  String get shortMaskedAccount {
    final cleaned = maskedAccountNumber.trim();
    if (cleaned.startsWith('XXXX XXXX ')) {
      return 'XXXX ${cleaned.substring(10)}';
    }
    return cleaned;
  }

  String get bankDisplay {
    if (apiBankDisplayLabel != null && apiBankDisplayLabel!.trim().isNotEmpty) {
      return apiBankDisplayLabel!.trim();
    }
    if (bankName.isEmpty && shortMaskedAccount.isEmpty) return '';
    if (shortMaskedAccount.isEmpty) return bankName;
    return '$bankName ($shortMaskedAccount)';
  }

  String get requestedDateFormatted => _dateOnlyFormat.format(requestedAt);
  String get requestedTimeFormatted => _timeOnlyFormat.format(requestedAt);

  String get requestedOnFormatted {
    if (apiRequestedOnFormatted != null &&
        apiRequestedOnFormatted!.trim().isNotEmpty) {
      return apiRequestedOnFormatted!.trim();
    }
    return _dateTimeFormat.format(requestedAt);
  }

  String? get approvedOnFormatted {
    if (apiApprovedOnFormatted != null &&
        apiApprovedOnFormatted!.trim().isNotEmpty) {
      return apiApprovedOnFormatted!.trim();
    }
    return approvedAt != null ? _dateTimeFormat.format(approvedAt!) : null;
  }

  String? get rejectedOnFormatted {
    if (apiRejectedOnFormatted != null &&
        apiRejectedOnFormatted!.trim().isNotEmpty) {
      return apiRejectedOnFormatted!.trim();
    }
    return rejectedAt != null ? _dateTimeFormat.format(rejectedAt!) : null;
  }

  static String? _nonEmptyOrNull(dynamic raw) {
    if (raw == null) return null;
    final trimmed = raw.toString().trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }

  WithdrawalRequestModel copyWith({
    String? id,
    String? requestId,
    String? withdrawalType,
    String? campaignTitle,
    double? amount,
    String? apiAmountFormatted,
    WithdrawalStatus? status,
    String? apiStatusLabel,
    String? bankAccountId,
    String? bankName,
    String? maskedAccountNumber,
    String? apiBankDisplayLabel,
    String? accountHolderName,
    String? ifscCode,
    BankAccountType? accountType,
    DateTime? requestedAt,
    DateTime? approvedAt,
    DateTime? rejectedAt,
    String? apiRequestedOnFormatted,
    String? apiApprovedOnFormatted,
    String? apiRejectedOnFormatted,
    String? note,
    String? rejectionReason,
  }) {
    return WithdrawalRequestModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      withdrawalType: withdrawalType ?? this.withdrawalType,
      campaignTitle: campaignTitle ?? this.campaignTitle,
      amount: amount ?? this.amount,
      apiAmountFormatted: apiAmountFormatted ?? this.apiAmountFormatted,
      status: status ?? this.status,
      apiStatusLabel: apiStatusLabel ?? this.apiStatusLabel,
      bankAccountId: bankAccountId ?? this.bankAccountId,
      bankName: bankName ?? this.bankName,
      maskedAccountNumber: maskedAccountNumber ?? this.maskedAccountNumber,
      apiBankDisplayLabel: apiBankDisplayLabel ?? this.apiBankDisplayLabel,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      ifscCode: ifscCode ?? this.ifscCode,
      accountType: accountType ?? this.accountType,
      requestedAt: requestedAt ?? this.requestedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      apiRequestedOnFormatted:
          apiRequestedOnFormatted ?? this.apiRequestedOnFormatted,
      apiApprovedOnFormatted:
          apiApprovedOnFormatted ?? this.apiApprovedOnFormatted,
      apiRejectedOnFormatted:
          apiRejectedOnFormatted ?? this.apiRejectedOnFormatted,
      note: note ?? this.note,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  factory WithdrawalRequestModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;

    DateTime? parseDate(dynamic v) =>
        v != null ? DateTime.tryParse(v.toString()) : null;

    final Map<String, dynamic>? snapshot = json['bankSnapshot'] is Map
        ? Map<String, dynamic>.from(json['bankSnapshot'] as Map)
        : null;

    final rawStatus = _nonEmptyOrNull(json['status']);

    return WithdrawalRequestModel(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      requestId: json['requestId']?.toString() ?? '',
      withdrawalType: _nonEmptyOrNull(json['withdrawalType']),
      campaignTitle: _nonEmptyOrNull(json['campaignTitle']),
      amount: parsedAmount,
      apiAmountFormatted: _nonEmptyOrNull(json['amountFormatted']),
      status: parseWithdrawalStatus(rawStatus),
      apiStatusLabel: rawStatus,
      bankAccountId:
          (snapshot?['_id'] ?? json['bankAccountId'])?.toString() ?? '',
      bankName: (snapshot?['bankName'] ?? json['bankName'])?.toString() ?? '',
      maskedAccountNumber:
          (snapshot?['maskedAccountNumber'] ?? json['maskedAccountNumber'])
                  ?.toString() ??
              '',
      apiBankDisplayLabel: _nonEmptyOrNull(json['bankDisplayLabel']),
      accountHolderName:
          (snapshot?['accountHolderName'] ?? json['accountHolderName'])
                  ?.toString() ??
              '',
      ifscCode: (snapshot?['ifscCode'] ?? json['ifscCode'])?.toString() ?? '',
      accountType:
          parseBankAccountType(snapshot?['accountType'] ?? json['accountType']),
      requestedAt: parseDate(json['requestedAt'] ?? json['createdAt']) ??
          DateTime.now(),
      approvedAt: parseDate(json['approvedAt']),
      rejectedAt: parseDate(json['rejectedAt']),
      apiRequestedOnFormatted: _nonEmptyOrNull(json['requestedOnFormatted']),
      apiApprovedOnFormatted: _nonEmptyOrNull(json['approvedOnFormatted']),
      apiRejectedOnFormatted: _nonEmptyOrNull(json['rejectedOnFormatted']),
      note: _nonEmptyOrNull(json['note']),
      rejectionReason: _nonEmptyOrNull(json['rejectionReason']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      if (withdrawalType != null) 'withdrawalType': withdrawalType,
      if (campaignTitle != null) 'campaignTitle': campaignTitle,
      'amount': amount,
      'amountFormatted': formattedAmount,
      'status': status.label,
      'bankAccountId': bankAccountId,
      'bankName': bankName,
      'maskedAccountNumber': maskedAccountNumber,
      'bankDisplayLabel': bankDisplay,
      'accountHolderName': accountHolderName,
      'ifscCode': ifscCode,
      'accountType': accountType.label,
      'requestedAt': requestedAt.toIso8601String(),
      'requestedOnFormatted': requestedOnFormatted,
      if (approvedAt != null) 'approvedAt': approvedAt!.toIso8601String(),
      if (approvedOnFormatted != null)
        'approvedOnFormatted': approvedOnFormatted,
      if (rejectedAt != null) 'rejectedAt': rejectedAt!.toIso8601String(),
      if (rejectedOnFormatted != null)
        'rejectedOnFormatted': rejectedOnFormatted,
      if (note != null) 'note': note,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
    };
  }
}
