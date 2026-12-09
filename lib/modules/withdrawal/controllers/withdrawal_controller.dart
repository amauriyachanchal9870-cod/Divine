import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Model/campaign_details_model.dart';
import '../../../Utilities/banner_formatters.dart';
import '../../bank_account/controllers/bank_account_controller.dart';
import '../../bank_account/models/bank_account_model.dart';
import '../models/withdrawal_details_model.dart';
import '../models/withdrawal_request_model.dart';
import '../repositories/withdrawal_repository.dart';

class WithdrawalController extends GetxController {
  final WithdrawalRepository _withdrawalRepository;
  final BankAccountController bankAccountController;

  static const double minimumWithdrawalAmount = 1000.0;
  static const int maxNoteLength = 500;

  WithdrawalController({
    WithdrawalRepository? withdrawalRepository,
    BankAccountController? bankController,
  })  : _withdrawalRepository =
            withdrawalRepository ?? ApiWithdrawalRepository(),
        bankAccountController = bankController ??
            (Get.isRegistered<BankAccountController>()
                ? Get.find<BankAccountController>()
                : Get.put(BankAccountController()));

  final RxDouble availableBalance = 0.0.obs;
  final RxnString selectedCampaignId = RxnString();
  final Rxn<CampaignDetailsData> selectedCampaign = Rxn<CampaignDetailsData>();
  final Rxn<CampaignWithdrawalPreviewModel> campaignPreview =
      Rxn<CampaignWithdrawalPreviewModel>();
  final RxList<WithdrawalRequestModel> requests =
      <WithdrawalRequestModel>[].obs;
  final Rxn<WithdrawalRequestCounts> requestCounts =
      Rxn<WithdrawalRequestCounts>();
  final Rx<WithdrawalFilterTabType> selectedFilter =
      WithdrawalFilterTabType.all.obs;
  final Rxn<WithdrawalRequestModel> selectedRequest =
      Rxn<WithdrawalRequestModel>();
  final Rxn<WithdrawalDetailsModel> selectedDetails =
      Rxn<WithdrawalDetailsModel>();
  final Rxn<WithdrawalRequestModel> lastSubmittedRequest =
      Rxn<WithdrawalRequestModel>();
  final RxString submissionSuccessMessage = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingPreview = false.obs;
  final RxBool isLoadingDetails = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString previewErrorMessage = ''.obs;
  final RxString requestsErrorMessage = ''.obs;
  final RxString detailsErrorMessage = ''.obs;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final RxInt noteLength = 0.obs;

  @override
  void onInit() {
    super.onInit();
    noteController.addListener(() {
      noteLength.value = noteController.text.length;
    });
    loadInitialData();
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    await Future.wait([
      _loadAvailableBalance(),
      fetchWithdrawalRequests(filterTab: selectedFilter.value),
      if (bankAccountController.bankAccounts.isEmpty)
        bankAccountController.loadBankAccounts(),
    ]);
  }

  Future<void> _loadAvailableBalance() async {
    try {
      availableBalance.value =
          await _withdrawalRepository.getAvailableBalance();
    } catch (_) {
      // Balance stays unchanged if balance fetch fails.
    }
  }

  CampaignWithdrawalPreviewModel buildPreviewFromCampaign(
    CampaignDetailsData campaign,
  ) {
    final campaignId = (campaign.sId != null && campaign.sId!.trim().isNotEmpty)
        ? campaign.sId!.trim()
        : (campaign.campaignId?.trim() ?? '');
    final double collected = campaign.raisedAmount;
    const double feePercent = 5.0;
    final double feeAmount =
        collected > 0 ? (collected * (feePercent / 100)).roundToDouble() : 0.0;
    final double netPayable =
        (collected - feeAmount).clamp(0.0, double.infinity).toDouble();
    final bool eligible = netPayable >= minimumWithdrawalAmount;

    return CampaignWithdrawalPreviewModel(
      withdrawalType: 'Campaign',
      campaignId: campaignId,
      campaignCode: campaign.campaignId,
      campaignTitle: (campaign.title ?? '').trim().isNotEmpty
          ? campaign.title!.trim()
          : 'Campaign',
      campaignDescription: campaign.description,
      isVerified: campaign.isCampaignVerified,
      isWithdrawalEligible: eligible,
      eligibilityReason: eligible
          ? 'Eligible for withdrawal'
          : 'Minimum ${BannerFormatters.formatRupees(minimumWithdrawalAmount)} required',
      collectedAmount: collected,
      platformFeePercent: feePercent,
      platformFeeAmount: feeAmount,
      netPayableAmount: netPayable,
      alreadyRequestedAmount: 0.0,
      remainingWithdrawable: netPayable,
      defaultBankAccount: activeVerifiedBankAccount,
    );
  }

