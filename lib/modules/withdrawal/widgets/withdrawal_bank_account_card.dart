import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../bank_account/models/bank_account_model.dart';
import '../../bank_account/widgets/bank_account_card.dart';

/// Displays the currently selected bank account on Request Withdrawal screen,
/// reusing [BankAccountCard] and exposing an edit action to manage/switch accounts.
class WithdrawalBankAccountCard extends StatelessWidget {
  final BankAccountModel? bankAccount;
  final VoidCallback onEditTap;
  final String title;
  final String? actionLabel;
  final bool showVerificationBadge;

  const WithdrawalBankAccountCard({
    super.key,
    required this.bankAccount,
    required this.onEditTap,
    this.title = 'Bank Account',
    this.actionLabel,
    this.showVerificationBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 14.5,
                color: AppTheme.secondaryColor,
              ),
            ),
            if (actionLabel != null && actionLabel!.trim().isNotEmpty)
              InkWell(
                onTap: onEditTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: AppTheme.linkTextColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        actionLabel!,
                        style: AppFonts.mediumText.copyWith(
                          fontSize: 13,
                          color: AppTheme.linkTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              IconButton(
                onPressed: onEditTap,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppTheme.primaryDeepBlue,
                ),
                tooltip: 'Edit Bank Account',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (bankAccount != null)
          BankAccountCard(
            account: bankAccount!,
            showAccountType: false,
            showActionMenu: false,
            showVerificationBadge: showVerificationBadge,
            onTap: onEditTap,
          )
        else
          InkWell(
            onTap: onEditTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.whiteColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.fieldBorderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.blueLightBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.account_balance_outlined,
                      color: AppTheme.primaryDeepBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No verified bank account selected. Tap to manage or add bank account.',
                      style: AppFonts.mediumText.copyWith(
                        fontSize: 13,
                        color: AppTheme.subTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textGrey400,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
