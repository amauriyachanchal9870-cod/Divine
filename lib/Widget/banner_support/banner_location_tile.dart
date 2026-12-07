import 'package:flutter/material.dart';
import '../../Model/banner_support/banner_location_model.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';

IconData resolveBannerLocationIcon(String iconKey) {
  switch (iconKey) {
    case 'home':
      return Icons.home_outlined;
    case 'campaigns':
      return Icons.campaign_outlined;
    case 'fundraisers':
      return Icons.volunteer_activism_outlined;
    case 'ngos':
      return Icons.groups_outlined;
    case 'discover':
      return Icons.explore_outlined;
    case 'profile':
      return Icons.person_outline_rounded;
    default:
      return Icons.place_outlined;
  }
}

class BannerLocationTile extends StatelessWidget {
  final BannerLocationModel location;
  final bool isSelected;
  final VoidCallback onTap;

  const BannerLocationTile({
    super.key,
    required this.location,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryDeepBlue.withValues(alpha: 0.04)
              : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryDeepBlue
                : AppTheme.fieldBorderColor,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryDeepBlue.withValues(alpha: 0.12)
                    : AppTheme.blueLightBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                resolveBannerLocationIcon(location.iconKey),
                color: AppTheme.primaryDeepBlue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 14,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ratio ${location.aspectRatioLabel} • ${location.recommendedSize}',
                    style: AppFonts.regularText.copyWith(
                      fontSize: 11,
                      color: AppTheme.hintTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? AppTheme.primaryDeepBlue
                  : AppTheme.textGrey400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

