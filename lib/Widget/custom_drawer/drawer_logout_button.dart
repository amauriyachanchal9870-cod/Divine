import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controller/auth_controller.dart';
import '../../Utilities/app_fonts.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_theme.dart';

/// Reusable bottom logout button for [CustomProfileDrawer].
class DrawerLogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const DrawerLogoutButton({
    super.key,
    required this.onTap,
  });

  static void showConfirmationSheet(BuildContext rootContext) {
    final AuthController authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.greyDividerE0,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppString.logOut.tr,
              style: AppFonts.titleStyle.copyWith(
                fontSize: 22,
                color: AppTheme.redColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppString.areYouSureLogout.tr,
              style: AppFonts.mediumText.copyWith(
                color: AppTheme.textGrey500,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppTheme.fieldBorderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Get.back(),
                    child: Text(
                      AppString.cancel.tr,
                      style: AppFonts.semiBoldText.copyWith(
                        color: AppTheme.blackColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.redColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Get.back();
                      authController.logout(rootContext);
                    },
                    child: Text(
                      AppString.logout.tr,
                      style: AppFonts.semiBoldText.copyWith(
                        color: AppTheme.whiteColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppTheme.whiteColor,
          side: BorderSide(color: AppTheme.fieldBorderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_outlined, color: AppTheme.redColor, size: 19),
            const SizedBox(width: 8),
            Text(
              AppString.logOut.tr,
              style: AppFonts.semiBoldText.copyWith(
                color: AppTheme.redColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
