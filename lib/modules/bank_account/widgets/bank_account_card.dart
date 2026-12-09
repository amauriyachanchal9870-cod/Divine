import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/bank_account_model.dart';
import 'bank_account_action_menu.dart';
import 'bank_verification_badge.dart';

/// Shared reusable card for displaying bank account details on both
/// Bank Account Management and Request Withdrawal screens.
class BankAccountCard extends StatelessWidget {
  final BankAccountModel account;
  final bool showAccountType;
  final bool showActionMenu;
  final bool showVerificationBadge;
  final bool highlightSelected;
  final VoidCallback? onTap;
  final VoidCallback? onSelect;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const BankAccountCard({
    super.key,
    required this.account,
    this.showAccountType = true,
    this.showActionMenu = true,
    this.showVerificationBadge = true,
    this.highlightSelected = false,
    this.onTap,
    this.onSelect,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted = highlightSelected && account.isSelected;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isHighlighted
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isHighlighted ? 1.4 : 1.0,
          ),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.blueLightBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.account_balance_rounded,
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
                        account.bankName,
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 15,
                          color: AppTheme.secondaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        account.cardMaskedNumber,
                        style: AppFonts.mediumText.copyWith(
                          fontSize: 13,
                          color: AppTheme.subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showVerificationBadge) ...[
                  const SizedBox(width: 8),
                  BankVerificationBadge(status: account.verificationStatus),
                ],
                if (showActionMenu)
                  BankAccountActionMenu(
                    account: account,
                    onSelect: onSelect,
                    onEdit: onEdit,
                    onDelete: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: AppTheme.borderGreyLighter),
            const SizedBox(height: 12),
            _buildDetailRow('Account Holder Name', account.accountHolderName),
            const SizedBox(height: 8),
            _buildDetailRow('IFSC Code', account.ifscCode),
            if (showAccountType) ...[
              const SizedBox(height: 8),
              _buildDetailRow('Account Type', account.accountType.label),
            ],
            if (isHighlighted) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.radio_button_checked,
                    size: 15,
                    color: AppTheme.primaryDeepBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Active for Withdrawals',
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 11.5,
                      color: AppTheme.primaryDeepBlue,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 148,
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
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 12.5,
              color: AppTheme.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
