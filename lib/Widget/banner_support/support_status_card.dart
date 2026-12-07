import 'package:flutter/material.dart';
import '../../Model/banner_support/support_plan_model.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/banner_formatters.dart';

class SupportStatusCard extends StatelessWidget {
  final UserSupportModel support;
  final VoidCallback? onTap;

  const SupportStatusCard({
    super.key,
    required this.support,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = support.status;
    final statusColors = _statusPalette(status);
    final iconStyle = _planIconStyle(support.tier);

    final String validityLabel = _resolveValidityLabel(status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.fieldBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconStyle.bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                iconStyle.icon,
                color: iconStyle.iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          support.planName,
                          style: AppFonts.semiBoldText.copyWith(
                            fontSize: 15,
                            color: AppTheme.secondaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColors.bg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status.label,
                          style: AppFonts.smallText.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: statusColors.fg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${support.effectiveAmountFormatted} | ${support.effectiveDurationLabel}',
                          style: AppFonts.semiBoldText.copyWith(
                            fontSize: 13,
                            color: AppTheme.primaryDeepBlue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (support.supportId != null &&
                          support.supportId!.trim().isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '#${support.supportId!.trim()}',
                          style: AppFonts.regularText.copyWith(
                            fontSize: 11,
                            color: AppTheme.hintTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (validityLabel.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppTheme.hintTextColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          validityLabel,
                          style: AppFonts.regularText.copyWith(
                            fontSize: 12,
                            color: AppTheme.subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.layers_outlined,
                        size: 13,
                        color: AppTheme.hintTextColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Requests: ${support.effectiveRequestsSummary}',
                        style: AppFonts.mediumText.copyWith(
                          fontSize: 12,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${support.remainingRequests} left)',
                        style: AppFonts.regularText.copyWith(
                          fontSize: 11.5,
                          color: support.remainingRequests > 0
                              ? AppTheme.greenColor
                              : AppTheme.hintTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textGrey400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  String _resolveValidityLabel(SupportStatus status) {
    if (status == SupportStatus.upcoming) {
      if (support.validFromFormatted != null &&
          support.validFromFormatted!.trim().isNotEmpty) {
        return 'Valid from: ${support.validFromFormatted!.trim()}';
      }
      if (support.hasStartDate) {
        return 'Valid from: ${BannerFormatters.formatDayMonthYear(support.startDate)}';
      }
      if (support.validTillFormatted != null &&
          support.validTillFormatted!.trim().isNotEmpty) {
        return 'Valid till: ${support.validTillFormatted!.trim()}';
      }
      return '';
    }

    if (support.validTillFormatted != null &&
        support.validTillFormatted!.trim().isNotEmpty) {
      return 'Valid till: ${support.validTillFormatted!.trim()}';
    }
    if (support.hasEndDate) {
      return 'Valid till: ${BannerFormatters.formatDayMonthYear(support.endDate)}';
    }
    return '';
  }

  _StatusColors _statusPalette(SupportStatus status) {
    switch (status) {
      case SupportStatus.active:
        return _StatusColors(
          bg: AppTheme.progressGreen.withValues(alpha: 0.14),
          fg: AppTheme.greenColor,
        );
      case SupportStatus.upcoming:
        return _StatusColors(
          bg: AppTheme.blueLightBg,
          fg: AppTheme.primaryDeepBlue,
        );
      case SupportStatus.expired:
        return _StatusColors(
          bg: AppTheme.greyBg100,
          fg: AppTheme.hintTextColor,
        );
    }
  }

  _PlanStyle _planIconStyle(SupportPlanTier tier) {
    switch (tier) {
      case SupportPlanTier.basic:
        return _PlanStyle(
          icon: Icons.campaign_rounded,
          bgColor: AppTheme.blueLightBg,
          iconColor: AppTheme.primaryDeepBlue,
        );
      case SupportPlanTier.standard:
        return _PlanStyle(
          icon: Icons.workspace_premium_rounded,
          bgColor: AppTheme.containeryellow,
          iconColor: AppTheme.containertxt,
        );
      case SupportPlanTier.premium:
        return _PlanStyle(
          icon: Icons.diamond_rounded,
          bgColor: AppTheme.lightCyanBackground,
          iconColor: AppTheme.greenColor,
        );
    }
  }
}

class _StatusColors {
  final Color bg;
  final Color fg;
  const _StatusColors({required this.bg, required this.fg});
}

class _PlanStyle {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  const _PlanStyle({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });
}
