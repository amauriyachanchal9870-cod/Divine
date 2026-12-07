import 'package:get/get.dart';
import '../Model/banner_support/banner_user_role.dart';
import '../Model/banner_support/support_plan_model.dart';
import '../Model/banner_support/user_support_model.dart';
import '../Services/banner_support/banner_support_service.dart';
import '../Services/banner_support/banner_user_session_helper.dart';
import '../Utilities/helper.dart';
import 'banner_request_controller.dart';
import 'profile_controller.dart';
import 'wallet_controller.dart';

enum SupportFilterTab {
  all,
  active,
  upcoming,
  expired,
}

extension SupportFilterTabExtension on SupportFilterTab {
  String get apiStatus {
    switch (this) {
      case SupportFilterTab.all:
        return 'all';
      case SupportFilterTab.active:
        return 'active';
      case SupportFilterTab.upcoming:
        return 'upcoming';
      case SupportFilterTab.expired:
        return 'expired';
    }
  }
}

class BannerSupportController extends GetxController {
  final BannerSupportService _supportService;

  BannerSupportController({BannerSupportService? supportService})
      : _supportService = supportService ?? ApiBannerSupportService();

  final RxBool isLoadingPlans = false.obs;
  final RxBool isLoadingSummary = false.obs;
  final RxBool isLoadingSupports = false.obs;
  final RxBool isProcessingPayment = false.obs;

  final Rx<BannerUserRole> currentUserRole = BannerUserRole.individual.obs;
  final RxString currentUserId = ''.obs;
  final RxString currentDisplayName = ''.obs;

  final Rxn<RolePromoBannerModel> promoBanner = Rxn<RolePromoBannerModel>();
  final RxList<SupportPlanModel> supportPlans = <SupportPlanModel>[].obs;
  final Rxn<SupportPlanModel> selectedPlan = Rxn<SupportPlanModel>();

  final Rx<SupportPaymentMethod> selectedPaymentMethod =
      SupportPaymentMethod.wallet.obs;
  final RxDouble mockWalletBalance = 0.0.obs;

