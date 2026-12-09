import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';

class WithdrawalRejectionReasonCard extends StatelessWidget {
  final String reason;

  const WithdrawalRejectionReasonCard({
    super.key,
    required this.reason,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.redTextColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.redTextColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rejection Reason',
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 14,
              color: AppTheme.redTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reason,
            style: AppFonts.regularText.copyWith(
              fontSize: 13,
              color: AppTheme.redTextColor,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