  Future<void> prepareCampaignWithdrawalRequest(
    CampaignDetailsData? campaign, {
    String? campaignId,
  }) async {
    amountController.clear();
    noteController.clear();
    noteLength.value = 0;
    errorMessage.value = '';
    previewErrorMessage.value = '';
    campaignPreview.value = null;
    selectedCampaign.value = campaign;

    final String resolvedId =
        (campaignId != null && campaignId.trim().isNotEmpty)
            ? campaignId.trim()
            : (campaign?.sId != null && campaign!.sId!.trim().isNotEmpty)
                ? campaign.sId!.trim()
                : (campaign?.campaignId?.trim() ?? '');

    if (resolvedId.isEmpty) {
      selectedCampaignId.value = null;
      previewErrorMessage.value = 'Campaign ID is missing.';
      return;
    }

    selectedCampaignId.value = resolvedId;

    try {
      isLoadingPreview.value = true;
      final results = await Future.wait([
        _withdrawalRepository.getCampaignWithdrawalPreview(resolvedId),
        if (bankAccountController.bankAccounts.isEmpty)
          bankAccountController.loadBankAccounts(),
      ]);
      final remotePreview = results.first as CampaignWithdrawalPreviewModel?;
      campaignPreview.value = remotePreview;
      if (remotePreview != null) {
        availableBalance.value = remotePreview.remainingWithdrawable;
        if (remotePreview.defaultBankAccount != null &&
            remotePreview.defaultBankAccount!.isVerified &&
            bankAccountController.selectedBankAccount.value == null) {
          bankAccountController.selectedBankAccount.value =
              remotePreview.defaultBankAccount;
        }
      }
    } on WithdrawalException catch (e) {
      campaignPreview.value = null;
      previewErrorMessage.value = e.message;
    } catch (_) {
      campaignPreview.value = null;
      previewErrorMessage.value = 'Unable to load campaign withdrawal details.';
    } finally {
      isLoadingPreview.value = false;
    }
  }

