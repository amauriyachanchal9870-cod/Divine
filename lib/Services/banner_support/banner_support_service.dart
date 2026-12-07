import 'dart:convert';
import '../../Model/banner_support/banner_user_role.dart';
import '../../Model/banner_support/support_plan_model.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Repo/common_repo.dart';
import '../../Utilities/api_constant.dart';
import 'banner_mock_data_service.dart';

class SupportPurchaseException implements Exception {
  final String message;
  const SupportPurchaseException(this.message);

  @override
  String toString() => message;
}

typedef BannerSupportGetFetcher = Future<dynamic> Function(String url);
typedef BannerSupportPostFetcher = Future<dynamic> Function(
  String url,
  Map<String, dynamic> body,
);

/// Abstract service contract so API and mock implementations share a clean
/// boundary without coupling UI or controllers to network/mock details.
abstract class BannerSupportService {
  Future<RolePromoBannerModel> fetchPromoBanner(BannerUserRole role);
  Future<BannerSupportPlansResponse> fetchSupportPlansResponse();
  Future<SupportSummaryResponse> fetchSupportSummaryResponse(String planId);
  Future<List<SupportPlanModel>> fetchSupportPlans();
  Future<double> fetchWalletBalance();
  Future<MyBannerSupportsResponse> fetchMySupportsResponse({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    String status = 'all',
  });
  Future<List<UserSupportModel>> fetchPurchasedSupports({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  });
  Future<UserSupportModel> purchaseSupport({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    required SupportPlanModel plan,
    required SupportPaymentMethod paymentMethod,
    String? transactionId,
    bool simulateGatewayFailure = false,
  });
  Future<bool> consumeSupportRequest(String supportId);
}

/// Live API service for Banner Support plans (GET /api/banner-support/plans)
/// and My Banner Supports (GET /api/banner-support/my-supports?status=...).
class ApiBannerSupportService implements BannerSupportService {
  final BannerMockDataService _mockData;
  final BannerSupportGetFetcher _getFetcher;
  final BannerSupportPostFetcher _postFetcher;
  double? _latestApiWalletBalance;

  ApiBannerSupportService({
    BannerMockDataService? mockData,
    BannerSupportGetFetcher? getFetcher,
    BannerSupportPostFetcher? postFetcher,
  })  : _mockData = mockData ?? BannerMockDataService.instance,
        _getFetcher = getFetcher ??
            ((url) => Repositories().getApi(url: url, showResponse: true)),
        _postFetcher = postFetcher ??
            ((url, body) => Repositories().postApi(
                  url: url,
                  mapData: body,
                  showResponse: true,
                ));

  @override
  Future<RolePromoBannerModel> fetchPromoBanner(BannerUserRole role) async {
    // Top promotional banner remains static per design requirement.
    return _mockData.getRolePromoBanner(role);
  }

