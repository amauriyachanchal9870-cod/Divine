import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../Controller/banner_support_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Model/banner_support/support_plan_model.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Routes/my_routes.dart';
import '../../Services/razorpay_service.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/banner_formatters.dart';
import '../../Utilities/custom_appbar.dart';
import '../../Utilities/helper.dart';

typedef SupportGatewayCheckoutLauncher = void Function({
  required double amountInRupees,
  required String description,
  required String userEmail,
  required String userPhone,
  required void Function(String? paymentId) onSuccess,
  required void Function(int? code, String? message) onFailure,
});

class SupportSummaryScreen extends StatefulWidget {
  final SupportGatewayCheckoutLauncher? gatewayCheckoutLauncher;

  const SupportSummaryScreen({
    super.key,
    this.gatewayCheckoutLauncher,
  });

  @override
  State<SupportSummaryScreen> createState() => _SupportSummaryScreenState();
}

class _SupportSummaryScreenState extends State<SupportSummaryScreen> {
  late final BannerSupportController controller;
  RazorpayService? _razorpayService;

  String? _resolvedPlanIdArg;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BannerSupportController>()
        ? Get.find<BannerSupportController>()
        : Get.put(BannerSupportController());
    final args = Get.arguments;
    if (args is Map && args['planId'] != null) {
      _resolvedPlanIdArg = args['planId'].toString();
    } else if (args is String && args.trim().isNotEmpty) {
      _resolvedPlanIdArg = args.trim();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSupportSummary(planId: _resolvedPlanIdArg);
    });
  }

  @override
  void dispose() {
    _razorpayService?.dispose();
    super.dispose();
  }

  Future<void> _handleProceedToPayment() async {
    final summary = controller.supportSummary.value;
    if (summary == null) return;

    final method = controller.selectedPaymentMethod.value;
    if (method == SupportPaymentMethod.wallet) {
      final success = await controller.processPayment(
        paymentMethod: SupportPaymentMethod.wallet,
      );
      if (success && mounted) {
        Get.offNamed(MyRouters.supportPaymentSuccessScreen);
      }
      return;
    }

    _openPaymentGatewayCheckout(summary);
  }

  void _openPaymentGatewayCheckout(SupportSummaryModel summary) {
    final amountInRupees = summary.amount ?? 0.0;
    if (amountInRupees <= 0) {
      showSnackBar('Invalid support amount.', false);
      return;
    }

    final planTitle = summary.planName?.trim();
    final description = (planTitle != null && planTitle.isNotEmpty)
        ? 'Banner Support - $planTitle'
        : 'Banner Support';

    String userEmail = '';
    String userPhone = '';
    if (Get.isRegistered<ProfileController>()) {
      final profile = Get.find<ProfileController>().profileData.value;
      userEmail = profile?.email ?? '';
      userPhone = profile?.phone ?? '';
    }

    Future<void> handleGatewaySuccess(String? paymentId) async {
      if (!mounted) return;
      final success = await controller.processPayment(
        paymentMethod: SupportPaymentMethod.paymentGateway,
        gatewayTransactionId: paymentId,
      );
      if (success && mounted) {
        Get.offNamed(MyRouters.supportPaymentSuccessScreen);
      }
    }

    void handleGatewayFailure(int? code, String? message) {
      if (!mounted) return;
      if (code == Razorpay.PAYMENT_CANCELLED) {
        return;
      }
      final msg = message?.trim();
      if (msg == null ||
          msg.isEmpty ||
          msg.toLowerCase() == 'undefined' ||
          msg.toLowerCase() == 'null' ||
          msg.toLowerCase().contains('cancelled') ||
          msg.toLowerCase().contains('canceled')) {
        return;
      }
      showSnackBar(msg, false);
    }

    final customLauncher = widget.gatewayCheckoutLauncher;
    if (customLauncher != null) {
      customLauncher(
        amountInRupees: amountInRupees,
        description: description,
        userEmail: userEmail,
        userPhone: userPhone,
        onSuccess: handleGatewaySuccess,
        onFailure: handleGatewayFailure,
      );
      return;
    }

    _razorpayService ??= RazorpayService();
    _razorpayService!.openCheckout(
      amountInRupees: amountInRupees,
      description: description,
      userEmail: userEmail,
      userPhone: userPhone,
      onSuccess: (response) => handleGatewaySuccess(response.paymentId),
      onFailure: (response) =>
          handleGatewayFailure(response.code, response.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: AppString.supportSummary.tr,
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        if (controller.isLoadingSummary.value &&
            controller.supportSummary.value == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
            ),
          );
        }

        final summary = controller.supportSummary.value;
        if (controller.summaryErrorMessage.value.isNotEmpty ||
            summary == null) {
          final errMsg = controller.summaryErrorMessage.value.isNotEmpty
              ? controller.summaryErrorMessage.value
              : 'Unable to load support summary.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                    color: AppTheme.hintTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    errMsg,
                    textAlign: TextAlign.center,
                    style: AppFonts.mediumText.copyWith(
                      color: AppTheme.subTextColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      if (controller.selectedPlan.value == null &&
                          _resolvedPlanIdArg == null) {
                        Get.back();
                      } else {
                        controller.fetchSupportSummary(
                          planId: _resolvedPlanIdArg,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeepBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      (controller.selectedPlan.value == null &&
                              _resolvedPlanIdArg == null)
                          ? 'Choose a Plan'
                          : 'Retry',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final selectedMethod = controller.selectedPaymentMethod.value;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPlanSummaryCard(summary),
                    const SizedBox(height: 24),
                    Text(
                      AppString.paymentMethod.tr,
                      style: AppFonts.titleStyle.copyWith(
                        fontSize: 16,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildWalletPaymentCard(
                      summary: summary,
                      isSelected: selectedMethod == SupportPaymentMethod.wallet,
                      onTap: () => controller
                          .selectPaymentMethod(SupportPaymentMethod.wallet),
                    ),
                    const SizedBox(height: 12),
                    _buildGatewayPaymentCard(
                      isSelected:
                          selectedMethod == SupportPaymentMethod.paymentGateway,
                      onTap: () => controller.selectPaymentMethod(
                        SupportPaymentMethod.paymentGateway,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildBottomPayBar(
              summary: summary,
              isProcessing: controller.isProcessingPayment.value,
            ),
          ],
        );
      }),
    );
  }

  IconData _resolvePlanIcon(String? iconType) {
    switch ((iconType ?? '').trim().toLowerCase()) {
      case 'crown':
        return Icons.workspace_premium_rounded;
      case 'diamond':
        return Icons.diamond_outlined;
      case 'megaphone':
      default:
        return Icons.campaign_rounded;
    }
  }

  Widget _buildPlanSummaryCard(SupportSummaryModel summary) {
    final planName = summary.planName?.trim();
    final amountText = summary.effectiveAmountFormatted;
    final durationText = summary.effectiveDurationLabel;
    final requestLimit = summary.bannerRequestLimit;
    final validityText = summary.effectiveValidityRange;
    final scheduledStatus = summary.scheduledStatus?.trim();
    final willQueue = summary.willQueueAsUpcoming == true;
    final validFrom = summary.validFromFormatted?.trim();

    final rows = <Widget>[];
    if (durationText != null) {
      rows.add(_buildSummaryRow(
        Icons.calendar_today_outlined,
        'Duration',
        durationText,
      ));
    }
    if (requestLimit != null) {
      rows.add(_buildSummaryRow(
        Icons.layers_outlined,
        'Banner Requests',
        '$requestLimit',
      ));
    }
    // if (validityText != null) {
    //   rows.add(_buildSummaryRow(
    //     Icons.date_range_outlined,
    //     'Validity',
    //     validityText,
    //   ));
    // }
    // if (scheduledStatus != null && scheduledStatus.isNotEmpty) {
    //   rows.add(_buildSummaryRow(
    //     Icons.schedule_outlined,
    //     'Status',
    //     scheduledStatus,
    //   ));
    // }
    if (amountText != null) {
      rows.add(_buildSummaryRow(
        Icons.payments_outlined,
        'Amount',
        amountText,
        highlightValue: true,
      ));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.fieldBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.blueLightBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _resolvePlanIcon(summary.iconType),
                  color: AppTheme.primaryDeepBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (planName != null && planName.isNotEmpty)
                      Text(
                        planName,
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 16,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    if (amountText != null)
                      Text(
                        amountText,
                        style: AppFonts.titleStyle.copyWith(
                          fontSize: 20,
                          color: AppTheme.primaryDeepBlue,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: AppTheme.borderGreyLighter),
            const SizedBox(height: 14),
            for (int i = 0; i < rows.length; i++) ...[
              rows[i],
              if (i < rows.length - 1) const SizedBox(height: 12),
            ],
          ],
          if (willQueue) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.blueLightBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppTheme.primaryDeepBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (validFrom != null && validFrom.isNotEmpty)
                          ? 'Queued as Upcoming (starts $validFrom)'
                          : 'Queued as Upcoming',
                      style: AppFonts.smallText.copyWith(
                        fontSize: 11.5,
                        color: AppTheme.primaryDeepBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    IconData icon,
    String label,
    String value, {
    bool highlightValue = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppTheme.hintTextColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppFonts.regularText.copyWith(
              fontSize: 13.5,
              color: AppTheme.subTextColor,
            ),
          ),
        ),
        Text(
          value,
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 14,
            color: highlightValue
                ? AppTheme.primaryDeepBlue
                : AppTheme.secondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildWalletPaymentCard({
    required SupportSummaryModel summary,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final balance = summary.availableBalance;
    final isSufficient = summary.effectiveIsSufficient ?? true;
    final shortfall = summary.shortfall;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryDeepBlue.withValues(alpha: 0.04)
              : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.blueLightBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppTheme.primaryDeepBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wallet',
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 14.5,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      if (balance != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Available Balance: ${BannerFormatters.formatRupees(balance)}',
                          style: AppFonts.regularText.copyWith(
                            fontSize: 12,
                            color: isSufficient
                                ? AppTheme.subTextColor
                                : AppTheme.redTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? AppTheme.primaryDeepBlue
                      : AppTheme.textGrey400,
                  size: 22,
                ),
              ],
            ),
            if (!isSufficient) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.redColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  (shortfall != null && shortfall > 0)
                      ? 'Insufficient wallet balance (Shortfall: ${BannerFormatters.formatRupees(shortfall)}). Choose Payment Gateway instead.'
                      : 'Insufficient wallet balance for this plan. Choose Payment Gateway instead.',
                  style: AppFonts.smallText.copyWith(
                    fontSize: 11,
                    color: AppTheme.redTextColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGatewayPaymentCard({
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryDeepBlue.withValues(alpha: 0.04)
              : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.lightCyanBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.credit_card_outlined,
                color: AppTheme.greenColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Payment Gateway',
                style: AppFonts.semiBoldText.copyWith(
                  fontSize: 14.5,
                  color: AppTheme.secondaryColor,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPayBar({
    required SupportSummaryModel summary,
    required bool isProcessing,
  }) {
    final amountText = summary.effectiveAmountFormatted;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isProcessing ? null : _handleProceedToPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDeepBlue,
              foregroundColor: AppTheme.whiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isProcessing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                : Text(
                    amountText != null
                        ? '${AppString.proceedToPayment.tr} • $amountText'
                        : AppString.proceedToPayment.tr,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 15,
                      color: AppTheme.whiteColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

