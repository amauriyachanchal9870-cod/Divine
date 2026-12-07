import '../../Model/banner_support/banner_campaign_model.dart';
import '../../Model/banner_support/banner_location_model.dart';
import '../../Model/banner_support/banner_request_model.dart';
import '../../Model/banner_support/banner_user_role.dart';
import '../../Model/banner_support/support_plan_model.dart';
import '../../Model/banner_support/user_support_model.dart';
import '../../Utilities/app_assets.dart';

/// Centralized in-memory mock data store for Banner Support & My Banner Requests.
/// Replace methods inside [MockBannerSupportService] and [MockBannerRequestService]
/// with real API calls when backend endpoints become available.
class BannerMockDataService {
  BannerMockDataService._();
  static final BannerMockDataService instance = BannerMockDataService._();

  static const double initialMockWalletBalance = 12500.0;

  double _mockWalletBalance = initialMockWalletBalance;
  bool _initialized = false;
  bool _hasUserMutations = false;
  String? _seededUserId;
  BannerUserRole? _seededRole;
  int _sequence = 100;

  final List<UserSupportModel> _purchasedSupports = [];
  final List<BannerRequestModel> _bannerRequests = [];

  double get mockWalletBalance => _mockWalletBalance;

  void deductMockWallet(double amount) {
    _hasUserMutations = true;
    _mockWalletBalance =
        (_mockWalletBalance - amount).clamp(0.0, double.infinity);
  }

  void ensureInitialized({
    required String userId,
    required BannerUserRole role,
    required String displayName,
  }) {
    if (_initialized) {
      if (!_hasUserMutations &&
          (_seededUserId != userId || _seededRole != role)) {
        _purchasedSupports.clear();
        _bannerRequests.clear();
      } else {
        return;
      }
    }
    _initialized = true;
    _seededUserId = userId;
    _seededRole = role;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Seed realistic supports covering Active (used), Active (available), Upcoming, and Expired
    _purchasedSupports.addAll([
      UserSupportModel(
        id: 'sup_mock_1',
        userId: userId,
        planId: 'plan_basic',
        planName: 'Basic Support',
        tier: SupportPlanTier.basic,
        amount: 5000,
        durationDays: 15,
        totalRequests: 1,
        usedRequests: 1,
        startDate: today.subtract(const Duration(days: 7)),
        endDate: today.add(const Duration(days: 8)),
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'MOCK-TXN-87236481',
        purchasedAt: today.subtract(const Duration(days: 7)),
      ),
      UserSupportModel(
        id: 'sup_mock_2',
        userId: userId,
        planId: 'plan_standard',
        planName: 'Standard Support',
        tier: SupportPlanTier.standard,
        amount: 8000,
        durationDays: 30,
        totalRequests: 2,
        usedRequests: 0,
        startDate: today.subtract(const Duration(days: 3)),
        endDate: today.add(const Duration(days: 27)),
        paymentMethod: SupportPaymentMethod.paymentGateway,
        transactionId: 'MOCK-TXN-87236482',
        purchasedAt: today.subtract(const Duration(days: 3)),
      ),
      UserSupportModel(
        id: 'sup_mock_3',
        userId: userId,
        planId: 'plan_basic',
        planName: 'Basic Support',
        tier: SupportPlanTier.basic,
        amount: 5000,
        durationDays: 15,
        totalRequests: 1,
        usedRequests: 0,
        startDate: today.add(const Duration(days: 5)),
        endDate: today.add(const Duration(days: 20)),
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'MOCK-TXN-87236483',
        purchasedAt: today,
      ),
      UserSupportModel(
        id: 'sup_mock_4',
        userId: userId,
        planId: 'plan_basic',
        planName: 'Basic Support',
        tier: SupportPlanTier.basic,
        amount: 5000,
        durationDays: 15,
        totalRequests: 1,
        usedRequests: 1,
        startDate: today.subtract(const Duration(days: 30)),
        endDate: today.subtract(const Duration(days: 15)),
        paymentMethod: SupportPaymentMethod.wallet,
        transactionId: 'MOCK-TXN-87236480',
        purchasedAt: today.subtract(const Duration(days: 30)),
      ),
    ]);

    final locations = bannerLocations;
    final bool isNgo = role == BannerUserRole.ngo;

    // Seed sample banner requests covering Live, Pending Approval, and Rejected
    _bannerRequests.addAll([
      BannerRequestModel(
        id: 'req_mock_1',
        userId: userId,
        userRole: role,
        supportId: 'sup_mock_1',
        supportPlanName: 'Basic Support',
        bannerFor: isNgo ? BannerForType.campaign : BannerForType.link,
        campaignId: isNgo ? 'camp_ngo_1' : null,
        campaignTitle: isNgo ? 'Clean Water Initiative' : null,
        destinationUrl: isNgo ? null : 'https://divinefoundation.org/green-india',
        location: locations[0],
        bannerTitle: 'Support Green India',
        redirectLink: isNgo ? 'https://divinefoundation.org/green-india' : null,
        networkImageUrl: AppAssets.childrenCategoryUrl,
        localAssetImage: AppAssets.campaignImage,
        submittedAt: today.subtract(const Duration(days: 7)),
        liveStartDate: today.subtract(const Duration(days: 6)),
        liveEndDate: today.add(const Duration(days: 9)),
        status: BannerRequestStatus.live,
      ),
      BannerRequestModel(
        id: 'req_mock_2',
        userId: userId,
        userRole: role,
        supportId: 'sup_mock_4',
        supportPlanName: 'Basic Support',
        bannerFor: isNgo ? BannerForType.myProfile : BannerForType.link,
        profileId: isNgo ? userId : null,
        profileName: isNgo ? displayName : null,
        destinationUrl: isNgo ? null : 'https://divinefoundation.org/education',
        location: locations[1],
        bannerTitle: 'Education for All',
        networkImageUrl: AppAssets.educationCategoryUrl,
        localAssetImage: AppAssets.campaignImage,
        submittedAt: today.subtract(const Duration(days: 5)),
        liveStartDate: today.subtract(const Duration(days: 4)),
        liveEndDate: today.add(const Duration(days: 26)),
        status: BannerRequestStatus.live,
      ),
      BannerRequestModel(
        id: 'req_mock_3',
        userId: userId,
        userRole: role,
        supportId: 'sup_mock_2',
        supportPlanName: 'Standard Support',
        bannerFor: isNgo ? BannerForType.campaign : BannerForType.link,
        campaignId: isNgo ? 'camp_ngo_1' : null,
        campaignTitle: isNgo ? 'Clean Water Initiative' : null,
        destinationUrl: isNgo ? null : 'https://divinefoundation.org/clean-water',
        location: locations[2],
        bannerTitle: 'Clean Water Initiative',
        networkImageUrl: AppAssets.medicalCategoryUrl,
        localAssetImage: AppAssets.campaignImage,
        submittedAt: today.subtract(const Duration(days: 2)),
        status: BannerRequestStatus.pendingApproval,
      ),
      BannerRequestModel(
        id: 'req_mock_4',
        userId: userId,
        userRole: role,
        supportId: 'sup_mock_4',
        supportPlanName: 'Basic Support',
        bannerFor: isNgo ? BannerForType.campaign : BannerForType.link,
        campaignId: isNgo ? 'camp_ngo_3' : null,
        campaignTitle: isNgo ? 'Health & Nutrition' : null,
        destinationUrl: isNgo ? null : 'https://divinefoundation.org/nutrition',
        location: locations[3],
        bannerTitle: 'Health & Nutrition',
        networkImageUrl: AppAssets.animalCategoryUrl,
        localAssetImage: AppAssets.campaignImage,
        submittedAt: today.subtract(const Duration(days: 10)),
        status: BannerRequestStatus.rejected,
        rejectionReason: 'Image quality not clear',
      ),
    ]);
  }

