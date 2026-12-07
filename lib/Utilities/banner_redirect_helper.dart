import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Routes/my_routes.dart';

typedef BannerCanLaunchFn = Future<bool> Function(Uri uri);
typedef BannerLaunchUrlFn = Future<bool> Function(Uri uri);

/// Centralized handler for banner click redirection.
///
/// Opens valid external HTTP/HTTPS URLs in the external browser via
/// `url_launcher`, while preserving existing internal app route navigation
/// for banners whose target is an internal route.
class BannerRedirectHelper {
  @visibleForTesting
  static BannerCanLaunchFn? canLaunchOverride;

  @visibleForTesting
  static BannerLaunchUrlFn? launchOverride;

  static final RegExp _explicitSchemePattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');
  static final RegExp _schemelessDomainPattern = RegExp(
    r'^(www\.)?[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}(:\d+)?([/?#].*)?$',
  );

  /// Parses [rawTarget] into an external HTTP/HTTPS [Uri] when applicable.
  ///
  /// Returns `null` when [rawTarget] is empty, an internal app route, an
  /// unsupported scheme, or a malformed URL.
  static Uri? parseExternalRedirectUri(String? rawTarget) {
    if (rawTarget == null) return null;
    final trimmed = rawTarget.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'null' ||
        trimmed.contains(RegExp(r'\s'))) {
      return null;
    }

    if (trimmed.startsWith('/')) {
      return null;
    }

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri == null ||
          uri.host.isEmpty ||
          uri.host.startsWith('.') ||
          uri.host.endsWith('.')) {
        return null;
      }
      return uri;
    }

    // Do not normalize unsupported explicit schemes (e.g. javascript:, ftp:, file:)
    if (_explicitSchemePattern.hasMatch(trimmed)) {
      return null;
    }

    if (_schemelessDomainPattern.hasMatch(trimmed)) {
      final normalized = 'https://$trimmed';
      final uri = Uri.tryParse(normalized);
      if (uri != null &&
          uri.host.isNotEmpty &&
          !uri.host.startsWith('.') &&
          !uri.host.endsWith('.')) {
        return uri;
      }
    }

    return null;
  }

  static bool _looksLikeMalformedUrl(String trimmed) {
    if (trimmed.contains(RegExp(r'\s'))) return true;
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return true;
    }
    if (_explicitSchemePattern.hasMatch(trimmed)) {
      return true;
    }
    return false;
  }

  /// Handles tapping on any approved banner using its resolved target string.
  static Future<bool> handleBannerTap(String? rawTarget) async {
    if (rawTarget == null) return false;
    final target = rawTarget.trim();
    if (target.isEmpty || target.toLowerCase() == 'null') {
      return false;
    }

    final externalUri = parseExternalRedirectUri(target);
    if (externalUri != null) {
      return launchExternalUrl(externalUri);
    }

    if (_looksLikeMalformedUrl(target)) {
      if (kDebugMode) {
        debugPrint('BannerRedirectHelper: Ignoring invalid URL "$target"');
      }
      return false;
    }

    // Preserve existing internal app navigation for non-URL route targets
    if (target.contains('/campaigns') || target.contains('campaign_list')) {
      Get.toNamed(MyRouters.ongoingCampaignScreen);
      return true;
    } else if (target.contains('/donate') || target.contains('donate')) {
      Get.toNamed(MyRouters.chooseDaanTypeScreen);
      return true;
    } else if (target.contains('/ngos') || target.contains('ngos')) {
      Get.toNamed(MyRouters.ngosScreen);
      return true;
    } else if (target.contains('/wallet') || target.contains('wallet')) {
      Get.toNamed(MyRouters.walletScreen);
      return true;
    } else if (target.contains('/following') || target.contains('following')) {
      Get.toNamed(MyRouters.followingNgosScreen);
      return true;
    } else if (target.startsWith('/')) {
      try {
        Get.toNamed(target);
        return true;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('BannerRedirectHelper route error: $e');
        }
        return false;
      }
    }

    return false;
  }

  /// Launches [uri] in the external browser safely without crashing on errors.
  static Future<bool> launchExternalUrl(Uri uri) async {
    try {
      final canLaunchFn = canLaunchOverride ?? canLaunchUrl;
      final launchFn = launchOverride ??
          ((Uri u) => launchUrl(u, mode: LaunchMode.externalApplication));

      final supported = await canLaunchFn(uri);
      if (!supported) {
        if (kDebugMode) {
          debugPrint('BannerRedirectHelper: Cannot launch URL "$uri"');
        }
        return false;
      }

      return await launchFn(uri);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('BannerRedirectHelper: Failed launching URL "$uri": $e');
      }
      return false;
    }
  }
}
