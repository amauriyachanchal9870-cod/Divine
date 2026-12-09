import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/custom_appbar.dart';
import '../controllers/withdrawal_controller.dart';
import '../models/withdrawal_request_model.dart';
import '../widgets/withdrawal_bank_details_section.dart';
import '../widgets/withdrawal_info_card.dart';
import '../widgets/withdrawal_primary_button.dart';
import '../widgets/withdrawal_rejection_reason_card.dart';
import '../widgets/withdrawal_request_info_card.dart';
import '../widgets/withdrawal_status_card.dart';

/// Single dynamic Withdrawal Details screen that renders Pending Review,
/// Approved, and Rejected layouts from reusable status-driven widgets.
class WithdrawalDetailsScreen extends StatelessWidget {
  const WithdrawalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<WithdrawalController>()
        ? Get.find<WithdrawalController>()
        : Get.put(WithdrawalController());
    final arg = Get.arguments;

    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: 'Withdrawal Details',
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        final WithdrawalRequestModel? request =
            arg is WithdrawalRequestModel
                ? ((controller.selectedRequest.value?.id == arg.id ||
                        (arg.requestId.isNotEmpty &&
                            controller.selectedRequest.value?.requestId ==
                                arg.requestId))
                    ? controller.selectedRequest.value
                    : arg)
                : controller.selectedRequest.value;

        if (controller.isLoadingDetails.value && request == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
            ),
          );
        }

        if (request == null) {
          return Center(
            child: Text(
              'Withdrawal request not found.',
              style: AppFonts.mediumText.copyWith(color: AppTheme.subTextColor),
            ),
          );
        }

        final status = request.status;
        final detailsMsg = controller.selectedDetails.value?.processingMessage ??
            'The amount will be transferred to your bank account within 2-5 working days.';

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WithdrawalStatusCard(status: status),
                    const SizedBox(height: 16),

                    WithdrawalRequestInfoCard(
                      title: 'Request Information',
                      request: request,
                    ),
                    const SizedBox(height: 16),

                    if (status == WithdrawalStatus.pending) ...[
                      if (request.note != null &&
                          request.note!.trim().isNotEmpty) ...[
                        _buildNoteCard(request.note!.trim()),
                        const SizedBox(height: 16),
                      ],
                      WithdrawalBankDetailsSection(request: request),
                    ] else if (status == WithdrawalStatus.approved) ...[
                      WithdrawalInfoCard(message: detailsMsg),
                      const SizedBox(height: 16),
                      WithdrawalBankDetailsSection(request: request),
                    ] else if (status == WithdrawalStatus.rejected) ...[
                      WithdrawalRejectionReasonCard(
                        reason: (request.rejectionReason != null &&
                                request.rejectionReason!.trim().isNotEmpty)
                            ? request.rejectionReason!.trim()
                            : 'Request was rejected by Admin.',
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (status == WithdrawalStatus.rejected)
              WithdrawalPrimaryButton(
                label: 'Submit New Request',
                icon: Icons.send_rounded,
                onPressed: () {
                  controller.prepareRequestForm();
                  Get.toNamed(MyRouters.requestWithdrawalScreen);
                },
              ),
          ],
        );
      }),
    );
  }

  Widget _buildNoteCard(String note) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note',
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 14.5,
              color: AppTheme.secondaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.greyBg50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              note,
              style: AppFonts.regularText.copyWith(
                fontSize: 13,
                color: AppTheme.subTextColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
