import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/withdrawal_request_model.dart';

class WithdrawalStatusTheme {
  final Color fgColor;
  final Color bgColor;
  final Color softBgColor;
  final IconData icon;
  final String title;
  final String defaultSubtitle;

  const WithdrawalStatusTheme({
    required this.fgColor,
    required this.bgColor,
    required this.softBgColor,
    required this.icon,
    required this.title,
    required this.defaultSubtitle,
  });

  static WithdrawalStatusTheme of(WithdrawalStatus status) {
    switch (status) {
      case WithdrawalStatus.pending:
        return WithdrawalStatusTheme(
          fgColor: AppTheme.containertxt,
          bgColor: AppTheme.containeryellow,
          softBgColor: AppTheme.containeryellow,
          icon: Icons.access_time_filled_rounded,
          title: 'Pending Review',
          defaultSubtitle: 'Your request is under review by Admin.',
        );
      case WithdrawalStatus.approved:
        return WithdrawalStatusTheme(
          fgColor: AppTheme.greenColor,
          bgColor: AppTheme.greenColor.withValues(alpha: 0.12),
          softBgColor: AppTheme.greenColor.withValues(alpha: 0.10),
          icon: Icons.check_circle_rounded,
          title: 'Approved',
          defaultSubtitle:
              'Your withdrawal request has been approved and amount is being processed.',
        );
      case WithdrawalStatus.rejected:
        return WithdrawalStatusTheme(
          fgColor: AppTheme.redTextColor,
          bgColor: AppTheme.redTextColor.withValues(alpha: 0.12),
          softBgColor: AppTheme.redTextColor.withValues(alpha: 0.10),
          icon: Icons.cancel_rounded,
          title: 'Rejected',
          defaultSubtitle:
              'Your withdrawal request has been rejected by Admin.',
        );
    }
  }
}

/// Reusable compact pill badge showing withdrawal status.
class WithdrawalStatusBadge extends StatelessWidget {
  final WithdrawalStatus status;

  const WithdrawalStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final style = WithdrawalStatusTheme.of(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 13, color: style.fgColor),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: AppFonts.semiBoldText.copyWith(
              fontSize: 11.5,
              color: style.fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable dynamic status banner card rendered on WithdrawalDetailsScreen
/// for Pending, Approved, and Rejected states.
class WithdrawalStatusCard extends StatelessWidget {
  final WithdrawalStatus status;
  final String? customMessage;

  const WithdrawalStatusCard({
    super.key,
    required this.status,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    final style = WithdrawalStatusTheme.of(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: style.softBgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: style.fgColor.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: style.fgColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              style.icon,
              color: style.fgColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  style.title,
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 15,
                    color: style.fgColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customMessage ?? style.defaultSubtitle,
                  style: AppFonts.regularText.copyWith(
                    fontSize: 12.5,
                    color: AppTheme.secondaryColor.withValues(alpha: 0.8),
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
