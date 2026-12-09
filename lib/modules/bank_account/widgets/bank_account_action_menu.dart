import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/bank_account_model.dart';

enum BankAccountMenuAction {
  select,
  edit,
  delete,
}

class BankAccountActionMenu extends StatelessWidget {
  final BankAccountModel account;
  final VoidCallback? onSelect;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const BankAccountActionMenu({
    super.key,
    required this.account,
    this.onSelect,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<BankAccountMenuAction>(
      icon: Icon(
        Icons.more_vert_rounded,
        color: AppTheme.hintTextColor,
        size: 20,
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 160),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppTheme.whiteColor,
      onSelected: (action) {
        switch (action) {
          case BankAccountMenuAction.select:
            onSelect?.call();
            break;
          case BankAccountMenuAction.edit:
            onEdit?.call();
            break;
          case BankAccountMenuAction.delete:
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        if (account.isVerified && !account.isSelected && onSelect != null)
          PopupMenuItem(
            value: BankAccountMenuAction.select,
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 18,
                  color: AppTheme.primaryDeepBlue,
                ),
                const SizedBox(width: 10),
                Text(
                  'Use for Withdrawal',
                  style: AppFonts.mediumText.copyWith(
                    fontSize: 13,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        if (onEdit != null)
          PopupMenuItem(
            value: BankAccountMenuAction.edit,
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppTheme.secondaryColor,
                ),
                const SizedBox(width: 10),
                Text(
                  'Edit Account',
                  style: AppFonts.mediumText.copyWith(
                    fontSize: 13,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        if (onDelete != null)
          PopupMenuItem(
            value: BankAccountMenuAction.delete,
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppTheme.redTextColor,
                ),
                const SizedBox(width: 10),
                Text(
                  'Delete Account',
                  style: AppFonts.mediumText.copyWith(
                    fontSize: 13,
                    color: AppTheme.redTextColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
