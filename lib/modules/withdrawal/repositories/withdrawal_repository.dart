import 'dart:convert';
import '../../../Repo/common_repo.dart';
import '../../../Utilities/api_constant.dart';
import '../../bank_account/models/bank_account_model.dart';
import '../models/withdrawal_details_model.dart';
import '../models/withdrawal_request_model.dart';

class WithdrawalException implements Exception {
  final String message;
  const WithdrawalException(this.message);

  @override
  String toString() => message;
}

typedef WithdrawalGetFetcher = Future<dynamic> Function(String url);
typedef WithdrawalPostFetcher = Future<dynamic> Function(
  String url,
  Map<String, dynamic> body,
);

/// Repository contract for NGO/Foundation withdrawal operations.
abstract class WithdrawalRepository {
  Future<double> getAvailableBalance();
  Future<CampaignWithdrawalPreviewModel?> getCampaignWithdrawalPreview(
    String campaignId,
  );
  Future<WithdrawalSubmissionResult> submitWithdrawalRequest({
    required double amount,
    required BankAccountModel bankAccount,
    String? campaignId,
    String? note,
  });
  Future<WithdrawalRequestsResponse> getWithdrawalRequestsResponse({
    String status = 'all',
  });
  Future<List<WithdrawalRequestModel>> getWithdrawalRequests();
  Future<WithdrawalDetailsModel> getWithdrawalDetails(String requestId);
}

/// Live API repository backed by:
/// - GET  /api/withdrawals/campaign/:campaignId
/// - POST /api/withdrawals/requests
/// - GET  /api/withdrawals/requests?status=all|pending|approved|rejected
/// - GET  /api/withdrawals/requests/:id
class ApiWithdrawalRepository implements WithdrawalRepository {
  final WithdrawalGetFetcher _getFetcher;
  final WithdrawalPostFetcher _postFetcher;
  final MockWithdrawalRepository _fallbackRepo;

  ApiWithdrawalRepository({
    WithdrawalGetFetcher? getFetcher,
    WithdrawalPostFetcher? postFetcher,
    MockWithdrawalRepository? fallbackRepo,
  })  : _getFetcher = getFetcher ??
            ((url) => Repositories().getApi(url: url, showResponse: true)),
        _postFetcher = postFetcher ??
            ((url, body) => Repositories().postApi(
                  url: url,
                  mapData: body,
                  showResponse: true,
                )),
        _fallbackRepo = fallbackRepo ?? MockWithdrawalRepository();

  Map<String, dynamic> _decodeJson(dynamic raw, String fallbackError) {
    if (raw == null) {
      throw WithdrawalException(fallbackError);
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
      throw WithdrawalException(
        (msg != null && msg.isNotEmpty) ? msg : fallbackError,
      );
    }

    return decoded;
  }

  @override
  Future<CampaignWithdrawalPreviewModel?> getCampaignWithdrawalPreview(
    String campaignId,
  ) async {
    final trimmedId = campaignId.trim();
    if (trimmedId.isEmpty) return null;

    final raw = await _getFetcher(
      ApiUrls.campaignWithdrawalPreviewUrl(trimmedId),
    );
    final decoded = _decodeJson(
      raw,
      'Failed to load campaign withdrawal preview.',
    );
    return CampaignWithdrawalPreviewModel.fromJson(decoded);
  }

