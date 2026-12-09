import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/bank_account_model.dart';

class BankVerificationBadge extends StatelessWidget {
  final BankVerificationStatus status;

  const BankVerificationBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color fgColor;
    final Color bgColor;
    final IconData icon;

    switch (status) {
      case BankVerificationStatus.verified:
        fgColor = AppTheme.greenColor;
        bgColor = AppTheme.greenColor.withValues(alpha: 0.12);
        icon = Icons.check_circle_rounded;
        break;
      case BankVerificationStatus.pending:
        fgColor = AppTheme.containertxt;
        bgColor = AppTheme.containeryellow;
        icon = Icons.access_time_filled_rounded;
        break;
      case BankVerificationStatus.rejected:
        fgColor = AppTheme.redTextColor;
        bgColor = AppTheme.redTextColor.withValues(alpha: 0.12);
        icon = Icons.cancel_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 11.5,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