  Future<bool> submitCampaignWithdrawalRequest() async {
    if (isSubmitting.value) return false;
    final preview = campaignPreview.value;
    if (preview == null) {
      errorMessage.value = 'Campaign withdrawal details are not available.';
      return false;
    }

    if (!preview.isWithdrawalEligible) {
      errorMessage.value = (preview.eligibilityReason != null &&
              preview.eligibilityReason!.trim().isNotEmpty)
          ? preview.eligibilityReason!.trim()
          : 'This campaign is not eligible for withdrawal.';
      return false;
    }

    final double payoutAmount = preview.remainingWithdrawable > 0
        ? preview.remainingWithdrawable
        : preview.netPayableAmount;
    if (payoutAmount < minimumWithdrawalAmount) {
      errorMessage.value =
          'Minimum withdrawal amount is ${BannerFormatters.formatRupees(minimumWithdrawalAmount)}';
      return false;
    }

    final bank = activeVerifiedBankAccount;
    if (bank == null || !bank.isVerified) {
      errorMessage.value =
          'Please select or verify a bank account before requesting withdrawal.';
      return false;
    }

    try {
      isSubmitting.value = true;
      errorMessage.value = '';
      submissionSuccessMessage.value = '';
      final result = await _withdrawalRepository.submitWithdrawalRequest(
        amount: payoutAmount,
        bankAccount: bank,
        campaignId: preview.campaignId.isNotEmpty
            ? preview.campaignId
            : selectedCampaignId.value,
        note: noteController.text.trim(),
      );
      lastSubmittedRequest.value = result.request;
      submissionSuccessMessage.value = result.message ?? '';

      try {
        final response =
            await _withdrawalRepository.getWithdrawalRequestsResponse(
          status: selectedFilter.value.apiStatus,
        );
        requests.assignAll(response.requests);
        if (response.counts != null) {
          requestCounts.value = response.counts;
        }
      } catch (_) {
        requests.insert(0, result.request);
      }

      noteController.clear();
      noteLength.value = 0;
      return true;
    } on WithdrawalException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to submit withdrawal request.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> loadCampaignWithdrawalPreview(String campaignId) async {
    final trimmed = campaignId.trim();
    if (trimmed.isEmpty) return;

    try {
      isLoadingPreview.value = true;
      previewErrorMessage.value = '';
      selectedCampaignId.value = trimmed;
      final preview =
          await _withdrawalRepository.getCampaignWithdrawalPreview(trimmed);
      campaignPreview.value = preview;
      if (preview != null) {
        availableBalance.value = preview.remainingWithdrawable;
        if (preview.defaultBankAccount != null &&
            preview.defaultBankAccount!.isVerified &&
            bankAccountController.selectedBankAccount.value == null) {
          bankAccountController.selectedBankAccount.value =
              preview.defaultBankAccount;
        }
      }
    } on WithdrawalException catch (e) {
      previewErrorMessage.value = e.message;
    } catch (_) {
      previewErrorMessage.value = 'Unable to load campaign withdrawal preview.';
    } finally {
      isLoadingPreview.value = false;
    }
  }

  Future<void> fetchWithdrawalRequests({
    WithdrawalFilterTabType? filterTab,
  }) async {
    final activeTab = filterTab ?? selectedFilter.value;
    try {
      isLoading.value = true;
      requestsErrorMessage.value = '';
      errorMessage.value = '';
      final response =
          await _withdrawalRepository.getWithdrawalRequestsResponse(
        status: activeTab.apiStatus,
      );
      requests.assignAll(response.requests);
      if (response.counts != null) {
        requestCounts.value = response.counts;
      }
    } on WithdrawalException catch (e) {
      requests.clear();
      requestsErrorMessage.value = e.message;
      errorMessage.value = e.message;
    } catch (_) {
      requests.clear();
      requestsErrorMessage.value = 'Unable to load withdrawal requests.';
      errorMessage.value = 'Unable to load withdrawal requests.';
    } finally {
      isLoading.value = false;
    }
  }

  BankAccountModel? get activeVerifiedBankAccount {
    final selected = bankAccountController.selectedBankAccount.value;
    if (selected != null && selected.isVerified) {
      return selected;
    }
    return null;
  }

  List<WithdrawalRequestModel> get filteredRequests {
    switch (selectedFilter.value) {
      case WithdrawalFilterTabType.all:
        return requests.toList();
      case WithdrawalFilterTabType.pending:
        return requests
            .where((r) => r.status == WithdrawalStatus.pending)
            .toList();
      case WithdrawalFilterTabType.approved:
        return requests
            .where((r) => r.status == WithdrawalStatus.approved)
            .toList();
      case WithdrawalFilterTabType.rejected:
        return requests
            .where((r) => r.status == WithdrawalStatus.rejected)
            .toList();
    }
  }

  int countForTab(WithdrawalFilterTabType tab) {
    final counts = requestCounts.value;
    if (counts != null) {
      switch (tab) {
        case WithdrawalFilterTabType.all:
          return counts.all;
        case WithdrawalFilterTabType.pending:
          return counts.pending;
        case WithdrawalFilterTabType.approved:
          return counts.approved;
        case WithdrawalFilterTabType.rejected:
          return counts.rejected;
      }
    }

    switch (tab) {
      case WithdrawalFilterTabType.all:
        return requests.length;
      case WithdrawalFilterTabType.pending:
        return requests
            .where((r) => r.status == WithdrawalStatus.pending)
            .length;
      case WithdrawalFilterTabType.approved:
        return requests
            .where((r) => r.status == WithdrawalStatus.approved)
            .length;
      case WithdrawalFilterTabType.rejected:
        return requests
            .where((r) => r.status == WithdrawalStatus.rejected)
            .length;
    }
  }

  Future<void> setFilter(WithdrawalFilterTabType tab) async {
    selectedFilter.value = tab;
    await fetchWithdrawalRequests(filterTab: tab);
  }

  void fillMaxAmount() {
    final bal = availableBalance.value;
    if (bal <= 0) {
      amountController.text = '0';
      return;
    }
    amountController.text =
        bal % 1 == 0 ? bal.toInt().toString() : bal.toStringAsFixed(2);
  }

  String? validateAmount(String? raw) {
    final cleaned = (raw ?? '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) {
      return 'Withdrawal amount is required';
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid amount';
    }
    if (availableBalance.value < minimumWithdrawalAmount) {
      return 'Insufficient balance (minimum ${BannerFormatters.formatRupees(minimumWithdrawalAmount)})';
    }
    if (parsed < minimumWithdrawalAmount) {
      return 'Minimum withdrawal amount is ${BannerFormatters.formatRupees(minimumWithdrawalAmount)}';
    }
    if (parsed > availableBalance.value) {
      return 'Amount exceeds available balance (${BannerFormatters.formatRupees(availableBalance.value)})';
    }
    return null;
  }

  Future<void> prepareRequestForm({String? campaignId}) async {
    amountController.clear();
    noteController.clear();
    noteLength.value = 0;
    errorMessage.value = '';
    previewErrorMessage.value = '';
    if (campaignId != null && campaignId.trim().isNotEmpty) {
      await loadCampaignWithdrawalPreview(campaignId.trim());
    } else {
      selectedCampaignId.value = null;
      campaignPreview.value = null;
      await _loadAvailableBalance();
    }
  }

  Future<bool> submitWithdrawalRequest() async {
    if (isSubmitting.value) return false;
    final preview = campaignPreview.value;
    if (preview != null && !preview.isWithdrawalEligible) {
      errorMessage.value = (preview.eligibilityReason != null &&
              preview.eligibilityReason!.trim().isNotEmpty)
          ? preview.eligibilityReason!.trim()
          : 'This campaign is not eligible for withdrawal.';
      return false;
    }

    final amountError = validateAmount(amountController.text);
    if (amountError != null) {
      errorMessage.value = amountError;
      return false;
    }

    final bank = activeVerifiedBankAccount;
    if (bank == null) {
      errorMessage.value =
          'Please select or verify a bank account before requesting withdrawal.';
      return false;
    }

    final parsedAmount =
        double.parse(amountController.text.replaceAll(',', '').trim());

    try {
      isSubmitting.value = true;
      errorMessage.value = '';
      submissionSuccessMessage.value = '';
      final result = await _withdrawalRepository.submitWithdrawalRequest(
        amount: parsedAmount,
        bankAccount: bank,
        campaignId: selectedCampaignId.value,
        note: noteController.text.trim(),
      );
      lastSubmittedRequest.value = result.request;
      submissionSuccessMessage.value = result.message ?? '';

      if (selectedCampaignId.value != null &&
          selectedCampaignId.value!.trim().isNotEmpty) {
        final remaining = (availableBalance.value - parsedAmount)
            .clamp(0, double.infinity)
            .toDouble();
        availableBalance.value = remaining;
      } else {
        availableBalance.value =
            await _withdrawalRepository.getAvailableBalance();
      }

      try {
        final response =
            await _withdrawalRepository.getWithdrawalRequestsResponse(
          status: selectedFilter.value.apiStatus,
        );
        requests.assignAll(response.requests);
        if (response.counts != null) {
          requestCounts.value = response.counts;
        }
      } catch (_) {
        // Insert locally if background refresh fails so list remains up to date.
        requests.insert(0, result.request);
      }

      amountController.clear();
      noteController.clear();
      noteLength.value = 0;
      return true;
    } on WithdrawalException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to submit withdrawal request.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> openRequestDetails(WithdrawalRequestModel request) async {
    selectedRequest.value = request;
    selectedDetails.value = WithdrawalDetailsModel(request: request);
    detailsErrorMessage.value = '';
    try {
      isLoadingDetails.value = true;
      final lookupId = request.id.trim().isNotEmpty
          ? request.id.trim()
          : request.requestId.trim();
      final details = await _withdrawalRepository.getWithdrawalDetails(lookupId);
      selectedRequest.value = details.request;
      selectedDetails.value = details;
    } on WithdrawalException catch (e) {
      detailsErrorMessage.value = e.message;
    } catch (_) {
      detailsErrorMessage.value = 'Unable to refresh request details.';
    } finally {
      isLoadingDetails.value = false;
    }
  }
}
