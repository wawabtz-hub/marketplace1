import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import '../domain/entities/interest_profile.dart';
import '../domain/entities/user_activity.dart';

abstract class RecommendationDatasource {
  /// Track a user activity event
  Future<void> trackActivity(UserActivity activity);

  /// Get the user's interest profile
  Future<InterestProfile?> getInterestProfile(String userId);

  /// Get cached recommendations for a section
  Future<List<RecommendationItem>> getCachedRecommendations({
    required String userId,
    required RecommendationSection section,
    required String targetType,
  });

  /// Get trending items in a target type
  Future<List<RecommendationItem>> getTrending({
    required String targetType,
    int limit = 10,
  });

  /// Get similar items to a given target
  Future<List<RecommendationItem>> getSimilar({
    required String targetId,
    required String targetType,
    int limit = 6,
  });

  /// Get cross-category recommendations based on user interests
  Future<Map<String, List<RecommendationItem>>> getCrossCategoryRecs(
    String userId,
  );

  /// Log a search query
  Future<void> logSearch(String userId, String query);

  /// Log a view event
  Future<void> logView(String userId, String targetId, String targetType);
}

class SupabaseRecommendationDatasource implements RecommendationDatasource {
  final SupabaseDatabaseDataSource _db;

  const SupabaseRecommendationDatasource(this._db);

  @override
  Future<void> trackActivity(UserActivity activity) async {
    await _db.insert('user_activities', {
      'user_id': activity.userId,
      'activity_type': activity.activityType.name,
      'target_type': activity.targetType.name,
      'target_id': activity.targetId,
      'metadata': activity.metadata,
    });
  }

  @override
  Future<InterestProfile?> getInterestProfile(String userId) async {
    final rows = await _db.fetch(
      'user_interest_profiles',
      filters: {'user_id': 'eq.$userId'},
      limit: 1,
    );

    if (rows.isEmpty) return null;
    final data = rows.first;

    return InterestProfile(
      userId: data['user_id'] ?? userId,
      topCategories: _stringList(data['top_categories']),
      topKeywords: _stringList(data['top_keywords']),
      topLocations: _stringList(data['top_locations']),
      favoriteSellers: _stringList(data['favorite_sellers']),
      priceRangeMin: (data['price_range_min'] ?? 0).toDouble(),
      priceRangeMax: (data['price_range_max'] ?? 0).toDouble(),
      activityCount: data['activity_count'] ?? 0,
      lastUpdated: DateTime.tryParse(data['last_updated'] ?? '') ?? DateTime.now(),
    );
  }

  @override
  Future<List<RecommendationItem>> getCachedRecommendations({
    required String userId,
    required RecommendationSection section,
    required String targetType,
  }) async {
    final rows = await _db.fetch(
      'recommendation_cache',
      filters: {
        'user_id': 'eq.$userId',
        'section': 'eq.${section.name}',
        'target_type': 'eq.$targetType',
      },
      orderBy: 'expires_at.desc',
      limit: 1,
    );

    if (rows.isEmpty) return [];
    final data = rows.first;

    final ids = _stringList(data['target_ids']);
    final scores = (data['scores'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList() ?? [];

    return List.generate(ids.length, (i) {
      return RecommendationItem(
        targetId: ids[i],
        targetType: targetType,
        score: i < scores.length ? scores[i] : 0.0,
      );
    });
  }

  @override
  Future<List<RecommendationItem>> getTrending({
    required String targetType,
    int limit = 10,
  }) async {
    final rows = await _db.fetch(
      'products',
      filters: {'status': 'eq.active'},
      orderBy: 'view_count.desc',
      limit: limit,
    );

    return rows.map((row) {
      return RecommendationItem(
        targetId: row['id'].toString(),
        targetType: targetType,
        score: 0.5,
        reason: 'Trending',
      );
    }).toList();
  }

  @override
  Future<List<RecommendationItem>> getSimilar({
    required String targetId,
    required String targetType,
    int limit = 6,
  }) async {
    // First get the source item's category
    final sourceRows = await _db.fetch(
      'products',
      filters: {'id': 'eq.$targetId'},
      limit: 1,
    );

    if (sourceRows.isEmpty) return [];
    final source = sourceRows.first;

    final categoryId = source['category_id'];
    final price = (source['price'] ?? 0) as num;

    // Find items in same category, similar price range, excluding self
    final rows = await _db.fetch(
      'products',
      filters: {
        'category_id': 'eq.$categoryId',
        'status': 'eq.active',
        'id': 'neq.$targetId',
      },
      limit: limit,
    );

    return rows.map((row) {
      return RecommendationItem(
        targetId: row['id'].toString(),
        targetType: targetType,
        score: 0.7,
        reason: 'Similar item',
      );
    }).toList();
  }

  @override
  Future<Map<String, List<RecommendationItem>>> getCrossCategoryRecs(
    String userId,
  ) async {
    final profile = await getInterestProfile(userId);
    if (profile == null || !profile.hasInterests) return {};

    final Map<String, List<RecommendationItem>> recs = {};

    // For each top category, get trending items
    for (final category in profile.topCategories.take(3)) {
      final items = await getTrending(targetType: category, limit: 4);
      if (items.isNotEmpty) {
        recs[category] = items;
      }
    }

    return recs;
  }

  @override
  Future<void> logSearch(String userId, String query) async {
    await trackActivity(UserActivity(
      id: '',
      userId: userId,
      activityType: ActivityType.search,
      targetType: TargetType.product,
      metadata: {'query': query, 'keywords': query.split(' ')},
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<void> logView(String userId, String targetId, String targetType) async {
    await trackActivity(UserActivity(
      id: '',
      userId: userId,
      activityType: ActivityType.view,
      targetType: TargetType.values.firstWhere(
        (e) => e.name == targetType,
        orElse: () => TargetType.product,
      ),
      targetId: targetId,
      createdAt: DateTime.now(),
    ));
  }

  // Helper to safely convert a PG array/JSON field to List<String>
  List<String> _stringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    if (value is String && value.startsWith('{') && value.endsWith('}')) {
      return value
          .substring(1, value.length - 1)
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }
}