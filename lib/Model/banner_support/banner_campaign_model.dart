class BannerCampaignModel {
  final String id;
  final String ownerNgoId;
  final String title;
  final double targetAmount;
  final String status;
  final String? imageUrl;
  final String? localAsset;

  const BannerCampaignModel({
    required this.id,
    required this.ownerNgoId,
    required this.title,
    required this.targetAmount,
    required this.status,
    this.imageUrl,
    this.localAsset,
  });

  bool get isActive => status.trim().toLowerCase() != 'completed';

  factory BannerCampaignModel.fromJson(Map<String, dynamic> json) {
    return BannerCampaignModel(
      id: json['id']?.toString() ?? '',
      ownerNgoId: json['ownerNgoId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      targetAmount: (json['targetAmount'] is num)
          ? (json['targetAmount'] as num).toDouble()
          : double.tryParse(json['targetAmount']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'Active',
      imageUrl: json['imageUrl']?.toString(),
      localAsset: json['localAsset']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerNgoId': ownerNgoId,
      'title': title,
      'targetAmount': targetAmount,
      'status': status,
      'imageUrl': imageUrl,
      'localAsset': localAsset,
    };
  }
}