  @override
  Future<WithdrawalSubmissionResult> submitWithdrawalRequest({
    required double amount,
    required BankAccountModel bankAccount,
    String? campaignId,
    String? note,
  }) async {
    final Map<String, dynamic> body = {
      if (campaignId != null && campaignId.trim().isNotEmpty)
        'campaignId': campaignId.trim(),
      if (bankAccount.id.trim().isNotEmpty)
        'bankAccountId': bankAccount.id.trim(),
      'amount': amount % 1 == 0 ? amount.toInt() : amount,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    };

    final raw = await _postFetcher(ApiUrls.submitWithdrawalRequestUrl, body);
    final decoded = _decodeJson(
      raw,
      'Failed to submit withdrawal request.',
    );

    final Map<String, dynamic> dataMap = decoded['data'] is Map
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;

    final parsed = WithdrawalRequestModel.fromJson(dataMap);
    final enriched = parsed.copyWith(
      bankAccountId: parsed.bankAccountId.isNotEmpty
          ? parsed.bankAccountId
          : bankAccount.id,
      bankName:
          parsed.bankName.isNotEmpty ? parsed.bankName : bankAccount.bankName,
      maskedAccountNumber: parsed.maskedAccountNumber.isNotEmpty
          ? parsed.maskedAccountNumber
          : bankAccount.shortMaskedNumber,
      apiBankDisplayLabel: parsed.apiBankDisplayLabel ??
          bankAccount.bankNameWithMasked,
      accountHolderName: parsed.accountHolderName.isNotEmpty
          ? parsed.accountHolderName
          : bankAccount.accountHolderName,
      ifscCode:
          parsed.ifscCode.isNotEmpty ? parsed.ifscCode : bankAccount.ifscCode,
      accountType: bankAccount.accountType,
    );

    return WithdrawalSubmissionResult(
      request: enriched,
      message: decoded['message']?.toString().trim(),
    );
  }

  @override
  Future<WithdrawalRequestsResponse> getWithdrawalRequestsResponse({
    String status = 'all',
  }) async {
    final raw = await _getFetcher(ApiUrls.withdrawalRequestsUrl(status));
    final decoded = _decodeJson(
      raw,
      'Failed to load withdrawal requests.',
    );
    return WithdrawalRequestsResponse.fromJson(decoded);
  }

  @override
  Future<List<WithdrawalRequestModel>> getWithdrawalRequests() async {
    final res = await getWithdrawalRequestsResponse(status: 'all');
    return res.requests;
  }

  @override
  Future<WithdrawalDetailsModel> getWithdrawalDetails(String requestId) async {
    final raw = await _getFetcher(ApiUrls.withdrawalRequestDetailsUrl(requestId));
    final decoded = _decodeJson(
      raw,
      'Failed to load withdrawal request details.',
    );
    return WithdrawalDetailsModel.fromJson(decoded);
  }

  @override
  Future<double> getAvailableBalance() {
    return _fallbackRepo.getAvailableBalance();
  }
}

class MockWithdrawalRepository implements WithdrawalRepository {
  double _availableBalance = 49495.0;
  int _sequence = 1025;

  final List<WithdrawalRequestModel> _requests = [
    WithdrawalRequestModel(
      id: 'req_1024',
      requestId: 'WD-1024',
      amount: 49495,
      status: WithdrawalStatus.pending,
      bankAccountId: 'bank_1',
      bankName: 'HDFC Bank',
      maskedAccountNumber: 'XXXX 4821',
      accountHolderName: 'Divine Care Foundation',
      ifscCode: 'HDFC0001234',
      accountType: BankAccountType.current,
      requestedAt: DateTime(2026, 10, 29, 12, 30),
      note: 'Please process the withdrawal at the earliest.',
    ),
    WithdrawalRequestModel(
      id: 'req_1023',
      requestId: 'WD-1023',
      amount: 18500,
      status: WithdrawalStatus.approved,
      bankAccountId: 'bank_1',
      bankName: 'HDFC Bank',
      maskedAccountNumber: 'XXXX 4821',
      accountHolderName: 'Divine Care Foundation',
      ifscCode: 'HDFC0001234',
      accountType: BankAccountType.current,
      requestedAt: DateTime(2026, 10, 20, 11, 20),
      approvedAt: DateTime(2026, 10, 21, 10, 45),
    ),
    WithdrawalRequestModel(
      id: 'req_1022',
      requestId: 'WD-1022',
      amount: 10000,
      status: WithdrawalStatus.rejected,
      bankAccountId: 'bank_1',
      bankName: 'HDFC Bank',
      maskedAccountNumber: 'XXXX 4821',
      accountHolderName: 'Divine Care Foundation',
      ifscCode: 'HDFC0001234',
      accountType: BankAccountType.current,
      requestedAt: DateTime(2026, 10, 15, 14, 15),
      rejectedAt: DateTime(2026, 10, 16, 11, 30),
      rejectionReason:
          'Bank account details mismatch. Please update your bank details and submit a new request.',
    ),
    WithdrawalRequestModel(
      id: 'req_1021',
      requestId: 'WD-1021',
      amount: 25000,
      status: WithdrawalStatus.pending,
      bankAccountId: 'bank_1',
      bankName: 'HDFC Bank',
      maskedAccountNumber: 'XXXX 4821',
      accountHolderName: 'Divine Care Foundation',
      ifscCode: 'HDFC0001234',
      accountType: BankAccountType.current,
      requestedAt: DateTime(2026, 10, 10, 9, 40),
      note: 'Monthly operational disbursement request.',
    ),
  ];

