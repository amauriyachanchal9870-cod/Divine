import 'package:flutter/material.dart';
import '../../Model/banner_support/support_plan_model.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';

class SupportPlanCard extends StatelessWidget {
  final SupportPlanModel plan;
  final bool isSelected;
  final VoidCallback onTap;

  const SupportPlanCard({
    super.key,
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final _PlanIconStyle iconStyle = _resolveIconStyle(plan);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryDeepBlue.withValues(alpha: 0.04)
              : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isSelected ? 1.8 : 1.0,
          ),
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconStyle.bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                iconStyle.icon,
                color: iconStyle.iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 15,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plan.effectiveAmountFormatted,
                    style: AppFonts.titleStyle.copyWith(
                      fontSize: 18,
                      color: AppTheme.primaryDeepBlue,
                    ),
                  ),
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
                        plan.effectiveDurationLabel,
                        style: AppFonts.regularText.copyWith(
                          fontSize: 12,
                          color: AppTheme.subTextColor,
                        ),
                      ),
                    ],
                  ),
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
                        plan.effectiveRequestLimitLabel,
                        style: AppFonts.regularText.copyWith(
                          fontSize: 12,
                          color: AppTheme.subTextColor,
                        ),
                      ),
                    ],
                  ),
                  // if (plan.description != null &&
                  //     plan.description!.trim().isNotEmpty) ...[
                  //   const SizedBox(height: 5),
                  //   Text(
                  //     plan.description!.trim(),
                  //     style: AppFonts.regularText.copyWith(
                  //       fontSize: 11.5,
                  //       color: AppTheme.hintTextColor,
                  //       height: 1.35,
                  //     ),
                  //     maxLines: 2,
                  //     overflow: TextOverflow.ellipsis,
                  //   ),
                  // ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  _PlanIconStyle _resolveIconStyle(SupportPlanModel plan) {
    final IconData resolvedIcon = _resolveIconData(plan.iconType, plan.tier);
    final Color? apiAccent = _parseHexColor(plan.accentColor);

    if (apiAccent != null) {
      return _PlanIconStyle(
        icon: resolvedIcon,
        bgColor: apiAccent.withValues(alpha: 0.12),
        iconColor: apiAccent,
      );
    }

    switch (plan.tier) {
      case SupportPlanTier.basic:
        return _PlanIconStyle(
          icon: resolvedIcon,
          bgColor: AppTheme.blueLightBg,
          iconColor: AppTheme.primaryDeepBlue,
        );
      case SupportPlanTier.standard:
        return _PlanIconStyle(
          icon: resolvedIcon,
          bgColor: AppTheme.containeryellow,
          iconColor: AppTheme.containertxt,
        );
      case SupportPlanTier.premium:
        return _PlanIconStyle(
          icon: resolvedIcon,
          bgColor: AppTheme.lightCyanBackground,
          iconColor: AppTheme.greenColor,
        );
    }
  }

  IconData _resolveIconData(String? iconType, SupportPlanTier fallbackTier) {
    final normalized = (iconType ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'megaphone':
      case 'campaign':
        return Icons.campaign_rounded;
      case 'crown':
      case 'premium':
        return Icons.workspace_premium_rounded;
      case 'diamond':
      case 'gem':
        return Icons.diamond_rounded;
      default:
        switch (fallbackTier) {
          case SupportPlanTier.basic:
            return Icons.campaign_rounded;
          case SupportPlanTier.standard:
            return Icons.workspace_premium_rounded;
          case SupportPlanTier.premium:
            return Icons.diamond_rounded;
        }
    }
  }

  Color? _parseHexColor(String? hex) {
    if (hex == null) return null;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      return parsed != null ? Color(parsed) : null;
    }
    if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      return parsed != null ? Color(parsed) : null;
    }
    return null;
  }
}

class _PlanIconStyle {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  const _PlanIconStyle({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });
}