  void resetAll() {
    _initialized = false;
    _hasUserMutations = false;
    _seededUserId = null;
    _seededRole = null;
    _mockWalletBalance = initialMockWalletBalance;
    _purchasedSupports.clear();
    _bannerRequests.clear();
  }

  String nextId(String prefix) {
    _sequence++;
    return '${prefix}_$_sequence';
  }

  RolePromoBannerModel getRolePromoBanner(BannerUserRole role) {
    switch (role) {
      case BannerUserRole.individual:
        return const RolePromoBannerModel(
          role: BannerUserRole.individual,
          title: 'Support our NGO and promote your campaign',
          subtitle:
              'Contribute to our NGO and get your campaign featured on our app.',
          badgeLabel: 'Individual',
          localAsset: AppAssets.donateAndFund,
        );
      case BannerUserRole.ngo:
        return const RolePromoBannerModel(
          role: BannerUserRole.ngo,
          title: 'Promote your NGO, campaigns or initiatives',
          subtitle:
              'Support our NGO and showcase your organization, campaigns or social initiatives.',
          badgeLabel: 'NGO / Organization',
          localAsset: AppAssets.ngo,
        );
      case BannerUserRole.corporate:
        return const RolePromoBannerModel(
          role: BannerUserRole.corporate,
          title: 'Support social causes and promote your CSR initiative',
          subtitle:
              'Partner with our NGO, contribute to social impact and showcase your CSR initiatives.',
          badgeLabel: 'Corporate CSR',
          localAsset: AppAssets.ngo,
        );
    }
  }

