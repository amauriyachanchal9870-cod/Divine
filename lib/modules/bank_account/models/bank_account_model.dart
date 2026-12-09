enum BankVerificationStatus {
  verified,
  pending,
  rejected,
}

extension BankVerificationStatusExtension on BankVerificationStatus {
  String get label {
    switch (this) {
      case BankVerificationStatus.verified:
        return 'Verified';
      case BankVerificationStatus.pending:
        return 'Pending';
      case BankVerificationStatus.rejected:
        return 'Rejected';
    }
  }
}

BankVerificationStatus parseBankVerificationStatus(dynamic raw) {
  final normalized = (raw ?? '').toString().trim().toLowerCase();
  if (normalized == 'verified' || normalized == 'approved') {
    return BankVerificationStatus.verified;
  }
  if (normalized == 'rejected' || normalized == 'failed') {
    return BankVerificationStatus.rejected;
  }
  return BankVerificationStatus.pending;
}

enum BankAccountType {
  current,
  savings,
}

extension BankAccountTypeExtension on BankAccountType {
  String get label {
    switch (this) {
      case BankAccountType.current:
        return 'Current Account';
      case BankAccountType.savings:
        return 'Savings Account';
    }
  }
}

BankAccountType parseBankAccountType(dynamic raw) {
  final normalized = (raw ?? '').toString().trim().toLowerCase();
  if (normalized.contains('saving')) {
    return BankAccountType.savings;
  }
  return BankAccountType.current;
}

class BankAccountsResponse {
  final List<BankAccountModel> accounts;
  final BankAccountModel? defaultAccount;
  final String? infoNote;
  final int count;

  const BankAccountsResponse({
    required this.accounts,
    this.defaultAccount,
    this.infoNote,
    this.count = 0,
  });

  factory BankAccountsResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap =
        json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : null;

    final dynamic rawDefault = json['defaultAccount'] ?? dataMap?['defaultAccount'];
    final BankAccountModel? defaultAcc = rawDefault is Map
        ? BankAccountModel.fromJson(Map<String, dynamic>.from(rawDefault))
            .copyWith(isSelected: true)
        : null;

    final dynamic rawList =
        json['bankAccounts'] ?? dataMap?['bankAccounts'] ?? json['accounts'];
    final List<BankAccountModel> combined = <BankAccountModel>[];

    if (rawList is List) {
      for (final item in rawList.whereType<Map>()) {
        final parsed = BankAccountModel.fromJson(Map<String, dynamic>.from(item));
        if (parsed.id.isEmpty && parsed.bankName.isEmpty) continue;
        combined.add(parsed);
      }
    }

    if (defaultAcc != null &&
        (defaultAcc.id.isNotEmpty || defaultAcc.bankName.isNotEmpty)) {
      final existingIdx = combined.indexWhere((a) =>
          (defaultAcc.id.isNotEmpty && a.id == defaultAcc.id) ||
          (defaultAcc.accountId != null &&
              defaultAcc.accountId!.isNotEmpty &&
              a.accountId == defaultAcc.accountId));
      if (existingIdx != -1) {
        combined[existingIdx] = combined[existingIdx].copyWith(isSelected: true);
      } else {
        combined.insert(0, defaultAcc);
      }
    }

    final rawInfoNote = (json['infoNote'] ?? dataMap?['infoNote'])?.toString().trim();
    final rawCount = json['count'] ?? dataMap?['count'];
    final parsedCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '') ?? combined.length;

    return BankAccountsResponse(
      accounts: combined,
      defaultAccount: defaultAcc,
      infoNote: (rawInfoNote != null &&
              rawInfoNote.isNotEmpty &&
              rawInfoNote.toLowerCase() != 'null')
          ? rawInfoNote
          : null,
      count: parsedCount,
    );
  }
}

class BankAccountModel {
  final String id;
  final String? accountId;
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String? maskedAccountNumber;
  final String ifscCode;
  final String? branchName;
  final String? cancelledChequeDoc;
  final BankAccountType accountType;
  final BankVerificationStatus verificationStatus;
  final bool isSelected;

