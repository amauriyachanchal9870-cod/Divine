enum BannerUserRole {
  individual,
  ngo,
  corporate,
}

BannerUserRole parseBannerUserRole(String? rawRole) {
  final normalized = (rawRole ?? '').trim().toLowerCase();
  switch (normalized) {
    case 'ngo':
    case 'organization':
      return BannerUserRole.ngo;
    case 'corporate':
      return BannerUserRole.corporate;
    case 'donor':
    case 'individual':
    default:
      return BannerUserRole.individual;
  }
}

extension BannerUserRoleExtension on BannerUserRole {
  String get displayLabel {
    switch (this) {
      case BannerUserRole.individual:
        return 'Individual';
      case BannerUserRole.ngo:
        return 'NGO / Organization';
      case BannerUserRole.corporate:
        return 'Corporate';
    }
  }

  String get apiValue {
    switch (this) {
      case BannerUserRole.individual:
        return 'donor';
      case BannerUserRole.ngo:
        return 'ngo';
      case BannerUserRole.corporate:
        return 'corporate';
    }
  }
}

class RolePromoBannerModel {
  final BannerUserRole role;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final String? imageUrl;
  final String? localAsset;

  const RolePromoBannerModel({
    required this.role,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    this.imageUrl,
    this.localAsset,
  });

  factory RolePromoBannerModel.fromJson(Map<String, dynamic> json) {
    return RolePromoBannerModel(
      role: parseBannerUserRole(json['role']?.toString()),
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      badgeLabel: json['badgeLabel']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString(),
      localAsset: json['localAsset']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role.apiValue,
      'title': title,
      'subtitle': subtitle,
      'badgeLabel': badgeLabel,
      'imageUrl': imageUrl,
      'localAsset': localAsset,
    };
  }
}

