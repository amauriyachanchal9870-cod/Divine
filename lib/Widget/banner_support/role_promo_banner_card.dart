import 'package:flutter/material.dart';
import '../../Model/banner_support/banner_user_role.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';

class RolePromoBannerCard extends StatelessWidget {
  final RolePromoBannerModel banner;

  const RolePromoBannerCard({
    super.key,
    required this.banner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDeepBlue,
            AppTheme.successScreenBgBottom,
            AppTheme.raiseGradientEnd,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDeepBlue.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    banner.badgeLabel,
                    style: AppFonts.smallText.copyWith(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  banner.title,
                  style: AppFonts.titleStyle.copyWith(
                    color: Colors.white,
                    fontSize: 16.5,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  banner.subtitle,
                  style: AppFonts.regularText.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _buildRoleIllustration(),
        ],
      ),
    );
  }

  Widget _buildRoleIllustration() {
    switch (banner.role) {
      case BannerUserRole.individual:
        return Container(
          width: 82,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.amberStars.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.image_outlined,
                  color: AppTheme.primaryDeepBlue,
                  size: 16,
                ),
              ),
            ],
          ),
        );
      case BannerUserRole.ngo:
        return Container(
          width: 82,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFFF8A80),
                size: 18,
              ),
              const SizedBox(height: 2),
              const Icon(
                Icons.groups_rounded,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(height: 2),
              Icon(
                Icons.volunteer_activism_rounded,
                color: AppTheme.amberStars,
                size: 18,
              ),
            ],
          ),
        );
      case BannerUserRole.corporate:
        return Container(
          width: 82,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.apartment_rounded,
                color: Colors.white,
                size: 34,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      color: AppTheme.progressGreen,
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'CSR',
                      style: AppFonts.boldLink.copyWith(
                        color: AppTheme.primaryDeepBlue,
                        fontSize: 10,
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
}

