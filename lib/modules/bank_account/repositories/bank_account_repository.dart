import 'dart:convert';
import '../../../Repo/common_repo.dart';
import '../../../Utilities/api_constant.dart';
import '../models/bank_account_model.dart';

class BankAccountException implements Exception {
  final String message;
  const BankAccountException(this.message);

  @override
  String toString() => message;
}

typedef BankAccountGetFetcher = Future<dynamic> Function(String url);
typedef BankAccountPostFetcher = Future<dynamic> Function(
  String url,
  Map<String, dynamic> body,
);
typedef BankAccountPutFetcher = Future<dynamic> Function(
  String url,
  Map<String, dynamic> body,
);
typedef BankAccountDeleteFetcher = Future<dynamic> Function(String url);

/// Repository contract for bank account operations.
abstract class BankAccountRepository {
  Future<BankAccountsResponse> getBankAccountsResponse();
  Future<List<BankAccountModel>> getBankAccounts();
  Future<BankAccountActionResult> addBankAccount(BankAccountModel account);
  Future<BankAccountActionResult> updateBankAccount(BankAccountModel account);
  Future<String?> deleteBankAccount(String accountId);
  Future<BankAccountActionResult> selectBankAccount(String accountId);
}

class BankAccountActionResult {
  final BankAccountModel? account;
  final String? message;

  const BankAccountActionResult({
    this.account,
    this.message,
  });
}

/// Live API repository backed by:
/// - GET    /api/withdrawals/bank-accounts
/// - POST   /api/withdrawals/bank-accounts
/// - PUT    /api/withdrawals/bank-accounts/:id
/// - PUT    /api/withdrawals/bank-accounts/:id/set-default
/// - DELETE /api/withdrawals/bank-accounts/:id
class ApiBankAccountRepository implements BankAccountRepository {
  final BankAccountGetFetcher _getFetcher;
  final BankAccountPostFetcher _postFetcher;
  final BankAccountPutFetcher _putFetcher;
  final BankAccountDeleteFetcher _deleteFetcher;

  ApiBankAccountRepository({
    BankAccountGetFetcher? getFetcher,
    BankAccountPostFetcher? postFetcher,
    BankAccountPutFetcher? putFetcher,
    BankAccountDeleteFetcher? deleteFetcher,
  })  : _getFetcher = getFetcher ??
            ((url) => Repositories().getApi(url: url, showResponse: true)),
        _postFetcher = postFetcher ??
            ((url, body) => Repositories().postApi(
                  url: url,
                  mapData: body,
                  showResponse: true,
                )),
        _putFetcher = putFetcher ??
            ((url, body) => Repositories().putApi(
                  url: url,
                  mapData: body,
                  showResponse: true,
                )),
        _deleteFetcher = deleteFetcher ??
            ((url) => Repositories().deleteApi(url: url, showResponse: true));

  Map<String, dynamic> _decodeJson(dynamic raw, String fallbackError) {
    if (raw == null) {
      throw BankAccountException(fallbackError);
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
      final msg = decoded['message']?.toString().trim();
      throw BankAccountException(
        (msg != null && msg.isNotEmpty) ? msg : fallbackError,
      );
    }

    return decoded;
  }

  @override
  Future<BankAccountsResponse> getBankAccountsResponse() async {
    final raw = await _getFetcher(ApiUrls.bankAccountsUrl);
    final decoded = _decodeJson(
      raw,
      'Failed to load bank accounts.',
    );
    return BankAccountsResponse.fromJson(decoded);
  }

  @override
  Future<List<BankAccountModel>> getBankAccounts() async {
    final response = await getBankAccountsResponse();
    return response.accounts;
  }

  @override
  Future<BankAccountActionResult> addBankAccount(
    BankAccountModel account,
  ) async {
    final Map<String, dynamic> body = {
      'bankName': account.bankName,
      'accountHolderName': account.accountHolderName,
      'accountNumber': account.accountNumber,
      'ifscCode': account.ifscCode,
      'accountType': account.accountType.label,
      'setAsDefault': account.isSelected,
      if (account.branchName != null && account.branchName!.trim().isNotEmpty)
        'branchName': account.branchName!.trim(),
      if (account.cancelledChequeDoc != null &&
          account.cancelledChequeDoc!.trim().isNotEmpty)
        'cancelledChequeDoc': account.cancelledChequeDoc!.trim(),
    };

    final raw = await _postFetcher(ApiUrls.bankAccountsUrl, body);
    final decoded = _decodeJson(raw, 'Failed to add bank account.');

    final dynamic rawData = decoded['data'];
    BankAccountModel? created;
    if (rawData is Map) {
      created = BankAccountModel.fromJson(Map<String, dynamic>.from(rawData));
      created = created.copyWith(
        accountHolderName: created.accountHolderName.isNotEmpty
            ? created.accountHolderName
            : account.accountHolderName,
        accountNumber: created.accountNumber.isNotEmpty
            ? created.accountNumber
            : account.accountNumber,
      );
    }

    return BankAccountActionResult(
      account: created,
      message: decoded['message']?.toString().trim(),
    );
  }

