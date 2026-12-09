import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../Utilities/app_assets.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/banner_formatters.dart';

class CampaignWithdrawalSummaryCard extends StatelessWidget {
  final String title;
  final String? description;
  final String? imageUrl;
  final bool isEligible;
  final String eligibilityText;
  final double totalCollected;
  final double platformFee;
  final double netPayable;
  final String? totalCollectedFormatted;
  final String? platformFeeFormatted;
  final String? netPayableFormatted;

  const CampaignWithdrawalSummaryCard({
    super.key,
    required this.title,
    this.description,
    this.imageUrl,
    this.isEligible = true,
    this.eligibilityText = 'Eligible for withdrawal',
    required this.totalCollected,
    required this.platformFee,
    required this.netPayable,
    this.totalCollectedFormatted,
    this.platformFeeFormatted,
    this.netPayableFormatted,
  });

  @override
  Widget build(BuildContext context) {
    final badgeFg = isEligible ? AppTheme.greenColor : AppTheme.redTextColor;
    final badgeBg = badgeFg.withValues(alpha: 0.12);
    final badgeIcon =
        isEligible ? Icons.check_circle_rounded : Icons.error_rounded;

    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: (imageUrl != null && imageUrl!.trim().isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: imageUrl!.trim(),
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Image.asset(
                            AppAssets.appLogo,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                          ),
                          errorWidget: (_, __, ___) => Image.asset(
                            AppAssets.appLogo,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          AppAssets.appLogo,
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppFonts.titleStyle.copyWith(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.secondaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (description != null &&
                          description!.trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          description!.trim(),
                          style: AppFonts.regularText.copyWith(
                            fontSize: 12,
                            color: AppTheme.hintTextColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(badgeIcon, size: 14, color: badgeFg),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                eligibilityText,
                                style: AppFonts.semiBoldText.copyWith(
                                  fontSize: 11.5,
                                  color: badgeFg,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppTheme.borderGreyLighter),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _buildMetricColumn(
                      label: 'Total collected',
                      value: (totalCollectedFormatted != null &&
                              totalCollectedFormatted!.trim().isNotEmpty)
                          ? totalCollectedFormatted!.trim()
                          : BannerFormatters.formatRupees(totalCollected),
                      valueColor: AppTheme.secondaryColor,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppTheme.borderGreyLighter,
                  ),
                  Expanded(
                    child: _buildMetricColumn(
                      label: 'Platform fee',
                      value: (platformFeeFormatted != null &&
                              platformFeeFormatted!.trim().isNotEmpty)
                          ? platformFeeFormatted!.trim()
                          : BannerFormatters.formatRupees(platformFee),
                      valueColor: AppTheme.secondaryColor,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppTheme.borderGreyLighter,
                  ),
                  Expanded(
                    child: _buildMetricColumn(
                      label: 'Net payable',
                      value: (netPayableFormatted != null &&
                              netPayableFormatted!.trim().isNotEmpty)
                          ? netPayableFormatted!.trim()
                          : BannerFormatters.formatRupees(netPayable),
                      valueColor: AppTheme.greenColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppFonts.regularText.copyWith(
              fontSize: 11.5,
              color: AppTheme.hintTextColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppFonts.titleStyle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
