import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/banner_formatters.dart';

class WithdrawalBalanceCard extends StatelessWidget {
  final double availableBalance;
  final String label;

  const WithdrawalBalanceCard({
    super.key,
    required this.availableBalance,
    this.label = 'Available Balance for Withdrawal',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.greenColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.greenColor.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.greenColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.mediumText.copyWith(
                    fontSize: 12.5,
                    color: AppTheme.subTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  BannerFormatters.formatRupees(availableBalance),
                  style: AppFonts.titleStyle.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.greenColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
