import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../models/withdrawal_request_model.dart';
import 'withdrawal_status_card.dart';

class WithdrawalRequestCard extends StatelessWidget {
  final WithdrawalRequestModel request;
  final VoidCallback onTap;

  const WithdrawalRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = WithdrawalStatusTheme.of(request.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: style.bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                style.icon,
                color: style.fgColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.requestId,
                    style: AppFonts.mediumText.copyWith(
                      fontSize: 12.5,
                      color: AppTheme.hintTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.formattedAmount,
                    style: AppFonts.titleStyle.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    request.requestedOnFormatted,
                    style: AppFonts.regularText.copyWith(
                      fontSize: 12,
                      color: AppTheme.hintTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.bankDisplay,
                    style: AppFonts.regularText.copyWith(
                      fontSize: 12,
                      color: AppTheme.subTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            WithdrawalStatusBadge(status: request.status),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textGrey400,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
