import 'package:flutter/material.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';

/// Reusable information box supporting both a single paragraph message
/// and a titled bullet list (used on Request Withdrawal, Approved Details,
/// and Bank Account Management screens).
class WithdrawalInfoCard extends StatelessWidget {
  final String? title;
  final String? message;
  final List<String> bullets;

  const WithdrawalInfoCard({
    super.key,
    this.title,
    this.message,
    this.bullets = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.taxNoticeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryDeepBlue.withValues(alpha: 0.14),
        ),
      ),
      child: bullets.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.trim().isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.info_rounded,
                        color: AppTheme.linkTextColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title!,
                        style: AppFonts.semiBoldText.copyWith(
                          fontSize: 13.5,
                          color: AppTheme.primaryDeepBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                ...bullets.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '•  ',
                          style: AppFonts.semiBoldText.copyWith(
                            fontSize: 12.5,
                            color: AppTheme.subTextColor,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            line,
                            style: AppFonts.regularText.copyWith(
                              fontSize: 12.5,
                              color: AppTheme.subTextColor,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_rounded,
                  color: AppTheme.linkTextColor,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message ?? '',
                    style: AppFonts.regularText.copyWith(
                      fontSize: 12.5,
                      color: AppTheme.subTextColor,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
