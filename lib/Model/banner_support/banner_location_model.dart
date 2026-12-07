class BannerLocationModel {
  final String id;
  final String name;
  final String iconKey;
  final double aspectRatio;
  final String aspectRatioLabel;
  final String recommendedSize;

  const BannerLocationModel({
    required this.id,
    required this.name,
    required this.iconKey,
    this.aspectRatio = 16 / 9,
    this.aspectRatioLabel = '16:9',
    this.recommendedSize = '1280 × 720 px',
  });

  static String _inferIconKey(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('campaign')) return 'campaigns';
    if (lower.contains('fundraiser')) return 'fundraisers';
    if (lower.contains('ngo')) return 'ngos';
    if (lower.contains('discover')) return 'discover';
    if (lower.contains('profile')) return 'profile';
    return 'home';
  }

  factory BannerLocationModel.fromJson(Map<String, dynamic> json) {
    final String parsedId =
        (json['id'] ?? json['_id'])?.toString().trim() ?? '';
    final String parsedName =
        (json['label'] ?? json['name'] ?? json['title'])?.toString().trim() ??
            '';
    final String rawIcon =
        (json['screen'] ?? json['iconKey'] ?? json['icon'])?.toString().trim() ??
            '';
    final String resolvedIconKey =
        rawIcon.isNotEmpty ? rawIcon : _inferIconKey(parsedId);

    final bool isHomeTop =
        parsedId == 'home_top' || parsedId == 'loc_home_top';

    final double? parsedAspectRatio = (json['aspectRatio'] is num)
        ? (json['aspectRatio'] as num).toDouble()
        : double.tryParse(json['aspectRatio']?.toString() ?? '');
    final String parsedAspectRatioLabel =
        json['aspectRatioLabel']?.toString().trim() ?? '';
    final String parsedRecommendedSize =
        json['recommendedSize']?.toString().trim() ?? '';

    return BannerLocationModel(
      id: parsedId,
      name: parsedName,
      iconKey: resolvedIconKey,
      aspectRatio: parsedAspectRatio ?? (isHomeTop ? 2.2 : (16 / 9)),
      aspectRatioLabel: parsedAspectRatioLabel.isNotEmpty
          ? parsedAspectRatioLabel
          : (isHomeTop ? '11:5' : '16:9'),
      recommendedSize: parsedRecommendedSize.isNotEmpty
          ? parsedRecommendedSize
          : (isHomeTop ? '1100 × 500 px' : '1280 × 720 px'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'label': name,
      'iconKey': iconKey,
      'screen': iconKey,
      'aspectRatio': aspectRatio,
      'aspectRatioLabel': aspectRatioLabel,
      'recommendedSize': recommendedSize,
    };
  }
}