  @override
  Future<BankAccountActionResult> updateBankAccount(
    BankAccountModel account,
  ) async {
    final Map<String, dynamic> body = {
      'bankName': account.bankName,
      'accountHolderName': account.accountHolderName,
      if (account.hasFullAccountNumber)
        'accountNumber': account.accountNumber.trim(),
      'ifscCode': account.ifscCode,
      'accountType': account.accountType.label,
      if (account.branchName != null && account.branchName!.trim().isNotEmpty)
        'branchName': account.branchName!.trim(),
      if (account.cancelledChequeDoc != null &&
          account.cancelledChequeDoc!.trim().isNotEmpty)
        'cancelledChequeDoc': account.cancelledChequeDoc!.trim(),
    };

    final raw = await _putFetcher(ApiUrls.bankAccountByIdUrl(account.id), body);
    final decoded = _decodeJson(raw, 'Failed to update bank account.');

    final dynamic rawData = decoded['data'];
    final updated = rawData is Map
        ? BankAccountModel.fromJson(Map<String, dynamic>.from(rawData))
        : account;

    return BankAccountActionResult(
      account: updated,
      message: decoded['message']?.toString().trim(),
    );
  }

  @override
  Future<String?> deleteBankAccount(String accountId) async {
    final raw = await _deleteFetcher(ApiUrls.bankAccountByIdUrl(accountId));
    final decoded = _decodeJson(raw, 'Failed to delete bank account.');
    return decoded['message']?.toString().trim();
  }

  @override
  Future<BankAccountActionResult> selectBankAccount(String accountId) async {
    final raw = await _putFetcher(
      ApiUrls.setDefaultBankAccountUrl(accountId),
      const <String, dynamic>{},
    );
    final decoded = _decodeJson(
      raw,
      'Failed to set active bank account.',
    );

    final dynamic rawData = decoded['data'];
    final updated = rawData is Map
        ? BankAccountModel.fromJson(Map<String, dynamic>.from(rawData))
        : null;

    return BankAccountActionResult(
      account: updated,
      message: decoded['message']?.toString().trim(),
    );
  }
}

class MockBankAccountRepository implements BankAccountRepository {
  final List<BankAccountModel> _accounts = [
    const BankAccountModel(
      id: 'bank_1',
      bankName: 'HDFC Bank',
      accountHolderName: 'Divine Care Foundation',
      accountNumber: '50200012344821',
      maskedAccountNumber: 'XXXX XXXX 4821',
      ifscCode: 'HDFC0001234',
      accountType: BankAccountType.current,
      verificationStatus: BankVerificationStatus.verified,
      isSelected: true,
    ),
  ];

  static const String defaultInfoNote =
      'Only verified bank accounts can be used for withdrawal requests. You can add multiple bank accounts, but only one can be used at a time.';

  int _idSequence = 2;

  @override
  Future<BankAccountsResponse> getBankAccountsResponse() async {
    final accounts = List<BankAccountModel>.unmodifiable(_accounts);
    BankAccountModel? defaultAcc;
    for (final acc in accounts) {
      if (acc.isSelected) {
        defaultAcc = acc;
        break;
      }
    }
    return BankAccountsResponse(
      accounts: accounts,
      defaultAccount: defaultAcc,
      infoNote: defaultInfoNote,
      count: accounts.length,
    );
  }

  @override
  Future<List<BankAccountModel>> getBankAccounts() async {
    return List<BankAccountModel>.unmodifiable(_accounts);
  }

  @override
  Future<BankAccountActionResult> addBankAccount(
    BankAccountModel account,
  ) async {
    final generatedId =
        account.id.trim().isNotEmpty ? account.id : 'bank_${_idSequence++}';
    final created = account.copyWith(
      id: generatedId,
      maskedAccountNumber: 'XXXX XXXX ${account.lastFourDigits}',
      isSelected: false,
    );
    _accounts.add(created);
    return BankAccountActionResult(
      account: created,
      message: 'Bank account added and sent for Admin verification.',
    );
  }

  @override
  Future<BankAccountActionResult> updateBankAccount(
    BankAccountModel account,
  ) async {
    final index = _accounts.indexWhere((a) => a.id == account.id);
    if (index == -1) {
      throw const BankAccountException('Bank account not found.');
    }
    final existing = _accounts[index];
    final effectiveNumber = account.hasFullAccountNumber
        ? account.accountNumber
        : existing.accountNumber;
    final updated = account.copyWith(
      accountNumber: effectiveNumber,
      maskedAccountNumber:
          'XXXX XXXX ${effectiveNumber.length >= 4 ? effectiveNumber.substring(effectiveNumber.length - 4) : existing.lastFourDigits}',
    );
    _accounts[index] = updated;
    return BankAccountActionResult(
      account: updated,
      message: 'Bank account updated successfully.',
    );
  }

  @override
  Future<String?> deleteBankAccount(String accountId) async {
    final removedWasSelected =
        _accounts.any((a) => a.id == accountId && a.isSelected);
    _accounts.removeWhere((a) => a.id == accountId);

    if (removedWasSelected) {
      final firstVerifiedIndex = _accounts.indexWhere((a) => a.isVerified);
      if (firstVerifiedIndex != -1) {
        _accounts[firstVerifiedIndex] =
            _accounts[firstVerifiedIndex].copyWith(isSelected: true);
      }
    }
    return 'Bank account removed.';
  }

  @override
  Future<BankAccountActionResult> selectBankAccount(String accountId) async {
    BankAccountModel? selected;
    for (int i = 0; i < _accounts.length; i++) {
      final current = _accounts[i];
      if (current.id == accountId) {
        if (!current.isVerified) {
          throw const BankAccountException(
            'Only verified bank accounts can be selected.',
          );
        }
        final updated = current.copyWith(isSelected: true);
        _accounts[i] = updated;
        selected = updated;
      } else if (current.isSelected) {
        _accounts[i] = current.copyWith(isSelected: false);
      }
    }
    return BankAccountActionResult(
      account: selected,
      message: 'Default bank account updated.',
    );
  }
}