  final RxList<UserSupportModel> purchasedSupports = <UserSupportModel>[].obs;
  final Rxn<SupportTabCounts> supportCounts = Rxn<SupportTabCounts>();
  final Rx<SupportFilterTab> selectedSupportFilter = SupportFilterTab.all.obs;
  final Rxn<UserSupportModel> lastPurchasedSupport = Rxn<UserSupportModel>();
  final Rxn<SupportSummaryModel> supportSummary = Rxn<SupportSummaryModel>();
  final RxString errorMessage = ''.obs;
  final RxString summaryErrorMessage = ''.obs;
  final RxString supportsErrorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    await refreshRoleAndUser();
    await Future.wait([
      fetchPlansAndPromo(),
      fetchPurchasedSupports(),
      fetchWalletBalance(),
    ]);
  }

  Future<void> refreshRoleAndUser() async {
    final user = await BannerUserSessionHelper.resolveCurrentUser();
    currentUserRole.value = user.role;
    currentUserId.value = user.userId;
    currentDisplayName.value = user.displayName;
    promoBanner.value = await _supportService.fetchPromoBanner(user.role);
  }

  Future<void> fetchPlansAndPromo() async {
    try {
      isLoadingPlans.value = true;
      errorMessage.value = '';
      promoBanner.value =
          await _supportService.fetchPromoBanner(currentUserRole.value);

      final response = await _supportService.fetchSupportPlansResponse();
      supportPlans.assignAll(response.plans);

      if (response.walletBalance != null) {
        mockWalletBalance.value = response.walletBalance!;
      }

      if (response.plans.isEmpty) {
        selectedPlan.value = null;
      } else if (selectedPlan.value != null) {
        final currentSelected = selectedPlan.value!;
        final matched = response.plans.firstWhereOrNull(
          (p) =>
              p.id == currentSelected.id ||
              (currentSelected.planId != null &&
                  p.planId == currentSelected.planId),
        );
        selectedPlan.value = matched ?? response.plans.first;
      } else {
        selectedPlan.value = response.plans.first;
      }
    } on SupportPurchaseException catch (e) {
      supportPlans.clear();
      selectedPlan.value = null;
      errorMessage.value = e.message;
    } catch (e) {
      supportPlans.clear();
      selectedPlan.value = null;
      errorMessage.value = 'Unable to load support options.';
    } finally {
      isLoadingPlans.value = false;
    }
  }

  Future<void> fetchWalletBalance() async {
    try {
      mockWalletBalance.value = await _supportService.fetchWalletBalance();
    } catch (_) {}
  }

  Future<void> fetchPurchasedSupports({SupportFilterTab? filterTab}) async {
    final activeTab = filterTab ?? selectedSupportFilter.value;
    try {
      isLoadingSupports.value = true;
      supportsErrorMessage.value = '';
      final user = await BannerUserSessionHelper.resolveCurrentUser();
      currentUserRole.value = user.role;
      currentUserId.value = user.userId;
      currentDisplayName.value = user.displayName;

      final response = await _supportService.fetchMySupportsResponse(
        userId: user.userId,
        role: user.role,
        displayName: user.displayName,
        status: activeTab.apiStatus,
      );
      purchasedSupports.assignAll(response.supports);
      if (response.counts != null) {
        supportCounts.value = response.counts;
      }
    } on SupportPurchaseException catch (e) {
      purchasedSupports.clear();
      supportsErrorMessage.value = e.message;
    } catch (e) {
      purchasedSupports.clear();
      supportsErrorMessage.value = 'Unable to load purchased supports.';
    } finally {
      isLoadingSupports.value = false;
    }
  }

  Future<void> fetchSupportSummary({String? planId}) async {
    final targetPlan = selectedPlan.value;
    final resolvedPlanId = (planId != null && planId.trim().isNotEmpty)
        ? planId.trim()
        : (targetPlan != null
            ? (targetPlan.id.trim().isNotEmpty
                ? targetPlan.id.trim()
                : (targetPlan.planId ?? '').trim())
            : '');

    if (resolvedPlanId.isEmpty) {
      supportSummary.value = null;
      summaryErrorMessage.value = 'No support plan selected.';
      return;
    }

    try {
      isLoadingSummary.value = true;
      summaryErrorMessage.value = '';
      final response =
          await _supportService.fetchSupportSummaryResponse(resolvedPlanId);
      final data = response.data;
      supportSummary.value = data;

      if (data?.availableBalance != null) {
        mockWalletBalance.value = data!.availableBalance!;
      }
      if (data?.paymentMethod != null &&
          data!.paymentMethod!.trim().isNotEmpty) {
        final normalized = data.paymentMethod!.toLowerCase();
        selectedPaymentMethod.value =
            (normalized.contains('gateway') ||
                    normalized.contains('razorpay') ||
                    normalized.contains('online'))
                ? SupportPaymentMethod.paymentGateway
                : SupportPaymentMethod.wallet;
      }
    } on SupportPurchaseException catch (e) {
      supportSummary.value = null;
      summaryErrorMessage.value = e.message;
    } catch (e) {
      supportSummary.value = null;
      summaryErrorMessage.value = 'Unable to load support summary.';
    } finally {
      isLoadingSummary.value = false;
    }
  }

  void selectPlan(SupportPlanModel plan) {
    selectedPlan.value = plan;
    supportSummary.value = null;
    summaryErrorMessage.value = '';
  }

  void selectPaymentMethod(SupportPaymentMethod method) {
    selectedPaymentMethod.value = method;
  }

  Future<void> setSupportFilter(SupportFilterTab tab) async {
    selectedSupportFilter.value = tab;
    await fetchPurchasedSupports(filterTab: tab);
  }

  bool get isWalletBalanceSufficient {
    final summary = supportSummary.value;
    if (summary != null) {
      return summary.effectiveIsSufficient ?? false;
    }
    final plan = selectedPlan.value;
    if (plan == null) return false;
    return mockWalletBalance.value >= plan.amount;
  }

  int get allSupportsCount =>
      supportCounts.value?.all ?? purchasedSupports.length;

  List<UserSupportModel> get activeSupports => purchasedSupports
      .where((s) => s.status == SupportStatus.active)
      .toList();

  List<UserSupportModel> get upcomingSupports => purchasedSupports
      .where((s) => s.status == SupportStatus.upcoming)
      .toList();

  List<UserSupportModel> get expiredSupports => purchasedSupports
      .where((s) => s.status == SupportStatus.expired)
      .toList();

  List<UserSupportModel> get eligibleSupports =>
      purchasedSupports.where((s) => s.isEligibleForNewRequest).toList();

  int get activeSupportsCount =>
      supportCounts.value?.active ?? activeSupports.length;

  int get upcomingSupportsCount =>
      supportCounts.value?.upcoming ?? upcomingSupports.length;

  int get expiredSupportsCount =>
      supportCounts.value?.expired ?? expiredSupports.length;

  List<UserSupportModel> get filteredSupports {
    switch (selectedSupportFilter.value) {
      case SupportFilterTab.all:
        return purchasedSupports.toList();
      case SupportFilterTab.active:
        return activeSupports;
      case SupportFilterTab.upcoming:
        return upcomingSupports;
      case SupportFilterTab.expired:
        return expiredSupports;
    }
  }

  Future<bool> processPayment({
    SupportPaymentMethod? paymentMethod,
    bool simulateGatewayFailure = false,
    String? gatewayTransactionId,
  }) async {
    if (isProcessingPayment.value) return false;

    final summary = supportSummary.value;
    final selected = selectedPlan.value;
    final SupportPlanModel? effectivePlan = selected != null
        ? SupportPlanModel(
            id: summary?.planId.isNotEmpty == true ? summary!.planId : selected.id,
            planId: (summary?.planCode?.isNotEmpty == true)
                ? summary!.planCode
                : selected.planId,
            name: (summary?.planName?.isNotEmpty == true)
                ? summary!.planName!
                : selected.name,
            slug: selected.slug,
            amount: summary?.amount ?? selected.amount,
            durationDays: summary?.durationDays ?? selected.durationDays,
            bannerRequestsLimit:
                summary?.bannerRequestLimit ?? selected.bannerRequestsLimit,
            tier: selected.tier,
            iconType: summary?.iconType ?? selected.iconType,
            accentColor: selected.accentColor,
            description: selected.description,
            displayOrder: selected.displayOrder,
            isActive: selected.isActive,
            durationLabel: summary?.durationLabel ?? selected.durationLabel,
            requestLimitLabel: selected.requestLimitLabel,
            amountFormatted: summary?.amountFormatted ?? selected.amountFormatted,
          )
        : (summary != null
            ? SupportPlanModel(
                id: summary.planId,
                planId: summary.planCode ?? summary.planId,
                name: summary.planName ?? '',
                amount: summary.amount ?? 0.0,
                durationDays: summary.durationDays ?? 0,
                bannerRequestsLimit: summary.bannerRequestLimit ?? 0,
                tier: SupportPlanTier.basic,
                iconType: summary.iconType,
                durationLabel: summary.durationLabel,
                amountFormatted: summary.amountFormatted,
              )
            : null);

    if (effectivePlan == null) {
      showSnackBar('Please choose a support option to continue.', false);
      return false;
    }

    final method = paymentMethod ?? selectedPaymentMethod.value;
    if (method == SupportPaymentMethod.wallet && !isWalletBalanceSufficient) {
      showSnackBar(
        'Insufficient wallet balance. Please use Payment Gateway.',
        false,
      );
      return false;
    }

    try {
      isProcessingPayment.value = true;
      await refreshRoleAndUser();

      final newRecord = await _supportService.purchaseSupport(
        userId: currentUserId.value,
        role: currentUserRole.value,
        displayName: currentDisplayName.value,
        plan: effectivePlan,
        paymentMethod: method,
        transactionId: gatewayTransactionId,
        simulateGatewayFailure: simulateGatewayFailure,
      );

      lastPurchasedSupport.value = newRecord;
      if (method == SupportPaymentMethod.wallet) {
        if (newRecord.remainingWalletBalance != null) {
          mockWalletBalance.value = newRecord.remainingWalletBalance!;
          if (Get.isRegistered<ProfileController>()) {
            final profileCtrl = Get.find<ProfileController>();
            if (profileCtrl.profileData.value != null) {
              profileCtrl.profileData.value!.walletBalance =
                  newRecord.remainingWalletBalance!;
              profileCtrl.profileData.refresh();
            }
          }
        }
        await fetchWalletBalance();
      }
      await fetchPurchasedSupports();

      if (method == SupportPaymentMethod.wallet &&
          Get.isRegistered<WalletController>()) {
        Get.find<WalletController>().fetchWalletData(forceRefresh: true);
      }

      if (Get.isRegistered<BannerRequestController>()) {
        await Get.find<BannerRequestController>().refreshEligibleSupports();
      }

      return true;
    } on SupportPurchaseException catch (e) {
      showSnackBar(e.message, false);
      return false;
    } catch (e) {
      showSnackBar('Payment failed. Please try again.', false);
      return false;
    } finally {
      isProcessingPayment.value = false;
    }
  }
}