  @override
  Future<double> getAvailableBalance() async {
    return _availableBalance;
  }

  @override
  Future<CampaignWithdrawalPreviewModel?> getCampaignWithdrawalPreview(
    String campaignId,
  ) async {
    return CampaignWithdrawalPreviewModel(
      withdrawalType: 'Campaign',
      campaignId: campaignId,
      campaignTitle: 'Campaign Admin verify',
      isVerified: true,
      isWithdrawalEligible: true,
      eligibilityReason: 'Eligible for withdrawal',
      collectedAmount: 52100,
      collectedFormatted: '₹52,100',
      platformFeePercent: 5,
      platformFeeAmount: 2605,
      platformFeeFormatted: '₹2,605',
      netPayableAmount: 49495,
      netPayableFormatted: '₹49,495',
      alreadyRequestedAmount: 0,
      remainingWithdrawable: _availableBalance,
    );
  }

  @override
  Future<WithdrawalRequestsResponse> getWithdrawalRequestsResponse({
    String status = 'all',
  }) async {
    final all = List<WithdrawalRequestModel>.unmodifiable(_requests);
    final pendingCount =
        all.where((r) => r.status == WithdrawalStatus.pending).length;
    final approvedCount =
        all.where((r) => r.status == WithdrawalStatus.approved).length;
    final rejectedCount =
        all.where((r) => r.status == WithdrawalStatus.rejected).length;

    final normalized = status.trim().toLowerCase();
    final List<WithdrawalRequestModel> filtered;
    if (normalized == 'pending') {
      filtered = all.where((r) => r.status == WithdrawalStatus.pending).toList();
    } else if (normalized == 'approved' || normalized == 'completed') {
      filtered = all.where((r) => r.status == WithdrawalStatus.approved).toList();
    } else if (normalized == 'rejected') {
      filtered = all.where((r) => r.status == WithdrawalStatus.rejected).toList();
    } else {
      filtered = all;
    }

    return WithdrawalRequestsResponse(
      status: true,
      counts: WithdrawalRequestCounts(
        all: all.length,
        pending: pendingCount,
        approved: approvedCount,
        rejected: rejectedCount,
      ),
      count: filtered.length,
      requests: filtered,
    );
  }

  @override
  Future<List<WithdrawalRequestModel>> getWithdrawalRequests() async {
    return List<WithdrawalRequestModel>.unmodifiable(_requests);
  }

  @override
  Future<WithdrawalDetailsModel> getWithdrawalDetails(String requestId) async {
    final match = _requests.firstWhere(
      (r) => r.id == requestId || r.requestId == requestId,
      orElse: () => _requests.first,
    );
    return WithdrawalDetailsModel(request: match);
  }

  @override
  Future<WithdrawalSubmissionResult> submitWithdrawalRequest({
    required double amount,
    required BankAccountModel bankAccount,
    String? campaignId,
    String? note,
  }) async {
    final number = _sequence++;
    final newReq = WithdrawalRequestModel(
      id: 'req_$number',
      requestId: 'WD-$number',
      withdrawalType:
          (campaignId != null && campaignId.trim().isNotEmpty)
              ? 'Campaign'
              : 'NGO Fund',
      amount: amount,
      status: WithdrawalStatus.pending,
      bankAccountId: bankAccount.id,
      bankName: bankAccount.bankName,
      maskedAccountNumber: bankAccount.shortMaskedNumber,
      accountHolderName: bankAccount.accountHolderName,
      ifscCode: bankAccount.ifscCode,
      accountType: bankAccount.accountType,
      requestedAt: DateTime.now(),
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : null,
    );

    _requests.insert(0, newReq);
    _availableBalance =
        (_availableBalance - amount).clamp(0, double.infinity).toDouble();
    return WithdrawalSubmissionResult(
      request: newReq,
      message:
          'Your request has been sent to Admin for review. You will be notified once it is approved.',
    );
  }
}
