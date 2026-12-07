import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_theme.dart';
import 'banner_location_tile.dart';

class BannerRequestCard extends StatelessWidget {
  final BannerRequestModel request;
  final VoidCallback? onTap;

  const BannerRequestCard({
    super.key,
    required this.request,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeStyle = _statusStyle(request.status);
    final String? targetRef = request.targetReferenceOrNull;
    final String dateText = _resolveCardDateText();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 72,
                height: 72,
                child: _buildThumbnail(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.bannerTitle,
                    style: AppFonts.semiBoldText.copyWith(
                      fontSize: 14.5,
                      color: AppTheme.secondaryColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeStyle.bg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          request.effectiveStatusLabel,
                          style: AppFonts.smallText.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: badgeStyle.fg,
                          ),
                        ),
                      ),
                      if (request.requestId != null &&
                          request.requestId!.trim().isNotEmpty)
                        Text(
                          '#${request.requestId!.trim()}',
                          style: AppFonts.regularText.copyWith(
                            fontSize: 11,
                            color: AppTheme.hintTextColor,
                          ),
                        ),
                    ],
                  ),
                  if (request.hasBannerFor && targetRef != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${request.bannerFor.label}: $targetRef',
                      style: AppFonts.regularText.copyWith(
                        fontSize: 11.5,
                        color: AppTheme.subTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else if (request.location.name.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          resolveBannerLocationIcon(request.location.iconKey),
                          size: 12.5,
                          color: AppTheme.hintTextColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            request.location.name.trim(),
                            style: AppFonts.regularText.copyWith(
                              fontSize: 11.5,
                              color: AppTheme.subTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (dateText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          (request.status == BannerRequestStatus.live ||
                                  request.status == BannerRequestStatus.expired)
                              ? Icons.calendar_today_outlined
                              : Icons.schedule_outlined,
                          size: 12,
                          color: AppTheme.hintTextColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            dateText,
                            style: AppFonts.regularText.copyWith(
                              fontSize: 11.5,
                              color: AppTheme.subTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (request.status == BannerRequestStatus.rejected &&
                      request.rejectionReason != null &&
                      request.rejectionReason!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.redColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Reason: ${request.rejectionReason}',
                        style: AppFonts.smallText.copyWith(
                          fontSize: 11,
                          color: AppTheme.redTextColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textGrey400,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveCardDateText() {
    if (request.status == BannerRequestStatus.live ||
        request.status == BannerRequestStatus.expired) {
      final range = request.effectiveValidityRange;
      if (range.isNotEmpty) return range;
    }
    final requested = request.effectiveRequestedAt;
    if (requested.isNotEmpty) {
      return 'Requested: $requested';
    }
    return request.effectiveValidityRange;
  }

  Widget _buildThumbnail() {
    if (request.localImagePath != null &&
        request.localImagePath!.isNotEmpty &&
        File(request.localImagePath!).existsSync()) {
      return Image.file(
        File(request.localImagePath!),
        fit: BoxFit.cover,
      );
    }

    if (request.networkImageUrl != null &&
        request.networkImageUrl!.trim().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: request.networkImageUrl!.trim(),
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: AppTheme.greyBg100),
        errorWidget: (_, __, ___) => _buildPlaceholderIcon(),
      );
    }

    if (request.localAssetImage != null &&
        request.localAssetImage!.trim().isNotEmpty) {
      return Image.asset(
        request.localAssetImage!.trim(),
        fit: BoxFit.cover,
      );
    }

    return _buildPlaceholderIcon();
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      color: AppTheme.greyBg100,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: AppTheme.textGrey400,
          size: 26,
        ),
      ),
    );
  }

  _BadgeStyle _statusStyle(BannerRequestStatus status) {
    switch (status) {
      case BannerRequestStatus.live:
        return _BadgeStyle(
          bg: AppTheme.progressGreen.withValues(alpha: 0.14),
          fg: AppTheme.greenColor,
        );
      case BannerRequestStatus.pendingApproval:
        return _BadgeStyle(
          bg: AppTheme.containeryellow,
          fg: AppTheme.containertxt,
        );
      case BannerRequestStatus.rejected:
        return _BadgeStyle(
          bg: AppTheme.redColor.withValues(alpha: 0.12),
          fg: AppTheme.redTextColor,
        );
      case BannerRequestStatus.expired:
        return _BadgeStyle(
          bg: AppTheme.greyBg100,
          fg: AppTheme.hintTextColor,
        );
    }
  }
}

class _BadgeStyle {
  final Color bg;
  final Color fg;
  const _BadgeStyle({required this.bg, required this.fg});
}