  @override
  Future<BannerSupportPlansResponse> fetchSupportPlansResponse() async {
    final raw = await _getFetcher(ApiUrls.bannerSupportPlansUrl);
    if (raw == null) {
      throw const SupportPurchaseException(
        'No response from server while loading support options.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final parsed = BannerSupportPlansResponse.fromJson(decoded);
    if (!parsed.status) {
      throw SupportPurchaseException(
        parsed.message ?? 'Failed to load banner support options.',
      );
    }

    if (parsed.walletBalance != null) {
      _latestApiWalletBalance = parsed.walletBalance;
    }

    return parsed;
  }

  @override
  Future<SupportSummaryResponse> fetchSupportSummaryResponse(
    String planId,
  ) async {
    final raw = await _getFetcher(ApiUrls.bannerSupportSummaryUrl(planId));
    if (raw == null) {
      throw const SupportPurchaseException(
        'No response from server while loading support summary.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final parsed = SupportSummaryResponse.fromJson(decoded);
    if (!parsed.status || parsed.data == null) {
      throw SupportPurchaseException(
        parsed.message?.trim().isNotEmpty == true
            ? parsed.message!.trim()
            : 'Failed to load support summary.',
      );
    }

    if (parsed.data!.availableBalance != null) {
      _latestApiWalletBalance = parsed.data!.availableBalance;
    }

    return parsed;
  }

  @override
  Future<List<SupportPlanModel>> fetchSupportPlans() async {
    final response = await fetchSupportPlansResponse();
    return response.plans;
  }

  @override
  Future<double> fetchWalletBalance() async {
    if (_latestApiWalletBalance != null) {
      return _latestApiWalletBalance!;
    }
    try {
      final response = await fetchSupportPlansResponse();
      if (response.walletBalance != null) {
        return response.walletBalance!;
      }
    } catch (_) {}
    return _mockData.mockWalletBalance;
  }

  @override
  Future<MyBannerSupportsResponse> fetchMySupportsResponse({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    String status = 'all',
  }) async {
    final raw = await _getFetcher(ApiUrls.myBannerSupportsUrl(status));
    if (raw == null) {
      throw const SupportPurchaseException(
        'No response from server while loading your banner supports.',
      );
    }

    final Map<String, dynamic> decoded = raw is String
        ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
        : Map<String, dynamic>.from(raw as Map);

    final parsed = MyBannerSupportsResponse.fromJson(decoded);
    if (!parsed.status) {
      throw SupportPurchaseException(
        parsed.message ?? 'Failed to load your banner supports.',
      );
    }

    return parsed;
  }

  @override
  Future<List<UserSupportModel>> fetchPurchasedSupports({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  }) async {
    final response = await fetchMySupportsResponse(
      userId: userId,
      role: role,
      displayName: displayName,
      status: 'all',
    );
    return response.supports;
  }

  @override
  Future<UserSupportModel> purchaseSupport({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    required SupportPlanModel plan,
    required SupportPaymentMethod paymentMethod,
    String? transactionId,
    bool simulateGatewayFailure = false,
  }) async {
    if (simulateGatewayFailure) {
      throw const SupportPurchaseException(
        'Payment Gateway declined or cancelled the transaction. No charge was made.',
      );
    }

    final resolvedPlanId =
        (plan.planId != null && plan.planId!.trim().isNotEmpty)
            ? plan.planId!.trim()
            : plan.id;

    final Map<String, dynamic> body = {
      'planId': resolvedPlanId,
      'paymentMethod': paymentMethod == SupportPaymentMethod.wallet
          ? 'Wallet'
          : 'Online',
      if (transactionId != null && transactionId.trim().isNotEmpty)
        'transactionId': transactionId.trim(),
    };

    final raw = await _postFetcher(ApiUrls.purchaseBannerSupportUrl, body);
    if (raw == null) {
      throw const SupportPurchaseException(
        'No response from server while completing your support purchase.',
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
      throw SupportPurchaseException(
        decoded['message']?.toString().trim().isNotEmpty == true
            ? decoded['message'].toString().trim()
            : 'Unable to complete support purchase. Please try again.',
      );
    }

    final Map<String, dynamic> dataMap = decoded['data'] is Map
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;

    final parsedSupport = UserSupportModel.fromJson(
      dataMap,
      purchaseMessage: decoded['message']?.toString().trim(),
    );

    if (paymentMethod == SupportPaymentMethod.wallet) {
      if (parsedSupport.remainingWalletBalance != null) {
        _latestApiWalletBalance = parsedSupport.remainingWalletBalance;
      } else if (_latestApiWalletBalance != null) {
        _latestApiWalletBalance =
            (_latestApiWalletBalance! - plan.amount).clamp(0.0, double.infinity);
      }
    }

    return parsedSupport;
  }

  @override
  Future<bool> consumeSupportRequest(String supportId) async {
    return _mockData.consumeRequestForSupport(supportId);
  }
}

class MockBannerSupportService implements BannerSupportService {
  final BannerMockDataService _mockData;

  MockBannerSupportService({BannerMockDataService? mockData})
      : _mockData = mockData ?? BannerMockDataService.instance;

  @override
  Future<RolePromoBannerModel> fetchPromoBanner(BannerUserRole role) async {
    return _mockData.getRolePromoBanner(role);
  }

  @override
  Future<BannerSupportPlansResponse> fetchSupportPlansResponse() async {
    return BannerSupportPlansResponse(
      status: true,
      walletBalance: _mockData.mockWalletBalance,
      plans: _mockData.supportPlans,
    );
  }

  @override
  Future<SupportSummaryResponse> fetchSupportSummaryResponse(
    String planId,
  ) async {
    final plan = _mockData.supportPlans.firstWhere(
      (p) => p.id == planId || p.planId == planId,
      orElse: () => _mockData.supportPlans.first,
    );
    final balance = _mockData.mockWalletBalance;
    final hasSufficient = balance >= plan.amount;
    final shortfall = hasSufficient ? 0.0 : (plan.amount - balance);

    return SupportSummaryResponse(
      status: true,
      data: SupportSummaryModel(
        planId: plan.id,
        planCode: plan.planId ?? plan.id,
        planName: plan.name,
        iconType: plan.iconType,
        durationDays: plan.durationDays,
        durationLabel: plan.effectiveDurationLabel,
        bannerRequestLimit: plan.bannerRequestsLimit,
        amount: plan.amount,
        amountFormatted: plan.effectiveAmountFormatted,
        paymentMethod: 'Wallet',
        availableBalance: balance,
        hasSufficientBalance: hasSufficient,
        shortfall: shortfall,
      ),
    );
  }

  @override
  Future<List<SupportPlanModel>> fetchSupportPlans() async {
    return _mockData.supportPlans;
  }

  @override
  Future<double> fetchWalletBalance() async {
    return _mockData.mockWalletBalance;
  }

  @override
  Future<MyBannerSupportsResponse> fetchMySupportsResponse({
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
    final all = _mockData.purchasedSupports;
    final active = all.where((s) => s.status == SupportStatus.active).toList();
    final upcoming =
        all.where((s) => s.status == SupportStatus.upcoming).toList();
    final expired =
        all.where((s) => s.status == SupportStatus.expired).toList();

    final List<UserSupportModel> filtered;
    switch (status.toLowerCase()) {
      case 'active':
        filtered = active;
        break;
      case 'upcoming':
        filtered = upcoming;
        break;
      case 'expired':
        filtered = expired;
        break;
      default:
        filtered = all;
        break;
    }

    return MyBannerSupportsResponse(
      status: true,
      counts: SupportTabCounts(
        all: all.length,
        active: active.length,
        upcoming: upcoming.length,
        expired: expired.length,
      ),
      count: filtered.length,
      supports: filtered,
    );
  }

  @override
  Future<List<UserSupportModel>> fetchPurchasedSupports({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  }) async {
    _mockData.ensureInitialized(
      userId: userId,
      role: role,
      displayName: displayName,
    );
    return _mockData.purchasedSupports;
  }

  @override
  Future<UserSupportModel> purchaseSupport({
    required String userId,
    required BannerUserRole role,
    required String displayName,
    required SupportPlanModel plan,
    required SupportPaymentMethod paymentMethod,
    String? transactionId,
    bool simulateGatewayFailure = false,
  }) async {
    _mockData.ensureInitialized(
      userId: userId,
      role: role,
      displayName: displayName,
    );

    // Simulated short processing latency
    await Future.delayed(const Duration(milliseconds: 500));

    if (paymentMethod == SupportPaymentMethod.wallet) {
      if (_mockData.mockWalletBalance < plan.amount) {
        throw const SupportPurchaseException(
          'Insufficient mock wallet balance for this support plan. Please choose Payment Gateway.',
        );
      }
      _mockData.deductMockWallet(plan.amount);
    } else if (simulateGatewayFailure) {
      throw const SupportPurchaseException(
        'Mock Payment Gateway declined or cancelled the transaction. No charge was made.',
      );
    }

    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, now.day);
    final endDate = startDate.add(Duration(days: plan.durationDays));
    final txnSeed = (now.millisecondsSinceEpoch % 100000000)
        .toString()
        .padLeft(8, '0');

    final newSupport = UserSupportModel(
      id: _mockData.nextId('sup_mock'),
      userId: userId,
      planId: plan.planId ?? plan.id,
      planName: plan.name,
      tier: plan.tier,
      amount: plan.amount,
      durationDays: plan.durationDays,
      totalRequests: plan.bannerRequestsLimit,
      usedRequests: 0,
      startDate: startDate,
      endDate: endDate,
      paymentMethod: paymentMethod,
      transactionId: (transactionId != null && transactionId.trim().isNotEmpty)
          ? transactionId.trim()
          : 'MOCK-TXN-$txnSeed',
      purchasedAt: now,
      isMockRecord: true,
    );

    _mockData.addPurchasedSupport(newSupport);
    return newSupport;
  }

  @override
  Future<bool> consumeSupportRequest(String supportId) async {
    return _mockData.consumeRequestForSupport(supportId);
  }
}
