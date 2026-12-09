import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../bank_account/models/bank_account_model.dart';
import '../models/withdrawal_request_model.dart';

class WithdrawalBankDetailsSection extends StatefulWidget {
  final WithdrawalRequestModel request;
  final bool initiallyExpanded;

  const WithdrawalBankDetailsSection({
    super.key,
    required this.request,
    this.initiallyExpanded = false,
  });

  @override
  State<WithdrawalBankDetailsSection> createState() =>
      _WithdrawalBankDetailsSectionState();
}

class _WithdrawalBankDetailsSectionState
    extends State<WithdrawalBankDetailsSection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bank Details',
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 14.5,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.hintTextColor,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(height: 1, color: AppTheme.borderGreyLighter),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _detailRow('Bank Name', widget.request.bankName),
                  const SizedBox(height: 8),
                  _detailRow(
                    'Account Holder',
                    widget.request.accountHolderName,
                  ),
                  const SizedBox(height: 8),
                  _detailRow(
                    'Account Number',
                    widget.request.maskedAccountNumber,
                  ),
                  const SizedBox(height: 8),
                  _detailRow('IFSC Code', widget.request.ifscCode),
                  const SizedBox(height: 8),
                  _detailRow(
                    'Account Type',
                    widget.request.accountType.label,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppFonts.regularText.copyWith(
              fontSize: 12.5,
              color: AppTheme.hintTextColor,
            ),
          ),
        ),
        Text(
          ':  ',
          style: AppFonts.regularText.copyWith(
            fontSize: 12.5,
            color: AppTheme.hintTextColor,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppFonts.mediumText.copyWith(
              fontSize: 12.5,
              color: AppTheme.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
