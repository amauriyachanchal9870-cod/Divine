import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Controller/home_controller.dart';
import '../../Controller/profile_controller.dart';
import '../../Model/banner_support/banner_user_role.dart';

class BannerUserSnapshot {
  final String userId;
  final BannerUserRole role;
  final String displayName;

  const BannerUserSnapshot({
    required this.userId,
    required this.role,
    required this.displayName,
  });
}

class BannerUserSessionHelper {
  BannerUserSessionHelper._();

  static BannerUserSnapshot resolveCurrentUserSync() {
    String? rawRole;
    String? userId;
    String? displayName;

    if (Get.isRegistered<ProfileController>()) {
      final p = Get.find<ProfileController>().profileData.value;
      if (p != null) {
        rawRole = p.role;
        userId = p.id;
        final isOrg = (p.role ?? '').toLowerCase() == 'ngo' ||
            (p.role ?? '').toLowerCase() == 'corporate';
        displayName = isOrg
            ? ((p.organizationName?.isNotEmpty == true)
                ? p.organizationName
                : p.name)
            : (p.name?.isNotEmpty == true ? p.name : p.organizationName);
      }
    }

    if ((rawRole == null || rawRole.isEmpty) &&
        Get.isRegistered<HomeController>()) {
      final u = Get.find<HomeController>().homeData.value?.user;
      if (u != null) {
        rawRole = rawRole?.isNotEmpty == true ? rawRole : u.role;
        userId = (userId?.isNotEmpty == true) ? userId : u.id;
        displayName =
            (displayName?.isNotEmpty == true) ? displayName : u.name;
      }
    }

    return BannerUserSnapshot(
      userId: (userId != null && userId.isNotEmpty) ? userId : 'current_user',
      role: parseBannerUserRole(rawRole),
      displayName: (displayName != null && displayName.isNotEmpty)
          ? displayName
          : 'My Profile',
    );
  }

  static Future<BannerUserSnapshot> resolveCurrentUser() async {
    final syncSnapshot = resolveCurrentUserSync();
    if (syncSnapshot.userId != 'current_user') {
      return syncSnapshot;
    }

    final prefs = await SharedPreferences.getInstance();
    final storedRole = prefs.getString('role');
    final storedId = prefs.getString('loginUserID');

    return BannerUserSnapshot(
      userId: (storedId != null && storedId.isNotEmpty)
          ? storedId
          : syncSnapshot.userId,
      role: (storedRole != null && storedRole.isNotEmpty)
          ? parseBannerUserRole(storedRole)
          : syncSnapshot.role,
      displayName: syncSnapshot.displayName,
    );
  }
}

