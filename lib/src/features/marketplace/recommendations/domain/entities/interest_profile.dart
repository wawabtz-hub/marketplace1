class InterestProfile {
  final String userId;
  final List<String> topCategories;
  final List<String> topKeywords;
  final List<String> topLocations;
  final List<String> favoriteSellers;
  final double priceRangeMin;
  final double priceRangeMax;
  final int activityCount;
  final DateTime lastUpdated;

  const InterestProfile({
    required this.userId,
    this.topCategories = const [],
    this.topKeywords = const [],
    this.topLocations = const [],
    this.favoriteSellers = const [],
    this.priceRangeMin = 0,
    this.priceRangeMax = 0,
    this.activityCount = 0,
    required this.lastUpdated,
  });

  InterestProfile copyWith({
    String? userId,
    List<String>? topCategories,
    List<String>? topKeywords,
    List<String>? topLocations,
    List<String>? favoriteSellers,
    double? priceRangeMin,
    double? priceRangeMax,
    int? activityCount,
    DateTime? lastUpdated,
  }) {
    return InterestProfile(
      userId: userId ?? this.userId,
      topCategories: topCategories ?? this.topCategories,
      topKeywords: topKeywords ?? this.topKeywords,
      topLocations: topLocations ?? this.topLocations,
      favoriteSellers: favoriteSellers ?? this.favoriteSellers,
      priceRangeMin: priceRangeMin ?? this.priceRangeMin,
      priceRangeMax: priceRangeMax ?? this.priceRangeMax,
      activityCount: activityCount ?? this.activityCount,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  bool get hasInterests =>
      topCategories.isNotEmpty || topKeywords.isNotEmpty;
}

class RecommendationItem {
  final String targetId;
  final String targetType;
  final double score;
  final String reason;

  const RecommendationItem({
    required this.targetId,
    required this.targetType,
    required this.score,
    this.reason = '',
  });
}

enum RecommendationSection {
  homeFeed,
  listingDetail,
  searchResults,
  savedItems,
  postCheckout,
  postChat,
  postJobApply,
  categoryFeed;
}