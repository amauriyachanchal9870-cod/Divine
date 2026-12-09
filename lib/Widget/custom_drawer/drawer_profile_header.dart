import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../Utilities/app_assets.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';
import '../../Widget/shimmer_widget.dart';
import 'package:get/get.dart';

/// Reusable top user header for [CustomProfileDrawer].
class DrawerProfileHeader extends StatelessWidget {
  final String displayName;
  final String? secondaryName;
  final String? email;
  final String? phone;
  final String? roleLabel;
  final String profilePhoto;
  final bool isVerified;
  final String? verificationStatus;
  final VoidCallback onEditProfileTap;
  final VoidCallback onCloseTap;

  const DrawerProfileHeader({
    super.key,
    required this.displayName,
    this.secondaryName,
    this.email,
    this.phone,
    this.roleLabel,
    this.profilePhoto = '',
    this.isVerified = false,
    this.verificationStatus,
    required this.onEditProfileTap,
    required this.onCloseTap,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanEmail = (email ?? '').trim();
    final String cleanPhone = (phone ?? '').trim();
    final String cleanRole = (roleLabel ?? '').trim();
    final String cleanSecondary = (secondaryName ?? '').trim();
    final String cleanVerification = (verificationStatus ?? '').trim();
    final bool hasValidPhoto =
        profilePhoto.trim().isNotEmpty && profilePhoto.trim().toLowerCase() != 'null';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDeepBlue,
            AppTheme.successScreenBgBottom,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: hasValidPhoto
                          ? CachedNetworkImage(
                              key: ValueKey(profilePhoto),
                              imageUrl: profilePhoto,
                              width: 54,
                              height: 54,
                              fit: BoxFit.cover,
                              placeholder: (c, u) => const ShimmerWidget(
                                width: 54,
                                height: 54,
                                borderRadius: BorderRadius.all(Radius.circular(27)),
                              ),
                              errorWidget: (c, u, e) => Image.asset(
                                AppAssets.appLogo,
                                width: 54,
                                height: 54,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              AppAssets.appLogo,
                              width: 54,
                              height: 54,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: AppFonts.titleStyle.copyWith(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (cleanSecondary.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            cleanSecondary,
                            style: AppFonts.mediumText.copyWith(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (cleanEmail.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            cleanEmail,
                            style: AppFonts.regularText.copyWith(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (cleanPhone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            cleanPhone,
                            style: AppFonts.regularText.copyWith(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onCloseTap,
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(7),
                        child: Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (cleanRole.isNotEmpty ||
                  isVerified ||
                  (cleanVerification.isNotEmpty &&
                      cleanVerification.toLowerCase() != 'null')) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (cleanRole.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          cleanRole,
                          style: AppFonts.semiBoldText.copyWith(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    if (isVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.progressGreen.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: AppFonts.semiBoldText.copyWith(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (cleanVerification.isNotEmpty &&
                        cleanVerification.toLowerCase() != 'null')
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cleanVerification,
                          style: AppFonts.semiBoldText.copyWith(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              // const SizedBox(height: 14),
              // Material(
              //   color: Colors.white.withValues(alpha: 0.15),
              //   borderRadius: BorderRadius.circular(10),
              //   child: InkWell(
              //     onTap: onEditProfileTap,
              //     borderRadius: BorderRadius.circular(10),
              //     child: Container(
              //       width: double.infinity,
              //       padding: const EdgeInsets.symmetric(
              //         horizontal: 12,
              //         vertical: 9,
              //       ),
              //       decoration: BoxDecoration(
              //         borderRadius: BorderRadius.circular(10),
              //         border: Border.all(
              //           color: Colors.white.withValues(alpha: 0.28),
              //         ),
              //       ),
              //       child: Row(
              //         children: [
              //           const Icon(
              //             Icons.edit_outlined,
              //             size: 16,
              //             color: Colors.white,
              //           ),
              //           const SizedBox(width: 8),
              //           Expanded(
              //             child: Text(
              //               AppString.editProfile.tr,
              //               style: AppFonts.semiBoldText.copyWith(
              //                 fontSize: 13,
              //                 color: Colors.white,
              //               ),
              //             ),
              //           ),
              //           const Icon(
              //             Icons.arrow_forward_ios_rounded,
              //             size: 13,
              //             color: Colors.white,
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