  List<SupportPlanModel> get supportPlans => const [
        SupportPlanModel(
          id: 'plan_basic',
          name: 'Basic Support',
          amount: 5000,
          durationDays: 15,
          bannerRequestsLimit: 1,
          tier: SupportPlanTier.basic,
          description: 'Ideal for short-term featured banner campaigns',
        ),
        SupportPlanModel(
          id: 'plan_standard',
          name: 'Standard Support',
          amount: 8000,
          durationDays: 30,
          bannerRequestsLimit: 2,
          tier: SupportPlanTier.standard,
          description: 'Great for 1-month visibility across multiple pages',
        ),
        SupportPlanModel(
          id: 'plan_premium',
          name: 'Premium Support',
          amount: 15000,
          durationDays: 60,
          bannerRequestsLimit: 3,
          tier: SupportPlanTier.premium,
          description: 'Maximum 60-day reach with up to 3 banner placements',
        ),
      ];

  List<BannerLocationModel> get bannerLocations => const [
        BannerLocationModel(
          id: 'loc_home_top',
          name: 'Home Screen (Top Banner)',
          iconKey: 'home',
          aspectRatio: 2.2,
          aspectRatioLabel: '11:5',
          recommendedSize: '1100 × 500 px',
        ),
        BannerLocationModel(
          id: 'loc_campaigns',
          name: 'Campaigns Page',
          iconKey: 'campaigns',
          aspectRatio: 16 / 9,
          aspectRatioLabel: '16:9',
          recommendedSize: '1280 × 720 px',
        ),
        BannerLocationModel(
          id: 'loc_fundraisers',
          name: 'Fundraisers Page',
          iconKey: 'fundraisers',
          aspectRatio: 16 / 9,
          aspectRatioLabel: '16:9',
          recommendedSize: '1280 × 720 px',
        ),
        BannerLocationModel(
          id: 'loc_ngos',
          name: 'NGOs Page',
          iconKey: 'ngos',
          aspectRatio: 16 / 9,
          aspectRatioLabel: '16:9',
          recommendedSize: '1280 × 720 px',
        ),
        BannerLocationModel(
          id: 'loc_discover',
          name: 'Discover Page',
          iconKey: 'discover',
          aspectRatio: 16 / 9,
          aspectRatioLabel: '16:9',
          recommendedSize: '1280 × 720 px',
        ),
        BannerLocationModel(
          id: 'loc_profile',
          name: 'Profile Page',
          iconKey: 'profile',
          aspectRatio: 16 / 9,
          aspectRatioLabel: '16:9',
          recommendedSize: '1280 × 720 px',
        ),
      ];

  /// Sample campaigns belonging to the current NGO plus one owned by another NGO
  /// so filtering strictly enforces owner-only visibility.
  List<BannerCampaignModel> getSampleCampaigns(String loggedInNgoId) {
    return [
      BannerCampaignModel(
        id: 'camp_ngo_1',
        ownerNgoId: loggedInNgoId,
        title: 'Clean Water Initiative',
        targetAmount: 240000,
        status: 'Active',
        imageUrl: AppAssets.childrenCategoryUrl,
        localAsset: AppAssets.campaignImage,
      ),
      BannerCampaignModel(
        id: 'camp_ngo_2',
        ownerNgoId: loggedInNgoId,
        title: 'Education for All',
        targetAmount: 500000,
        status: 'Active',
        imageUrl: AppAssets.educationCategoryUrl,
        localAsset: AppAssets.campaignImage,
      ),
      BannerCampaignModel(
        id: 'camp_ngo_3',
        ownerNgoId: loggedInNgoId,
        title: 'Health & Nutrition',
        targetAmount: 300000,
        status: 'Active',
        imageUrl: AppAssets.medicalCategoryUrl,
        localAsset: AppAssets.campaignImage,
      ),
      BannerCampaignModel(
        id: 'camp_ngo_4',
        ownerNgoId: loggedInNgoId,
        title: 'Plant a Tree',
        targetAmount: 120000,
        status: 'Ended',
        imageUrl: AppAssets.animalCategoryUrl,
        localAsset: AppAssets.campaignImage,
      ),
      // Belongs to another NGO — filtered out by service
      const BannerCampaignModel(
        id: 'camp_other_ngo',
        ownerNgoId: 'other_ngo_999',
        title: 'External NGO Campaign (Should Not Appear)',
        targetAmount: 150000,
        status: 'Active',
        imageUrl: AppAssets.womenAndGirlsCategoryUrl,
      ),
    ];
  }

  List<UserSupportModel> get purchasedSupports =>
      List.unmodifiable(_purchasedSupports);

  void addPurchasedSupport(UserSupportModel support) {
    _hasUserMutations = true;
    _purchasedSupports.insert(0, support);
  }

  bool consumeRequestForSupport(String supportId) {
    final index = _purchasedSupports.indexWhere((s) => s.id == supportId);
    if (index == -1) return false;
    final current = _purchasedSupports[index];
    if (!current.isEligibleForNewRequest) return false;
    _hasUserMutations = true;
    _purchasedSupports[index] =
        current.copyWith(usedRequests: current.usedRequests + 1);
    return true;
  }

  List<BannerRequestModel> get bannerRequests =>
      List.unmodifiable(_bannerRequests);

  void addBannerRequest(BannerRequestModel request) {
    _hasUserMutations = true;
    _bannerRequests.insert(0, request);
  }
}