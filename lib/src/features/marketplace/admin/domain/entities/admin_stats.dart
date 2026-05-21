class AdminStats {
  final int totalUsers;
  final int totalSellers;
  final int totalBuyers;
  final int totalProducts;
  final int activeProducts;
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final double totalRevenue;
  final String revenueCurrency;
  final int pendingDisputes;
  final int resolvedDisputes;

  // New growth & ops fields
  final int suspendedUsers;
  final int pendingProducts;
  final int failedPayments;
  final double totalGmv;
  final int pendingModeration;
  final int activeDrivers;
  final int activeDeliveries;
  final int activePromotions;
  final int activeAds;
  final int activeSubscriptions;

  const AdminStats({
    required this.totalUsers,
    required this.totalSellers,
    required this.totalBuyers,
    required this.totalProducts,
    required this.activeProducts,
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.totalRevenue,
    this.revenueCurrency = 'KES',
    this.pendingDisputes = 0,
    this.resolvedDisputes = 0,
    this.suspendedUsers = 0,
    this.pendingProducts = 0,
    this.failedPayments = 0,
    this.totalGmv = 0,
    this.pendingModeration = 0,
    this.activeDrivers = 0,
    this.activeDeliveries = 0,
    this.activePromotions = 0,
    this.activeAds = 0,
    this.activeSubscriptions = 0,
  });

  factory AdminStats.empty() => const AdminStats(
        totalUsers: 0,
        totalSellers: 0,
        totalBuyers: 0,
        totalProducts: 0,
        activeProducts: 0,
        totalOrders: 0,
        pendingOrders: 0,
        completedOrders: 0,
        totalRevenue: 0,
      );

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalUsers: (json['total_users'] as num?)?.toInt() ?? 0,
      totalSellers: (json['total_sellers'] as num?)?.toInt() ?? 0,
      totalBuyers: (json['total_buyers'] as num?)?.toInt() ?? 0,
      totalProducts: (json['total_products'] as num?)?.toInt() ?? 0,
      activeProducts: (json['active_products'] as num?)?.toInt() ?? 0,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      pendingOrders: (json['pending_orders'] as num?)?.toInt() ?? 0,
      completedOrders: (json['completed_orders'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0,
      suspendedUsers: (json['suspended_users'] as num?)?.toInt() ?? 0,
      pendingProducts: (json['pending_products'] as num?)?.toInt() ?? 0,
      failedPayments: (json['failed_payments'] as num?)?.toInt() ?? 0,
      totalGmv: (json['total_gmv'] as num?)?.toDouble() ?? 0,
      pendingModeration: (json['pending_moderation'] as num?)?.toInt() ?? 0,
      activeDrivers: (json['active_drivers'] as num?)?.toInt() ?? 0,
      activeDeliveries: (json['active_deliveries'] as num?)?.toInt() ?? 0,
      activePromotions: (json['active_promotions'] as num?)?.toInt() ?? 0,
      activeAds: (json['active_ads'] as num?)?.toInt() ?? 0,
      activeSubscriptions: (json['active_subscriptions'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminUser {
  final String id;
  final String phoneNumber;
  final String? displayName;
  final String? email;
  final String role;
  final DateTime createdAt;
  final bool isVerified;

  // New seller verification fields
  final bool isVerifiedSeller;
  final String? verifiedBadge;
  final DateTime? verifiedAt;
  final String verificationLevel;
  final String kycStatus;
  final String? nationalIdUrl;
  final String? businessCertificateUrl;
  final String? businessName;
  final String? businessAddress;
  final bool suspended;
  final String? suspendedReason;
  final DateTime? suspendedAt;
  final int maxListings;

  const AdminUser({
    required this.id,
    required this.phoneNumber,
    this.displayName,
    this.email,
    required this.role,
    required this.createdAt,
    this.isVerified = true,
    this.isVerifiedSeller = false,
    this.verifiedBadge,
    this.verifiedAt,
    this.verificationLevel = 'none',
    this.kycStatus = 'unverified',
    this.nationalIdUrl,
    this.businessCertificateUrl,
    this.businessName,
    this.businessAddress,
    this.suspended = false,
    this.suspendedReason,
    this.suspendedAt,
    this.maxListings = 10,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'] as String,
      phoneNumber: json['phone_number'] as String? ?? '',
      displayName: json['display_name'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'buyer',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      isVerified: json['is_verified'] as bool? ?? true,
      isVerifiedSeller: json['is_verified_seller'] as bool? ?? false,
      verifiedBadge: json['verified_badge'] as String?,
      verifiedAt: json['verified_at'] != null ? DateTime.parse(json['verified_at'] as String) : null,
      verificationLevel: json['verification_level'] as String? ?? 'none',
      kycStatus: json['kyc_status'] as String? ?? 'unverified',
      nationalIdUrl: json['national_id_url'] as String?,
      businessCertificateUrl: json['business_certificate_url'] as String?,
      businessName: json['business_name'] as String?,
      businessAddress: json['business_address'] as String?,
      suspended: json['suspended'] as bool? ?? false,
      suspendedReason: json['suspended_reason'] as String?,
      suspendedAt: json['suspended_at'] != null ? DateTime.parse(json['suspended_at'] as String) : null,
      maxListings: (json['max_listings'] as num?)?.toInt() ?? 10,
    );
  }
}

class AdminCountry {
  final String code;
  final String name;
  final String currencyCode;
  final String currencyName;
  final String phoneCode;
  final bool isActive;

  const AdminCountry({
    required this.code,
    required this.name,
    required this.currencyCode,
    this.currencyName = '',
    this.phoneCode = '+254',
    this.isActive = true,
  });

  factory AdminCountry.fromJson(Map<String, dynamic> json) {
    return AdminCountry(
      code: json['code'] as String,
      name: json['name'] as String? ?? '',
      currencyCode: json['currency_code'] as String? ?? 'KES',
      currencyName: json['currency_name'] as String? ?? '',
      phoneCode: json['phone_code'] as String? ?? '+254',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}