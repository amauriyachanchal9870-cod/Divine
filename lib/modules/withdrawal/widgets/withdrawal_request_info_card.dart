import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/withdrawal_request_model.dart';
import 'withdrawal_status_card.dart';

/// Shared request metadata card used on both WithdrawalSubmittedScreen and
/// WithdrawalDetailsScreen (for all statuses).
class WithdrawalRequestInfoCard extends StatelessWidget {
  final String title;
  final WithdrawalRequestModel request;
  final bool showRequestedBeforeBank;

  const WithdrawalRequestInfoCard({
    super.key,
    required this.title,
    required this.request,
    this.showRequestedBeforeBank = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.fieldBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 15,
              color: AppTheme.secondaryColor,
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppTheme.borderGreyLighter),
          const SizedBox(height: 12),
          _buildInfoRow('Request ID', request.requestId),
          const SizedBox(height: 10),
          _buildInfoRow(
            'Amount',
            request.formattedAmount,
            valueBold: true,
          ),
          if (showRequestedBeforeBank) ...[
            const SizedBox(height: 10),
            _buildInfoRow('Requested On', request.requestedOnFormatted),
            if (request.status == WithdrawalStatus.approved &&
                request.approvedOnFormatted != null) ...[
              const SizedBox(height: 10),
              _buildInfoRow('Approved On', request.approvedOnFormatted!),
            ],
            if (request.status == WithdrawalStatus.rejected &&
                request.rejectedOnFormatted != null) ...[
              const SizedBox(height: 10),
              _buildInfoRow('Rejected On', request.rejectedOnFormatted!),
            ],
            const SizedBox(height: 10),
            _buildInfoRow('Bank Account', request.bankDisplay),
          ] else ...[
            const SizedBox(height: 10),
            _buildInfoRow('Bank Account', request.bankDisplay),
            const SizedBox(height: 10),
            _buildInfoRow('Requested On', request.requestedOnFormatted),
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 112,
                child: Text(
                  'Status',
                  style: AppFonts.regularText.copyWith(
                    fontSize: 13,
                    color: AppTheme.hintTextColor,
                  ),
                ),
              ),
              Text(
                ':  ',
                style: AppFonts.regularText.copyWith(
                  fontSize: 13,
                  color: AppTheme.hintTextColor,
                ),
              ),
              WithdrawalStatusBadge(status: request.status),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool valueBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: AppFonts.regularText.copyWith(
              fontSize: 13,
              color: AppTheme.hintTextColor,
            ),
          ),
        ),
        Text(
          ':  ',
          style: AppFonts.regularText.copyWith(
            fontSize: 13,
            color: AppTheme.hintTextColor,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: (valueBold ? AppFonts.semiBoldText : AppFonts.mediumText)
                .copyWith(
              fontSize: 13.5,
              color: AppTheme.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