  const BankAccountModel({
    required this.id,
    this.accountId,
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    this.maskedAccountNumber,
    required this.ifscCode,
    this.branchName,
    this.cancelledChequeDoc,
    required this.accountType,
    required this.verificationStatus,
    this.isSelected = false,
  });

  bool get isVerified => verificationStatus == BankVerificationStatus.verified;

  bool get hasFullAccountNumber =>
      accountNumber.replaceAll(RegExp(r'\s+'), '').length >= 9;

  String get lastFourDigits {
    final cleaned = accountNumber.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length >= 4) {
      return cleaned.substring(cleaned.length - 4);
    }
    final maskedCleaned =
        (maskedAccountNumber ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (maskedCleaned.length >= 4) {
      return maskedCleaned.substring(maskedCleaned.length - 4);
    }
    return cleaned.isNotEmpty ? cleaned : '0000';
  }

  /// Displays like "XXXX XXXX 4821" for cards.
  String get cardMaskedNumber {
    if (maskedAccountNumber != null &&
        maskedAccountNumber!.trim().isNotEmpty) {
      return maskedAccountNumber!.trim();
    }
    return 'XXXX XXXX $lastFourDigits';
  }

  /// Displays like "XXXX 4821" for compact inline bank details.
  String get shortMaskedNumber => 'XXXX $lastFourDigits';

  /// Displays like "HDFC Bank (XXXX 4821)".
  String get bankNameWithMasked => '$bankName ($shortMaskedNumber)';

  BankAccountModel copyWith({
    String? id,
    String? accountId,
    String? bankName,
    String? accountHolderName,
    String? accountNumber,
    String? maskedAccountNumber,
    String? ifscCode,
    String? branchName,
    String? cancelledChequeDoc,
    BankAccountType? accountType,
    BankVerificationStatus? verificationStatus,
    bool? isSelected,
  }) {
    return BankAccountModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      maskedAccountNumber: maskedAccountNumber ?? this.maskedAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      branchName: branchName ?? this.branchName,
      cancelledChequeDoc: cancelledChequeDoc ?? this.cancelledChequeDoc,
      accountType: accountType ?? this.accountType,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  factory BankAccountModel.fromJson(Map<String, dynamic> json) {
    return BankAccountModel(
      id: (json['_id'] ?? json['id'] ?? json['accountId'])?.toString() ?? '',
      accountId: json['accountId']?.toString(),
      bankName: json['bankName']?.toString() ?? '',
      accountHolderName:
          (json['accountHolderName'] ?? json['holderName'])?.toString() ?? '',
      accountNumber: json['accountNumber']?.toString() ?? '',
      maskedAccountNumber: json['maskedAccountNumber']?.toString(),
      ifscCode:
          (json['ifscCode'] ?? json['ifsc'])?.toString().toUpperCase() ?? '',
      branchName: json['branchName']?.toString(),
      cancelledChequeDoc: json['cancelledChequeDoc']?.toString(),
      accountType: parseBankAccountType(json['accountType']),
      verificationStatus: (json['verificationStatus'] ?? json['status']) != null
          ? parseBankVerificationStatus(
              json['verificationStatus'] ?? json['status'],
            )
          : (json['isVerified'] == true
              ? BankVerificationStatus.verified
              : BankVerificationStatus.pending),
      isSelected: json['isDefault'] == true ||
          json['isSelected'] == true ||
          json['isPrimary'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (accountId != null) 'accountId': accountId,
      'bankName': bankName,
      'accountHolderName': accountHolderName,
      'accountNumber': accountNumber,
      'maskedAccountNumber': cardMaskedNumber,
      'ifscCode': ifscCode,
      if (branchName != null) 'branchName': branchName,
      if (cancelledChequeDoc != null) 'cancelledChequeDoc': cancelledChequeDoc,
      'accountType': accountType.label,
      'verificationStatus': verificationStatus.label,
      'isDefault': isSelected,
      'isSelected': isSelected,
    };
  }
}
