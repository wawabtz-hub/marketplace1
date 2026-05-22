import 'package:weafrica_marketplace/src/features/marketplace/product/domain/entities/product.dart';
import '../data/recommendation_datasource.dart';
import 'entities/interest_profile.dart';
import 'entities/user_activity.dart';

/// Category-specific recommendation logic.
///
/// Each marketplace vertical has its own scoring signals:
/// - Vehicles: brand, model, year, price, location
/// - Property: bedrooms, rent/sale, location, price
/// - Jobs: type, salary, location, experience level
/// - Services: type, location, rating
/// - General products: category, price, location
/// - Agriculture: produce type, location, bulk price
class RecommendationService {
  final RecommendationDatasource _datasource;

  RecommendationService(this._datasource);

  /// Cross-category linking rules.
  /// When a user shows interest in category X, also recommend items from related categories.
  static const Map<String, List<String>> crossCategoryLinks = {
    'vehicle': ['vehicle_part', 'service', 'business'],
    'vehicle_part': ['vehicle', 'service'],
    'property': ['service', 'business'],
    'job': ['service', 'business'],
    'service': ['job', 'vehicle_part'],
    'agriculture': ['business', 'service', 'product'],
    'product': ['category'],
  };

  /// Track a user action and potentially trigger recommendation refresh
  Future<void> track({
    required String userId,
    required ActivityType activityType,
    required TargetType targetType,
    String? targetId,
    Map<String, dynamic>? metadata,
  }) async {
    await _datasource.trackActivity(UserActivity(
      id: '',
      userId: userId,
      activityType: activityType,
      targetType: targetType,
      targetId: targetId,
      metadata: metadata ?? {},
      createdAt: DateTime.now(),
    ));
  }

  /// Get personalized recommendations for a section
  Future<List<Product>> getRecommendations({
    required String userId,
    required RecommendationSection section,
    required String targetType,
    required Future<List<Product>> Function(List<String> ids) productFetcher,
  }) async {
    // Try cached first
    final cached = await _datasource.getCachedRecommendations(
      userId: userId,
      section: section,
      targetType: targetType,
    );

    if (cached.isNotEmpty) {
      final ids = cached.map((r) => r.targetId).toList();
      return productFetcher(ids);
    }

    // Fallback: get trending for the target type
    final trending = await _datasource.getTrending(
      targetType: targetType,
      limit: 10,
    );

    if (trending.isEmpty) return [];
    final ids = trending.map((r) => r.targetId).toList();
    return productFetcher(ids);
  }

  /// Get cross-category recommendations: "You might also like" from related categories
  Future<Map<String, List<Product>>> getCrossCategoryRecommendations({
    required String userId,
    required String sourceCategory,
    required Future<List<Product>> Function(List<String> ids) productFetcher,
  }) async {
    final linkedCategories = crossCategoryLinks[sourceCategory] ?? [];
    final Map<String, List<Product>> results = {};

    for (final cat in linkedCategories.take(3)) {
      final items = await _datasource.getTrending(targetType: cat, limit: 4);
      if (items.isNotEmpty) {
        final ids = items.map((r) => r.targetId).toList();
        results[cat] = await productFetcher(ids);
      }
    }

    return results;
  }

  /// Get similar items (same category, similar price range)
  Future<List<Product>> getSimilarItems({
    required String targetId,
    required String targetType,
    required Future<List<Product>> Function(List<String> ids) productFetcher,
    int limit = 6,
  }) async {
    final items = await _datasource.getSimilar(
      targetId: targetId,
      targetType: targetType,
      limit: limit,
    );

    if (items.isEmpty) return [];
    final ids = items.map((r) => r.targetId).toList();
    return productFetcher(ids);
  }

  /// Get category-specific trending labels
  String getTrendingLabel(String category) {
    switch (category) {
      case 'vehicle':
        return 'Trending vehicles';
      case 'vehicle_part':
        return 'Hot auto parts';
      case 'property':
        return 'Popular properties';
      case 'job':
        return 'Trending jobs';
      case 'service':
        return 'Top-rated services';
      case 'agriculture':
        return 'Fresh farm deals';
      case 'product':
      default:
        return 'Trending near you';
    }
  }

  /// Get recommendation reason label for UI
  String getReasonLabel(String reason) {
    switch (reason) {
      case 'Trending':
        return 'Trending';
      case 'Similar item':
        return 'Similar';
      case 'People also viewed':
        return 'Also viewed';
      case 'Cross-category':
        return 'You might like';
      default:
        return 'Recommended';
    }
  }
}